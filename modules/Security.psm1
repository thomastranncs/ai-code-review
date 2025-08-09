function Invoke-SecurityProcessing {
    param(
        [string]$Content,
        [string]$Profile
    )
    $profiles = Get-Content (Join-Path $PSScriptRoot "../config/security-profiles.yaml") | ConvertFrom-Yaml
    $rules = $profiles.$Profile
    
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
    $sensitiveLines = [System.Collections.Generic.List[string]]::new()
    $nonSensitiveLines = [System.Collections.Generic.List[string]]::new()
    
    $lines = $Content -split "`n"
    foreach ($line in $lines) {
        $isSensitive = $false
        foreach ($keyword in $sensitiveKeywords) {
            if ($line -imatch $keyword) {
                $isSensitive = $true
                break
            }
        }
        
        if ($isSensitive) {
            $sensitiveLines.Add($line)
        }
        else {
            $nonSensitiveLines.Add($line)
        }
    }
    
    return @{
        Sensitive    = $sensitiveLines -join "`n"
        NonSensitive = $nonSensitiveLines -join "`n"
    }
}