# Cloud Deployment Setup Guide

## Requirements
1. Azure DevOps organization
2. Google Gemini API key
3. Jira credentials (optional)

## Setup Steps

1. **Add pipeline variables**:
   ```bash
   az pipelines variable create --name GOOGLE_API_KEY --value "your-api-key"
   az pipelines variable create --name SECURITY_PROFILE --value "standard"
   ```
2. **Add to your pipeline:**
   ```yml
   - stage: AI_Review
     jobs:
     - template: .azuredevops/templates/ai-code-review.yml@ai_review
       parameters:
         deploymentMode: 'cloud'
         securityProfile: 'standard'
   ```
3. **Configure Jira integration (optional):**
   ```bash
   az pipelines variable create --name JIRA_USER --value "your-jira-user"
   az pipelines variable create --name JIRA_TOKEN --value "your-token" --secret
   ```
   