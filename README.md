# AI-Powered Code Review for Azure DevOps

![Azure DevOps Integration](https://img.shields.io/badge/Azure%20DevOps-0078D7?logo=azuredevops&logoColor=white)
![Google Gemini Powered](https://img.shields.io/badge/Google%20Gemini-4285F4?logo=google&logoColor=white)
![Jira Integrated](https://img.shields.io/badge/Jira-0052CC?logo=jira&logoColor=white)

An intelligent code review system that integrates with Azure DevOps pull requests, leveraging Google Gemini AI to analyze code changes and validate against Jira requirements.

## Table of Contents
- [Features](#features)
- [Deployment Options](#deployment-options)
- [Quick Start](#quick-start)
- [Configuration](#configuration)
- [Security](#security)
- [Cost Analysis](#cost-analysis)
- [Integration Guide](#integration-guide)
- [Maintenance](#maintenance)
- [Support](#support)
- [Contributing](#contributing)
- [License](#license)

## Features

✨ **AI-Powered Analysis**  
- Code quality assessment
- Security vulnerability detection
- Performance optimization suggestions
- Best practices validation

🔗 **Jira Integration**  
- Automatic ticket ID extraction from branches
- Requirements validation
- Acceptance criteria verification

🛡️ **Security Controls**  
- Sensitive data redaction
- File type filtering
- Multiple security profiles
- Audit logging

## Deployment Options

| Option | Description | Requirements | Security Level |
|--------|-------------|--------------|----------------|
| **[Cloud](docs/setup/cloud.md)** | Full cloud processing with Google Gemini | Google API key | ★★☆☆☆ |
| **[Hybrid](docs/setup/hybrid.md)** | Sensitive code processed on-prem, rest in cloud | Local server + Google API | ★★★★☆ |
| **[On-Prem](docs/setup/onprem.md)** | Complete air-gapped solution | GPU cluster + local LLM | ★★★★★ |

## Quick Start

### Prerequisites
- Azure DevOps organization
- Repository with pull request workflow
- Jira instance (optional)
- [Google Gemini API key](https://aistudio.google.com/) (for cloud/hybrid)

### Basic Setup (Cloud)
1. Add repository to your Azure DevOps project
```bash
git clone https://github.com/thomastranncs/ai-code-review
```
2. Configure pipeline variables
```bash
az pipelines variable create --name GOOGLE_API_KEY --value your_api_key
az pipelines variable create --name JIRA_USER --value jira_service_account
az pipelines variable create --name JIRA_TOKEN --value jira_api_token --secret
az pipelines variable create --name JIRA_SERVER --value https://your-jira.com
```

3. Add to your pipeline YAML
```yml
resources:
  repositories:
    - repository: ai_review
      type: git
      name: ai-code-review

jobs:
- job: AI_Code_Review
  steps:
  - checkout: self
  - checkout: ai_review
    
  - template: .azuredevops/templates/ai-code-review.yml@ai_review
    parameters:
      deploymentMode: 'cloud'
      securityProfile: 'standard'
```
4. Test with a sample pull request

For detailed setup instructions, see:

- [Cloud Deployment Guide](docs/setup/cloud.md)
- [Hybrid Deployment Guide](docs/setup/hybrid.md)
- [On-Prem Deployment Guide](docs/setup/onprem.md)


## Security Configuration

Customize security profiles in configs/security/:

|Profile  |	Redaction Level       |	Data Processing | Best For  |
|---------|-----------------------|-----------------|-----------|
| Standard | Basic patterns	      | Full cloud	    | Open source, non-sensitive
| Strict	  | Aggressive PII removal|	Hybrid	        | Enterprise, PII handling
| Airgap	  | No redaction	      |On-prem only	    |Financial, healthcare

Example security configuration:

```json
// configs/security/strict.json
{
  "redaction_rules": [
    {
      "pattern": "\\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Z|a-z]{2,}\\b",
      "replacement": "REDACTED_EMAIL"
    },
    {
      "file_pattern": "**/secrets/**",
      "action": "exclude"
    }
  ],
  "max_file_size_kb": 100
}
```

## Integration with Existing Pipelines

To add AI code review to your existing pipeline:
```yml
# Your existing azure-pipelines.yml

stages:
- stage: Build
  jobs:
  - job: Build
    steps:
    # Your existing build steps

- stage: Code_Review
  jobs:
  - template: .azuredevops/templates/ai-code-review.yml@ai_review
    parameters:
      deploymentMode: 'hybrid'
      securityProfile: 'strict'
```
