# Consolidated Review Report

## Analysis Summary
Consolidating findings from {{.ChunkCount}} code chunks:

{{range $index, $result := .ChunkResults}}
### Chunk {{add $index 1}} Highlights:
{{$result}}
{{end}}

## System-Wide Assessment
1. Architectural consistency
2. Cross-cutting concerns
3. Security posture
4. Performance characteristics
5. Code quality trends

## Recommendations
- High-priority fixes
- Strategic improvements
- Technical debt assessment
- Follow-up actions