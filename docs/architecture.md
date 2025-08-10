# Architecture Guide: AI Code Review Solution

This document describes the architecture and flow of the AI-powered code review solution for Azure DevOps.

## Key Components
- Orchestration scripts in `scripts/ai/`
- PowerShell modules in `modules/`
- Plugin configs in `config/plugins/`
- Security profiles in `config/security-profiles.yaml`
- Pipeline templates in `.azuredevops/templates/`

## Redaction Flow
- Redaction logic is applied based on the selected profile in `config/security-profiles.yaml`.
- Sensitive data is masked before sending code to external AI services.
- Redacted diffs are posted to PRs and, if enabled, to Jira/Confluence.

## Deployment Logic
- Supports Cloud, Hybrid, and On-Prem deployment modes
- Pipeline samples are in `samples/`

## Extensibility
- Add new plugins by creating configs in `config/plugins/` and scripts in `plugins/`
- Update orchestration logic in `scripts/ai/` as needed

For onboarding and usage, see `docs/usage.md` and `docs/tutorial-reference.md`.
