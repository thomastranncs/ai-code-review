# Install required tools
if ($IsWindows) {
    choco install -y jq python git
    pip install pyyaml requests google-generativeai
    gemini configure
}
else {
    sudo apt-get update
    sudo apt-get install -y jq python3-pip git
    pip3 install pyyaml requests google-generativeai
    gemini configure
}

# Install PowerShell modules
Install-Module -Name PowerShellYAML -Force -Scope CurrentUser
Install-Module -Name PSScriptAnalyzer -Force -Scope CurrentUser