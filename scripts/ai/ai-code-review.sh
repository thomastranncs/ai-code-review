#!/bin/bash
set -eo pipefail

# Parse arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
        --pr-id) PR_ID="$2"; shift ;;
        --repo-path) REPO_PATH="$2"; shift ;;
        --deployment) DEPLOYMENT="$2"; shift ;;
        --security) SECURITY="$2"; shift ;;
        *) echo "Unknown parameter: $1"; exit 1 ;;
    esac
    shift
done

cd "$REPO_PATH"

# Get PR changes
git fetch origin
CHANGES=$(git diff --name-only origin/main..HEAD)

# Process changes based on deployment mode
case "$DEPLOYMENT" in
    cloud)
        ./scripts/ai/cloud-processor.sh "$PR_ID" "$SECURITY"
        ;;
    hybrid)
        ./scripts/ai/hybrid-processor.sh "$PR_ID" "$SECURITY"
        ;;
    onprem)
        ./scripts/ai/onprem-processor.sh "$PR_ID" "$SECURITY"
        ;;
    *)
        echo "Invalid deployment mode: $DEPLOYMENT"
        exit 1
        ;;
esac

# Post results to Azure DevOps
python3 ./scripts/integration/post-comments.py \
    --pr-id "$PR_ID" \
    --review-file ./review-results.md