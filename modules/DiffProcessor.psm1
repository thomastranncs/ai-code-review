function Split-LargeDiff {
    param(
        [string]$DiffContent,
        [int]$MaxLines = 5000,
        [int]$MaxFiles = 50
    )
    
    $fileSections = [Regex]::Split($DiffContent, '(?=^diff --git)') | Where-Object { $_ -match '\S' }
    $chunks = [System.Collections.Generic.List[string]]::new()
    $currentChunk = [System.Text.StringBuilder]::new()
    $currentLineCount = 0
    $currentFileCount = 0

    foreach ($section in $fileSections) {
        $sectionLines = ($section -split "`n").Count
        
        if ($currentLineCount + $sectionLines > $MaxLines -or $currentFileCount -ge $MaxFiles) {
            $chunks.Add($currentChunk.ToString())
            $currentChunk = [System.Text.StringBuilder]::new()
            $currentLineCount = 0
            $currentFileCount = 0
        }
        
        [void]$currentChunk.AppendLine($section)
        $currentLineCount += $sectionLines
        $currentFileCount++
    }

    if ($currentChunk.Length -gt 0) {
        $chunks.Add($currentChunk.ToString())
    }

    return $chunks
}

function Optimize-DiffContent {
    param(
        [string]$DiffContent
    )
    # Remove metadata
    $optimized = $DiffContent -replace '(?m)^(index|deleted file mode|new file mode|similarity index).*$\n?', ''
    
    # Collapse large unchanged sections
    $optimized = $optimized -replace '(?s)(@@[^@@]+@@)(.*?)(?=@@|$)', {
        param($match)
        $context = $match.Groups[2].Value
        $lines = $context -split "`n"
        if ($lines.Count -gt 100) {
            return $match.Groups[1].Value + "`n" + 
            ($lines[0..49] -join "`n") + "`n" +
            "... [omitted " + ($lines.Count - 100) + " lines] ...`n" +
            ($lines[-50..-1] -join "`n")
        }
        return $match.Value
    }
    
    return $optimized
}