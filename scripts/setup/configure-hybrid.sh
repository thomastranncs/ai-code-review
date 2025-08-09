#!/bin/bash
set -e

echo "🔧 Configuring Hybrid Deployment"

# Validate inputs
if [ -z "$1" ]; then
    echo "Usage: $0 <onprem-endpoint>"
    exit 1
fi

# Set variables
az pipelines variable create --name DEPLOYMENT_MODE --value hybrid
az pipelines variable create --name ONPREM_LLM_ENDPOINT --value "$1"
az pipelines variable create --name SENSITIVE_PATHS --value "/finance/,/healthcare/"

# Install dependencies
pip install -r requirements.txt
docker-compose -f docker/ollama.yml up -d

echo "✅ Hybrid configuration complete"
echo "ℹ️ Remember to configure your on-prem LLM at $1"