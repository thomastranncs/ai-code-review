#!/bin/bash
set -e

echo "☁️ Configuring Cloud Deployment"

# Validate inputs
if [ -z "$1" ]; then
    echo "Usage: $0 <google-api-key>"
    exit 1
fi

# Set variables
az pipelines variable create --name DEPLOYMENT_MODE --value cloud
az pipelines variable create --name GOOGLE_API_KEY --value "$1"
az pipelines variable create --name SECURITY_PROFILE --value standard

# Install dependencies
pip install -r requirements.txt

echo "✅ Cloud configuration complete"
echo "ℹ️ Remember to configure Jira integration if needed"