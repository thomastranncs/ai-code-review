# Tutorial: End-to-End Integration with .NET and Cloud Deployment

This comprehensive guide walks you through creating a new .NET repository, setting up a build pipeline, integrating the AI Code Review solution for cloud deployment, and testing the integration.

---

## Prerequisites
- Azure DevOps organization
- Access to the shared AI Code Review repo
- PowerShell Core installed on build agents

---

## Step 1: Add AI Code Review as a Shared Repo in Azure DevOps

1. Go to Azure DevOps > Repos > New Repository.
2. Create a new repository named `ai-code-review` and import the solution.
3. Ensure `.azuredevops/templates/ai-code-review.yml` exists in the repo.
4. Set permissions so build pipelines can access this shared repo.

---

## Step 2: Create a New .NET Repository and Basic Build Pipeline

1. Create a new repository for your .NET project (e.g., `my-dotnet-app`).
2. Initialize the repo with a basic .NET project:
   ```pwsh
   dotnet new webapi -n MyDotNetApp
   cd MyDotNetApp
   git init
   git remote add origin <your-azure-repo-url>
   git add .
   git commit -m "Initial commit"
   git push -u origin main
   ```
3. Add a basic Azure DevOps pipeline:
   - Create `.azuredevops/pipelines/build-pipeline.yml`:
     ```yaml
     trigger:
       - main

     pool:
       vmImage: 'ubuntu-latest'

     steps:
       - task: UseDotNet@2
         inputs:
           packageType: 'sdk'
           version: '8.x'
       - script: dotnet build --configuration Release
         displayName: 'Build Project'
       - script: dotnet test --no-build --verbosity normal
         displayName: 'Run Tests'
     ```
   - Commit and push the pipeline file.

---

## Step 3: Reference the Shared AI Code Review Repo in Your Pipeline

1. Edit your pipeline YAML (e.g., `.azuredevops/pipelines/build-pipeline.yml`).
2. Add the shared repo reference at the top:
   ```yaml
   resources:
     repositories:
       - repository: ai-code-review
         type: git
         name: <org>/ai-code-review
         ref: refs/heads/main
   ```
   Replace `<org>` with your Azure DevOps organization name.

---

## Step 4: Add the AI Code Review Stage for Cloud Deployment

1. Insert the AI Code Review template as a stage after your build/test steps:
   ```yaml
   stages:
   - stage: BuildAndTest
     jobs:
     - job: Build
       steps:
         # ...existing build/test steps...

   - template: .azuredevops/templates/ai-code-review.yml@ai-code-review
     parameters:
       deploymentMode: 'cloud'
       jiraEnabled: true
       redactionEnabled: true
       securityProfile: 'standard'
   ```
2. Commit and push the updated pipeline YAML.

---

## Step 5: Configure Required Secrets and Variables

1. In Azure DevOps, go to your pipeline > Edit > Variables.
2. Add the following secrets/variables as needed:
   - `GOOGLE_API_KEY` (for Gemini integration)
   - `JIRA_USER`, `JIRA_TOKEN`, `JIRA_SERVER` (for Jira integration)
   - `CONFLUENCE_USER`, `CONFLUENCE_TOKEN`, `CONFLUENCE_SERVER` (for Confluence integration)
3. Set these as pipeline variables or in a variable group.

---

## Step 6: Test the Integration

1. Create or update a pull request in your .NET repo.
2. The pipeline should trigger and run the build, test, and AI Code Review stages.
3. Review the results:
   - AI-generated code review comments on the PR
   - Redacted diffs (if enabled)
   - Jira tickets (if enabled)

---

## Step 7: Troubleshooting

- If the pipeline fails, check logs for errors related to missing variables, permissions, or configuration issues.
- Ensure all referenced files and templates exist and are accessible.
- For common issues, see `docs/troubleshooting.md`.

---

## Additional Resources
- Usage guide: `docs/usage.md`
- Sample pipeline YAMLs: `samples/ai-code-review-pipeline-cloud.yaml`, etc.
- Architecture: `docs/architecture.md`
- Security: `docs/compliance.md`, `docs/redaction-rules.md`
- Integration: `docs/azure-devops.md`, `docs/jira-integration.md`, `docs/confluence-integration.md`

---

For further assistance, contact the solution maintainer or refer to the README.md.
