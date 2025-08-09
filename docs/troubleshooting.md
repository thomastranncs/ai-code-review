# Troubleshooting Guide

## Common Issues

### No comments in PR
- Check pipeline permissions
- Verify SYSTEM_ACCESSTOKEN has write permissions
- Review `post-comments.py` logs

### Jira integration failing
```bash
curl -u $JIRA_USER:$JIRA_TOKEN $JIRA_SERVER/rest/api/2/issue/WEB-123
```
- Verify credentials
- Check network connectivity
- Validate Jira field IDs

### Processing timeout
1. Reduce diff size:
```yaml
variables:
  MAX_DIFF_FILES: 20
  MAX_DIFF_SIZE_KB: 500
```
2. Use lighter model:
```yaml
parameters:
  geminiModel: gemini-1.0-pro
```

## Debugging Scripts
Add debug flags:
```bash
bash -x scripts/ai/ai-code-review.sh --pr-id 123
```

## Log Locations
| Component | Log Path |
|-----------|----------|
| AI Processor | `./review.log` |
| Security Engine | `./security.log` |
| Jira Connector | `./jira-debug.log` |