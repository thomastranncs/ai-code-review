param(
    [ValidateSet("Cloud", "Hybrid", "OnPrem")]
    [string]$DeploymentMode = "Cloud",
    
    [ValidateSet("Standard", "Strict", "Airgap")]
    [string]$SecurityProfile = "Standard",
    
    [Parameter(Mandatory = $true)]
    [int]$PrId,
    
    [Parameter(Mandatory = $true)]
    [string]$RepoPath
)

Import-Module "$PSScriptRoot/../modules/AiProcessor.psm1" -Force
Import-Module "$PSScriptRoot/../modules/Security.psm1" -Force
Import-Module "$PSScriptRoot/../modules/Deployment.psm1" -Force
Import-Module "$PSScriptRoot/../modules/DiffProcessor.psm1" -Force
Import-Module "$PSScriptRoot/../modules/RefactorProcessor.psm1" -Force

# Load configurations
$coreConfig = Get-Content (Join-Path $RepoPath "config/core-config.yaml") | ConvertFrom-Yaml
$deploymentContext = Initialize-Deployment -Mode $DeploymentMode

# Generate diff
$diffContent = git -C $RepoPath diff origin/main..HEAD
$optimizedDiff = Optimize-DiffContent -DiffContent $diffContent

# Apply security processing
$securedDiff = Invoke-SecurityProcessing -Content $optimizedDiff -Profile $SecurityProfile

# Check if large PR
$isLargePr = $false
$lineCount = ($optimizedDiff -split "`n").Count
if ($lineCount -gt $coreConfig.large_pr_threshold_lines -or 
    ([regex]::Matches($optimizedDiff, '^diff --git').Count) -gt $coreConfig.large_pr_threshold_files) {
    $isLargePr = $true
}

# Load plugins
$pluginData = @{}
if ($coreConfig.plugins.enabled) {
    foreach ($plugin in $coreConfig.plugins.active) {
        $pluginModule = Join-Path $RepoPath "plugins/$plugin/$plugin.psm1"
        if (Test-Path $pluginModule) {
            Import-Module $pluginModule -Force
            switch ($plugin) {
                "Jira" { $pluginData.Jira = Get-JiraData -PrId $PrId }
                "Confluence" { $pluginData.Confluence = Get-ConfluenceData -PrId $PrId }
            }
        }
    }
}

# Handle large PRs with chunking
if ($isLargePr) {
    $resources = Get-DeploymentResources -Mode $DeploymentMode
    $chunks = Split-LargeDiff -DiffContent $securedDiff -MaxLines $resources.MaxChunkLines -MaxFiles $resources.MaxFilesPerChunk
    
    $chunkResults = [System.Collections.Generic.List[string]]::new()
    $chunkPromptTemplate = Get-PromptContent -PromptName "chunk-review"
    
    for ($i = 0; $i -lt $chunks.Count; $i++) {
        $chunkPrompt = $chunkPromptTemplate `
            -replace "{{.ChunkIndex}}", ($i + 1) `
            -replace "{{.TotalChunks}}", $chunks.Count `
            -replace "{{.Diff}}", $chunks[$i]
        
        $chunkResult = Invoke-AiReview -Prompt $chunkPrompt -Model $deploymentContext.AiModel -DeploymentContext $deploymentContext
        $chunkResults.Add($chunkResult)
    }
    
    $reviewResults = Invoke-ConsolidationReview -ChunkResults $chunkResults -DeploymentContext $deploymentContext
}
else {
    # Handle standard PR
    $refactorMetrics = Measure-Refactoring -DiffContent $optimizedDiff
    $refactorGuidance = Get-RefactoringGuidance -Metrics $refactorMetrics
    
    $mainPromptTemplate = Get-PromptContent -PromptName "main-review"
    if (-not [string]::IsNullOrEmpty($refactorGuidance)) {
        $mainPromptTemplate = "$refactorGuidance`n`n$mainPromptTemplate"
    }
    
    $engine = [Mustache.Template]::new()
    $prompt = $engine.Render($mainPromptTemplate, @{
            Plugins = $pluginData
            Diff    = $securedDiff
        })
    
    $reviewResults = Invoke-AiReview -Prompt $prompt -Model $deploymentContext.AiModel -DeploymentContext $deploymentContext
}

# Post results to Azure DevOps
$reviewFile = Join-Path $RepoPath "review_results.md"
$reviewResults | Out-File $reviewFile

# Post comments to PR
python (Join-Path $RepoPath "modules/post_comments.py") --pr-id $PrId --review-file $reviewFile