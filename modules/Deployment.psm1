function Initialize-Deployment {
    param(
        [string]$Mode
    )
    $modelConfigPath = Join-Path $PSScriptRoot "../config/ai-models.yaml"
    if (-not (Test-Path $modelConfigPath)) { Write-Error "AI model config not found."; return @{} }
    $modelConfig = Get-Content $modelConfigPath | ConvertFrom-Yaml
    $context = @{
        Mode               = $Mode
        AiModel            = $modelConfig.$Mode.default
        ConsolidationModel = $modelConfig.$Mode.consolidation
    }
    switch ($Mode) {
        "Hybrid" {
            $context["OnPremEndpoint"] = $env:ONPREM_LLM_ENDPOINT
            $context["AiModel"] = @{
                CloudModel  = $modelConfig.Hybrid.cloud_model
                OnPremModel = $modelConfig.Hybrid.onprem_model
            }
        }
        "OnPrem" {
            $context["OnPremEndpoint"] = $env:LLM_CLUSTER_ENDPOINT
        }
    }
    return $context
}

function Get-DeploymentResources {
    param(
        [string]$Mode
    )
    $resources = @{
        Cloud  = @{ MaxChunkLines = 5000; MaxFilesPerChunk = 30 }
        Hybrid = @{ MaxChunkLines = 3000; MaxFilesPerChunk = 20 }
        OnPrem = @{ MaxChunkLines = 2000; MaxFilesPerChunk = 15 }
    }
    if (-not $resources.ContainsKey($Mode)) { Write-Warning "Unknown deployment mode: $Mode"; return $resources.Cloud }
    return $resources[$Mode]
}