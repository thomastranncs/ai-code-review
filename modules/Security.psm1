function Invoke-SecurityProcessing {
    param(
        [string]$Content,
        [string]$Profile
    )
    $profilesPath = Join-Path $PSScriptRoot "../config/security-profiles.yaml"
    if (-not (Test-Path $profilesPath)) { Write-Error "Security profiles not found."; return $Content }
    $profiles = Get-Content $profilesPath | ConvertFrom-Yaml
    $rules = $profiles.$Profile
    if (-not $rules) { Write-Warning "No rules for profile $Profile"; return $Content }
    foreach ($rule in $rules.redaction_rules) {
        $Content = $Content -replace $rule.pattern, $rule.replacement
    }
    return $Content
}

function Get-SensitiveContent {
    param(
        [string]$Content
    )
    $sensitiveKeywords = @("secret", "password", "key", "token", "credentials", "api_key")
    $sensitiveLines = @()
    $nonSensitiveLines = @()
    foreach ($line in $Content -split "`n") {
        if ($sensitiveKeywords | Where-Object { $line -imatch $_ }) {
            $sensitiveLines += $line
        }
        else {
            $nonSensitiveLines += $line
        }
    }
    return @{ Sensitive = $sensitiveLines -join "`n"; NonSensitive = $nonSensitiveLines -join "`n" }
}