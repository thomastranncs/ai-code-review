# Hybrid Deployment Guide

## Requirements
- On-prem server with Docker
- Google Gemini API key
- Minimum 16GB RAM

## Setup Steps

1. **Deploy local LLM**:
   ```bash
   docker run -d -p 11434:11434 ollama/ollama
   ollama pull codellama:13b
   ```

2. **Configure pipeline variables**:
   ```bash
   az pipelines variable create --name ONPREM_LLM_ENDPOINT --value http://your-server:11434
   az pipelines variable create --name SENSITIVE_PATHS --value "/finance/,/healthcare/"
   ```

3. **Update pipeline**:
   ```yaml
   - template: ai-code-review.yml
     parameters:
       deploymentMode: 'hybrid'
   ```

## Verification
1. Create PR with changes in both sensitive and non-sensitive paths
2. Verify processing in pipeline logs
3. Check comments contain both cloud and on-prem analysis