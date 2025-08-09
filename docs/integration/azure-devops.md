# Azure DevOps Integration

## Branch Policy Configuration

```bash
az repos policy build create \
  --branch main \
  --blocking true \
  --build-definition-id $(Build.DefinitionId) \
  --display-name "AI Code Review" \
  --valid-duration 1440
```

## Required Permissions

- Build: Read & Execute
- Pull Requests: Contribute
- Code: Read

## Environment Variables

| Variable | Required | Description |
|----------|----------|-------------|
| GOOGLE_API_KEY | Cloud/Hybrid | Gemini API key
| JIRA_USER | Optional | Jira service account
| ONPREM_LLM_ENDPOINT | Hybrid/On-Prem | Local LLM endpoint