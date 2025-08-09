function Initialize-Deployment {
    param(
        [string]$Mode
    )
    $modelConfig = Get-Content (Join-Path $PSScriptRoot "../config/ai-models.yaml") | ConvertFrom-Yaml
    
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
        Cloud  = @{
            MaxChunkLines    = 5000
            MaxFilesPerChunk = 30
        }
        Hybrid = @{
            MaxChunkLines    = 3000
            MaxFilesPerChunk = 20
        }
        OnPrem = @{
            MaxChunkLines    = 2000
            MaxFilesPerChunk = 15
        }
    }
    
    return $resources[$Mode]
}