#!/bin/bash
set -eo pipefail

PR_ID=$1
SECURITY=$2

echo "Processing PR $PR_ID in Hybrid mode with $SECURITY security"

# Classify files
python3 ./scripts/security/classify.py \
  --input <(git diff --name-only origin/main..HEAD) \
  --output classified_files.json

# Process non-sensitive with Gemini
gemini -m gemini-1.5-flash \
  -f <(git diff origin/main..HEAD -- $(jq -r '.non_sensitive[]' classified_files.json)) \
  > partial_review.md

# Process sensitive with local LLM
curl -X POST ${ONPREM_LLM_ENDPOINT}/api/generate \
  -d @<(git diff origin/main..HEAD -- $(jq -r '.sensitive[]' classified_files.json)) \
  >> partial_review.md

mv partial_review.md review.md