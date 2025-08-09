#!/bin/bash
set -e

echo "🔒 Configuring On-Prem Deployment"

# Validate inputs
if [ -z "$1" ]; then
    echo "Usage: $0 <llm-cluster-endpoint>"
    exit 1
fi

# Set variables
az pipelines variable create --name DEPLOYMENT_MODE --value onprem
az pipelines variable create --name LLM_CLUSTER_ENDPOINT --value "$1"
az pipelines variable create --name AIRGAP_MODE --value true

# Install dependencies
pip install -r requirements.txt

echo "✅ On-Prem configuration complete"
echo "ℹ️ Ensure your LLM cluster is accessible at $1"