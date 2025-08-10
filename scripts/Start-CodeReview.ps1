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


# Import modules with error handling
foreach ($mod in @('AiProcessor', 'Security', 'Deployment', 'DiffProcessor', 'RefactorProcessor')) {
    $modPath = Join-Path $PSScriptRoot "../modules/$mod.psm1"
    if (-not (Test-Path $modPath)) { Write-Error "Module not found: $modPath"; exit 1 }
    Import-Module $modPath -Force
}

try {
    $coreConfigPath = Join-Path $RepoPath "config/core-config.yaml"
    if (-not (Test-Path $coreConfigPath)) { throw "core-config.yaml not found at $coreConfigPath" }
    $coreConfig = Get-Content $coreConfigPath | ConvertFrom-Yaml
    $deploymentContext = Initialize-Deployment -Mode $DeploymentMode

    # Generate diff
    $diffContent = git -C $RepoPath diff origin/main..HEAD
    if (-not $diffContent) { throw "No diff content generated." }
    $optimizedDiff = Optimize-DiffContent -DiffContent $diffContent

    # Apply security processing based on deployment mode
    if ($DeploymentMode -eq 'Cloud' -or $DeploymentMode -eq 'Hybrid') {
        $securedDiff = Invoke-SecurityProcessing -Content $optimizedDiff -Profile $SecurityProfile
    }
    else {
        $securedDiff = $optimizedDiff
    }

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
                    "Jira" {
                        $jiraData = Get-JiraData -PrId $PrId
                        if ($DeploymentMode -eq 'Cloud' -or $DeploymentMode -eq 'Hybrid') {
                            $pluginData.Jira = Invoke-SecurityProcessing -Content ($jiraData | ConvertTo-Json -Compress) -Profile $SecurityProfile
                        }
                        else {
                            $pluginData.Jira = $jiraData
                        }
                    }
                    "Confluence" {
                        $confluenceData = Get-ConfluenceData -PrId $PrId
                        if ($DeploymentMode -eq 'Cloud' -or $DeploymentMode -eq 'Hybrid') {
                            $pluginData.Confluence = Invoke-SecurityProcessing -Content ($confluenceData | ConvertTo-Json -Compress) -Profile $SecurityProfile
                        }
                        else {
                            $pluginData.Confluence = $confluenceData
                        }
                    }
                }
            }
            else {
                Write-Warning "Plugin module not found: $pluginModule"
            }
        }
    }

    # Handle large PRs with chunking
    if ($isLargePr) {
        $resources = Get-DeploymentResources -Mode $DeploymentMode
        $chunks = Split-LargeDiff -DiffContent $securedDiff -MaxLines $resources.MaxChunkLines -MaxFiles $resources.MaxFilesPerChunk
        $chunkResults = @()
        $chunkPromptTemplate = Get-PromptContent -PromptName "chunk-review"
        for ($i = 0; $i -lt $chunks.Count; $i++) {
            $chunkPrompt = $chunkPromptTemplate `
                -replace "{{.ChunkIndex}}", ($i + 1) `
                -replace "{{.TotalChunks}}", $chunks.Count `
                -replace "{{.Diff}}", $chunks[$i]
            $chunkResult = Invoke-AiReview -Prompt $chunkPrompt -Model $deploymentContext.AiModel -DeploymentContext $deploymentContext
            $chunkResults += $chunkResult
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
    $postCommentsScript = Join-Path $RepoPath "modules/post_comments.py"
    if (Test-Path $postCommentsScript) {
        python $postCommentsScript --pr-id $PrId --review-file $reviewFile
    }
    else {
        Write-Warning "post_comments.py not found. Skipping PR comment posting."
    }
}
catch {
    Write-Error "Code review orchestration failed: $_"
    exit 1
}