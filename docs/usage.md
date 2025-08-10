# Usage Guide: AI Code Review Solution

This guide explains how to set up, configure, and use the AI-powered code review solution for Azure DevOps. It covers prerequisites, configuration, pipeline setup, and sample deployments for Cloud, Hybrid, and On-Prem environments.

---

## Prerequisites
- Azure DevOps organization and repository
- PowerShell Core installed on build agents
- API keys/tokens for Google Gemini, Jira, Confluence (as needed)

## Configuration Steps
1. **Edit Core Config:**
   - Update `config/core-config.yaml` for PR thresholds and plugin settings.
2. **AI Model Selection:**
   - Edit `config/ai-models.yaml` to choose models for each deployment mode.
3. **Security Profiles:**
   - Configure redaction rules in `config/security-profiles.yaml`.
4. **Plugin Settings:**
   - Set up plugin configs in `config/plugins/` (e.g., `jira-config.yaml`, `confluence-config.yaml`).
5. **Prompts:**
   - Customize review prompts in `docs/prompts/` as needed.

## Pipeline Setup
- Add `.azuredevops/pipelines/code-review-pipeline.yml` to your repo.
- Reference the pipeline template and set parameters for deployment mode and security profile.

## Environment Variables
Set the following secrets/variables in Azure DevOps:
- `GOOGLE_API_KEY`
- `JIRA_USER`, `JIRA_TOKEN`, `JIRA_SERVER`
- `CONFLUENCE_USER`, `CONFLUENCE_TOKEN`, `CONFLUENCE_SERVER`
- `ONPREM_LLM_ENDPOINT`, `LLM_CLUSTER_ENDPOINT` (for hybrid/on-prem)

## Running a Review
- Create or update a pull request in Azure DevOps.
- The pipeline triggers, runs the orchestration script, and posts results to the PR.

---

## Sample Pipeline Configurations

See `samples/ai-code-review-pipeline-cloud.yaml`, `samples/ai-code-review-pipeline-hybrid.yaml`, and `samples/ai-code-review-pipeline-onprem.yaml` for examples.

---

## Troubleshooting & Tips
- Ensure all required modules and scripts are present in the repo.
- Check that all environment variables are set and secrets are available.
- Review logs in Azure DevOps for errors or warnings.
- For custom integrations, add plugins in the `plugins/` folder and update config.

---

For more details, see the [README](../README.md) and [architecture](./architecture.md) documentation.
