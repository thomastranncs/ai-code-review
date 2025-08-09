#!/bin/bash
echo "Testing Jira integration..."

# Mock Jira server
python3 -m http.server 8080 &
SERVER_PID=$!

# Run test
python3 scripts/integration/jira-connector.py \
  --issue TEST-123 \
  --server http://localhost:8080 \
  --user test \
  --token test > jira-output.json

# Verify response
if ! jq -e .fields.summary jira-output.json; then
    echo "❌ Jira test failed - no summary field"
    exit 1
fi

kill $SERVER_PID
echo "✅ Jira integration test passed"