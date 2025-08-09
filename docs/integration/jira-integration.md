# Jira Integration Guide

## Configuration
1. Set pipeline variables:
```bash
az pipelines variable create --name JIRA_USER --value "your-service-account"
az pipelines variable create --name JIRA_TOKEN --value "your-api-token" --secret
az pipelines variable create --name JIRA_SERVER --value "https://your-jira.com"
```

2. Configure project mapping in `configs/jira/default-mapping.json`:
```json
{
  "branch_patterns": {
    "feature/([A-Z]+-[0-9]+).*": "$1",
    "hotfix/([A-Z]+-[0-9]+).*": "$1"
  }
}
```

## Field Mapping
Map Jira fields to review parameters:
```json
{
  "field_mapping": {
    "acceptance_criteria": "customfield_12345",
    "security_requirements": "customfield_67890"
  }
}
```

## Validation Process
```mermaid
sequenceDiagram
    participant Pipeline
    participant Jira
    Pipeline->>Jira: Get issue WEB-123
    Jira-->>Pipeline: Issue details
    Pipeline->>Pipeline: Validate against AC
    Pipeline-->>PR: Post validation results
```