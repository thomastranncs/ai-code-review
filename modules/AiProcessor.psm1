function Get-PromptContent {
    param(
        [string]$PromptName
    )
    $promptPath = Join-Path -Path $PSScriptRoot -ChildPath "../../docs/prompts/$PromptName.md"
    return Get-Content -Path $promptPath -Raw
}

function Invoke-CloudAiReview {
    param(
        [string]$Prompt,
        [string]$Model
    )
    $tempFile = New-TemporaryFile
    $Prompt | Out-File -FilePath $tempFile.FullName
    $result = gemini -m $Model -f $tempFile.FullName
    Remove-Item $tempFile.FullName
    return $result
}

function Invoke-HybridAiReview {
    param(
        [string]$Prompt,
        [string]$Model,
        [hashtable]$DeploymentContext
    )
    $sensitiveParts = Get-SensitiveContent -Content $Prompt
    $cloudResult = Invoke-CloudAiReview -Prompt $sensitiveParts.NonSensitive -Model $Model.CloudModel
    $onPremResult = Invoke-RestMethod -Uri "$($DeploymentContext.OnPremEndpoint)/generate" `
        -Method Post `
        -Body (@{ prompt = $sensitiveParts.Sensitive; model = $Model.OnPremModel } | ConvertTo-Json) `
        -ContentType "application/json"
    return "$cloudResult`n$onPremResult"
}

function Invoke-OnPremAiReview {
    param(
        [string]$Prompt,
        [string]$Model,
        [hashtable]$DeploymentContext
    )
    $response = Invoke-RestMethod -Uri "$($DeploymentContext.OnPremEndpoint)/generate" `
        -Method Post `
        -Body (@{ prompt = $Prompt; model = $Model } | ConvertTo-Json) `
        -ContentType "application/json"
    return $response.text
}

function Invoke-ConsolidationReview {
    param(
        [array]$ChunkResults,
        [hashtable]$DeploymentContext
    )
    $promptTemplate = Get-PromptContent -PromptName "consolidation-review"
    $consolidationPrompt = $promptTemplate -replace "{{.ChunkCount}}", $ChunkResults.Count
    
    $resultsText = ""
    for ($i = 0; $i -lt $ChunkResults.Count; $i++) {
        $resultsText += "### Chunk $($i+1)`n$($ChunkResults[$i])`n"
    }
    $consolidationPrompt = $consolidationPrompt -replace "{{.ChunkResults}}", $resultsText
    
    return Invoke-AiReview -Prompt $consolidationPrompt -Model $DeploymentContext.ConsolidationModel -DeploymentContext $DeploymentContext
}