function Get-ConfluenceData {
    param(
        [int]$PrId
    )
    
    $configPath = Join-Path $PSScriptRoot "../../config/plugins/confluence-config.yaml"
    if (-not (Test-Path $configPath)) { Write-Error "Confluence config not found."; return @() }
    $config = Get-Content $configPath | ConvertFrom-Yaml
    $tags = az repos pr show --id $PrId --query "labels" -o tsv
    $pages = @()
    $count = 0
    foreach ($tag in $tags) {
        if ($count -ge $config.max_pages) { break }
        if ($tag -match "$($config.tag_prefix)([\w-]+)") {
            $pageId = $Matches[1]
            $pageData = Get-ConfluencePage -PageId $pageId
            if ($pageData) { $pages += $pageData; $count++ }
        }
    }
    return $pages
}

function Get-ConfluencePage {
    param(
        [string]$PageId
    )
    
    $configPath = Join-Path $PSScriptRoot "../../config/plugins/confluence-config.yaml"
    if (-not (Test-Path $configPath)) { Write-Error "Confluence config not found."; return $null }
    $config = Get-Content $configPath | ConvertFrom-Yaml
    $uri = "$($env:CONFLUENCE_SERVER)/rest/api/content/$PageId?expand=body.view"
    $auth = "Basic " + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("$($env:CONFLUENCE_USER):$($env:CONFLUENCE_TOKEN)"))
    try {
        $response = Invoke-RestMethod -Uri $uri -Headers @{Authorization = $auth }
        return @{
            Id        = $response.id
            Title     = $response.title
            Url       = "$($env:CONFLUENCE_SERVER)$($response._links.webui)"
            Space     = $response.space.name
            Relevance = "Linked via PR tag"
        }
    }
    catch {
        Write-Warning "Failed to retrieve Confluence page $PageId: $_"
        return $null
    }
}