#!/bin/bash
set -eo pipefail

PR_ID=$1
SECURITY=$2

echo "Processing PR $PR_ID in Cloud mode with $SECURITY security"

# Load configuration
CONFIG_FILE="./configs/deployment/cloud-config.yaml"
MODEL=$(yq eval '.deployment.gemini.model' $CONFIG_FILE)

# Generate diff
git diff origin/main..HEAD > pr_diff.txt

# Apply security redaction
python3 ./scripts/security/redact.py \
  --input pr_diff.txt \
  --profile $SECURITY

# Call Gemini API
gemini -m $MODEL -f pr_diff.txt \
  "Review code changes for PR $PR_ID" > review.md

echo "Cloud processing complete"