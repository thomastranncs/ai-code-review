BeforeAll {
    $modulePath = Resolve-Path "$PSScriptRoot/../modules"
    Import-Module $modulePath/AiProcessor.psm1 -Force
    Import-Module $modulePath/Security.psm1 -Force
    Import-Module $modulePath/DiffProcessor.psm1 -Force
}

Describe "Security Module" {
    It "Redacts SSNs" {
        $input = "User SSN: 123-45-6789"
        $result = Invoke-SecurityProcessing -Content $input -Profile "Standard"
        $result | Should -Be "User SSN: XXX-XX-XXXX"
    }
    
    It "Redacts emails in strict mode" {
        $input = "Contact: user@example.com"
        $result = Invoke-SecurityProcessing -Content $input -Profile "Strict"
        $result | Should -Be "Contact: REDACTED_EMAIL"
    }
}

Describe "Diff Processor" {
    It "Splits large diffs" {
        $diffContent = @()
        for ($i = 1; $i -le 100; $i++) {
            $diffContent += "diff --git a/file$i.txt b/file$i.txt"
            $diffContent += "index 123..456"
            $diffContent += "--- a/file$i.txt"
            $diffContent += "+++ b/file$i.txt"
            $diffContent += "@@ -1 +1 @@"
            $diffContent += "-old content"
            $diffContent += "+new content"
        }
        $diffText = $diffContent -join "`n"
        
        $chunks = Split-LargeDiff -DiffContent $diffText -MaxFiles 20
        $chunks.Count | Should -Be 5
    }
}