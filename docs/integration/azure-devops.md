# Azure DevOps Integration Guide

This guide explains how to integrate the AI Code Review solution with Azure DevOps pipelines, including setup, configuration, and troubleshooting.

---

## Prerequisites
- Azure DevOps organization and repository
- Access to the shared AI Code Review repo
- Required service connections (Azure, Jira, Confluence)

---

## Integration Steps
1. Reference the shared pipeline template in your pipeline YAML (see `samples/ai-code-review-pipeline-cloud.yaml`).
2. Configure required variables and secrets in Azure DevOps.
3. Add the AI Code Review stage to your pipeline using the template.
4. Adjust parameters for deployment mode, security profile, and integrations as needed.

---

## Troubleshooting
- Check pipeline logs for errors or warnings.
- Ensure all referenced files and templates exist and are accessible.
- Verify permissions for service connections and variable groups.

---

## Additional Resources
- Tutorials: `docs/tutorials/`
- Usage: `docs/usage.md`
- Architecture: `docs/architecture.md`

For further assistance, contact the solution maintainer or refer to the README.md.
