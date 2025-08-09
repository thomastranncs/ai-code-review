#!/bin/bash
set -eo pipefail

PR_ID=$1
SECURITY=$2

echo "Processing PR $PR_ID in On-Prem mode with $SECURITY security"

# Get all changes
git diff origin/main..HEAD > full_diff.txt

# Send to local LLM cluster
curl -X POST ${LLM_CLUSTER_ENDPOINT}/api/review \
  -H "Content-Type: text/plain" \
  -d @full_diff.txt \
  > review.md