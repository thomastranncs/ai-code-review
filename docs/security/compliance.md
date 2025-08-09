# Compliance Standards

## Supported Frameworks
- GDPR
- HIPAA
- SOC 2
- ISO 27001

## Configuration
```json
{
  "gdpr": {
    "data_retention_days": 30,
    "redaction_required": true
  },
  "hipaa": {
    "phi_detection": true
  }
}
```

## Audit Logging
All review activities are logged to:

```
/var/log/ai-code-review/audit.log
```
