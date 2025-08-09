# Redaction Rules Configuration

## Default Patterns
```json
{
  "redaction_rules": [
    {
      "pattern": "\\b\\d{3}-\\d{2}-\\d{4}\\b",
      "replacement": "XXX-XX-XXXX",
      "description": "Social Security Numbers"
    },
    {
      "pattern": "\\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Z|a-z]{2,}\\b",
      "replacement": "REDACTED_EMAIL",
      "description": "Email addresses"
    },
    {
      "pattern": "\\b(?:4[0-9]{12}(?:[0-9]{3})?|5[1-5][0-9]{14})\\b",
      "replacement": "REDACTED_CC",
      "description": "Credit card numbers"
    }
  ]
}
```

## Customizing Rules
1. Edit the appropriate profile in `configs/security/`
2. Add new patterns:
```json
{
  "pattern": "\\b(api|access)[-_]?key\\s*=\\s*[\\'\\\"]?[a-zA-Z0-9]+[\\'\\\"]?",
  "replacement": "$1_key = REDACTED",
  "description": "API keys"
}
```
3. Test your changes:
```bash
python3 scripts/security/redact.py --test --pattern "your-pattern"
```

## Pattern Syntax
- Use standard regex syntax
- Test patterns at [regex101.com](https://regex101.com)
- Keep replacements generic