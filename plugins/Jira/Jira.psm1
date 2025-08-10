function Get-JiraData {
    param(
        [int]$PrId
    )
    
    $configPath = Join-Path $PSScriptRoot "../../config/plugins/jira-config.yaml"
    if (-not (Test-Path $configPath)) { Write-Error "Jira config not found."; return @() }
    $config = Get-Content $configPath | ConvertFrom-Yaml
    $tags = az repos pr show --id $PrId --query "labels" -o tsv
    $issues = @()
    foreach ($tag in $tags) {
        if ($tag -match "$($config.tag_prefix)([A-Z]+-\d+)") {
            $issueId = $Matches[1]
            $issueData = Get-JiraIssue -IssueId $issueId
            if ($issueData) { $issues += $issueData }
        }
    }
    return $issues
}

function Get-JiraIssue {
    param(
        [string]$IssueId
    )
    
    $configPath = Join-Path $PSScriptRoot "../../config/plugins/jira-config.yaml"
    if (-not (Test-Path $configPath)) { Write-Error "Jira config not found."; return $null }
    $config = Get-Content $configPath | ConvertFrom-Yaml
    $uri = "$($env:JIRA_SERVER)/rest/api/$($config.api_version)/issue/$IssueId"
    $auth = "Basic " + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("$($env:JIRA_USER):$($env:JIRA_TOKEN)"))
    try {
        $response = Invoke-RestMethod -Uri $uri -Headers @{Authorization = $auth }
        $result = @{
            Key     = $response.key
            Summary = $response.fields.summary
            Status  = $response.fields.status.name
            Url     = "$($env:JIRA_SERVER)/browse/$($response.key)"
        }
        foreach ($field in $config.fields) {
            if ($response.fields.$field) { $result[$field] = $response.fields.$field }
        }
        return $result
    }
    catch {
        Write-Warning "Failed to retrieve Jira issue $IssueId: $_"
        return $null
    }
}