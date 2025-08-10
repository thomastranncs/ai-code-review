# Tutorial: Integrating AI Code Review into an Existing Azure DevOps Pipeline

This tutorial provides a clear, step-by-step guide for adding the AI-powered code review solution to your existing repository pipeline in Azure DevOps (Cloud Deployment).

---

## Prerequisites
- Existing Azure DevOps repository and pipeline
- Access to the shared AI Code Review repo
- Required service connections (Azure, Jira, Confluence)
- PowerShell Core installed on build agents

---

## Step 1: Reference the AI Code Review Template

1. Open your pipeline YAML file (e.g., `.azuredevops/pipelines/code-review-pipeline.yml`).
2. Add a repository resource to reference the shared AI Code Review repo:
   ```yaml
   resources:
     repositories:
       - repository: ai-code-review
         type: git
         name: <org>/<ai-code-review-repo>
         ref: refs/heads/main
   ```
   Replace `<org>/<ai-code-review-repo>` with your organization and repo name.

---

## Step 2: Insert the AI Code Review Stage

1. In the `stages:` section of your pipeline YAML, add the template reference:
   ```yaml
   - template: .azuredevops/templates/ai-code-review.yml@ai-code-review
     parameters:
       deploymentMode: 'cloud'
       jiraEnabled: true
       redactionEnabled: true
       securityProfile: 'standard'
   ```
   Adjust parameters as needed for your environment and requirements.

---

## Step 3: Configure Environment Variables and Secrets

1. In Azure DevOps, go to your pipeline settings.
2. Add the following secrets/variables as needed:
   - `GOOGLE_API_KEY` (for Gemini integration)
   - `JIRA_USER`, `JIRA_TOKEN`, `JIRA_SERVER` (for Jira integration)
   - `CONFLUENCE_USER`, `CONFLUENCE_TOKEN`, `CONFLUENCE_SERVER` (for Confluence integration)
3. Set these as pipeline variables or in your variable group.

---

## Step 4: Customize Configuration Files (Optional)

- Edit configuration files in the `config/` folder to adjust:
  - PR thresholds and plugin settings (`config/core-config.yaml`)
  - AI model selection (`config/ai-models.yaml`)
  - Security profiles (`config/security-profiles.yaml`)
  - Plugin mappings (`config/plugins/jira-config.yaml`, `config/plugins/confluence-config.yaml`)

---

## Step 5: Validate Integration

1. Commit and push your updated pipeline YAML.
2. Create or update a pull request in your repository.
3. The pipeline should trigger and run the AI Code Review stage.
4. Review the results posted to your PR (comments, redacted diffs, Jira tickets, etc.).

---

## Step 6: Troubleshooting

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
