# AI-Powered Code Review for Azure DevOps

![Azure DevOps Integration](https://img.shields.io/badge/Azure%20DevOps-0078D7?logo=azuredevops&logoColor=white)
![Google Gemini Powered](https://img.shields.io/badge/Google%20Gemini-4285F4?logo=google&logoColor=white)
![Jira Integrated](https://img.shields.io/badge/Jira-0052CC?logo=jira&logoColor=white)

An intelligent code review system for Azure DevOps pull requests, leveraging Google Gemini AI and integrating with Jira and Confluence.

## Table of Contents
- [Features](#features)
- [Deployment Options](#deployment-options)
- [Quick Start](#quick-start)
- [Configuration](#configuration)
- [Security](#security)
- [Integration](#integration)
- [Documentation](#documentation)
- [Support](#support)
- [License](#license)

## Features
- AI-powered code analysis
- Security vulnerability detection
- Performance and best practices suggestions
- Jira requirements validation
- Confluence documentation integration
- Sensitive data redaction
- Audit logging

## Deployment Options
| Option   | Description                        | Requirements         | Security Level | Orchestration |
|----------|------------------------------------|----------------------|---------------|--------------|
| Cloud    | Full cloud processing              | Google API key       | ★★☆☆☆         | PowerShell, Azure DevOps, Gemini API |
| Hybrid   | Sensitive code on-prem, rest cloud | Local server + API   | ★★★★☆         | PowerShell, Docker/LLM, Azure DevOps |
| On-Prem  | Complete air-gapped solution       | GPU cluster + LLM    | ★★★★★         | PowerShell, Local GPU, Custom LLM    |

## Quick Start

### Prerequisites
- Azure DevOps organization
- Repository with pull request workflow
- [Google Gemini API key](https://aistudio.google.com/) (for cloud/hybrid)
- Jira and Confluence accounts (optional)

### Basic Setup (Cloud)
1. Clone the shared AI Code Review repo or add it to your Azure DevOps project.
2. Configure pipeline variables:
   - `GOOGLE_API_KEY`, `JIRA_USER`, `JIRA_TOKEN`, `JIRA_SERVER`, `CONFLUENCE_USER`, `CONFLUENCE_TOKEN`, `CONFLUENCE_SERVER`
3. Reference the shared repo and template in your pipeline YAML:
   ```yaml
   resources:
     repositories:
       - repository: ai-code-review
         type: git
         name: <org>/ai-code-review
         ref: refs/heads/main
   stages:
     - template: .azuredevops/templates/ai-code-review.yml@ai-code-review
       parameters:
         deploymentMode: 'cloud'
         securityProfile: 'standard'
   ```
4. Test with a sample pull request.

For detailed setup, see tutorials in `docs/tutorials/`.

## Configuration
- Core settings: `config/core-config.yaml`
- AI models: `config/ai-models.yaml`
- Security profiles: `config/security-profiles.yaml`
- Plugins: `config/plugins/jira-config.yaml`, `config/plugins/confluence-config.yaml`

## Security
- Redaction rules and file exclusions are managed in `config/security-profiles.yaml`.
- See `docs/compliance.md` and `docs/redaction-rules.md` for details.

## Integration
- Azure DevOps: `docs/integration/azure-devops.md`
- Jira: `docs/integration/jira-integration.md`
- Confluence: `docs/integration/confluence-integration.md`

## Documentation
- Usage: `docs/usage.md`
- Architecture: `docs/architecture.md`
- Tutorials: `docs/tutorials/`
- Compliance: `docs/compliance.md`
- Redaction: `docs/redaction-rules.md`

## Support
For troubleshooting, see `docs/troubleshooting.md` or contact the solution maintainer.

## License
See `LICENSE` for details.
