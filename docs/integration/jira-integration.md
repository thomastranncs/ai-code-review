# Jira Integration Guide

This guide explains how to enable and configure Jira integration for the AI Code Review solution.

---

## Prerequisites
- Jira account and server URL
- Azure DevOps pipeline with access to the shared AI Code Review repo

---

## Setup Steps
1. Add Jira credentials and server URL as pipeline variables:
   - `JIRA_USER`, `JIRA_TOKEN`, `JIRA_SERVER`
2. Configure Jira field mappings in `config/plugins/jira-config.yaml` if needed.
3. Enable Jira integration in the AI Code Review pipeline template (`jiraEnabled: true`).

---

## Usage
- AI-generated review comments can create or update Jira tickets.
- Ticket status and links are posted to the PR for traceability.

---

## Troubleshooting
- Check credentials and permissions.
- Review pipeline logs for integration errors.
- Ensure Jira server is accessible from build agents.

---

## Additional Resources
- Tutorials: `docs/tutorials/`
- Usage: `docs/usage.md`
- Architecture: `docs/architecture.md`

For further assistance, contact the solution maintainer or refer to the README.md.
