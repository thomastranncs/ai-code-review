function Measure-Refactoring {
    param(
        [string]$DiffContent
    )
    
    $metrics = @{
        AddedLines   = ($DiffContent -split "`n" | Where-Object { $_ -match '^\+[^\+]' }).Count
        DeletedLines = ($DiffContent -split "`n" | Where-Object { $_ -match '^-[^-]' }).Count
        FileCount    = [Regex]::Matches($DiffContent, '^diff --git').Count
    }
    
    if ($metrics.DeletedLines -gt 0) {
        $metrics.Ratio = $metrics.AddedLines / $metrics.DeletedLines
    }
    else {
        $metrics.Ratio = 0
    }
    
    return $metrics
}

function Get-RefactoringGuidance {
    param(
        [hashtable]$Metrics
    )
    
    if ($Metrics.Ratio -ge 0.9 -and $Metrics.Ratio -le 1.1 -and $Metrics.FileCount -gt 20) {
        return @"
## Refactoring Focus
This appears to be a large-scale refactoring. Please focus on:
- Behavior preservation
- Functional equivalence
- Structural improvements
- Test coverage verification
"@
    }
    elseif ($Metrics.FileCount -gt 100) {
        return @"
## Mega Refactoring Focus
This is a massive refactoring. Prioritize:
- Architectural consistency
- Cross-cutting concerns
- System boundaries
- Migration strategy
"@
    }
    
    return ""
}