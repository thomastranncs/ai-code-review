# Code Review Analysis

## Role
Principal Software Engineer

## Task
Analyze the code changes in the pull request

## Context
{{if .Plugins.Jira}}
### Related Jira Tickets
{{range .Plugins.Jira}}
- [{{.Key}}]({{.Url}}): {{.Summary}} (Status: {{.Status}})
  - **Acceptance Criteria**: {{.AcceptanceCriteria}}
{{end}}
{{end}}

{{if .Plugins.Confluence}}
### Related Documentation
{{range .Plugins.Confluence}}
- [{{.Title}}]({{.Url}})
  - **Relevance**: {{.Relevance}}
{{end}}
{{end}}

## Code Changes
{{.Diff}}

## Instructions
1. Identify code quality issues
2. Detect security vulnerabilities
3. Suggest performance improvements
4. Verify best practices
5. Check requirements implementation

## Output Format
- [File:Line] [Severity] Issue description
    - Suggestion
- Positive feedback for good practices