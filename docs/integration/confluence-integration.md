# Confluence Integration Guide

This guide explains how to enable and use Confluence integration with the AI Code Review solution.

---

## Prerequisites
- Confluence account and server URL
- Azure DevOps pipeline with access to the shared AI Code Review repo

---

## Setup Steps
1. Add Confluence credentials and server URL as pipeline variables:
   - `CONFLUENCE_USER`, `CONFLUENCE_TOKEN`, `CONFLUENCE_SERVER`
2. Configure Confluence integration settings in `config/plugins/confluence-config.yaml` if needed.
3. Enable Confluence integration in the AI Code Review pipeline template if required.

---

## Usage
- AI-generated review summaries can be posted to Confluence pages.
- Links to documentation and review artifacts are added to PRs for traceability.

---

## Troubleshooting
- Check credentials and permissions.
- Review pipeline logs for integration errors.
- Ensure Confluence server is accessible from build agents.

---

## Additional Resources
- Tutorials: `docs/tutorials/`
- Usage: `docs/usage.md`
- Architecture: `docs/architecture.md`

For further assistance, contact the solution maintainer or refer to the README.md.
