#!/bin/bash
echo "Testing file classification..."

INPUT="test/sample-diffs/files.txt"
EXPECTED="test/expected-results/classification.json"

python3 scripts/security/classify.py \
  --input $INPUT \
  --output test-output.json

if ! diff -q test-output.json $EXPECTED; then
    echo "❌ Classification test failed"
    exit 1
else
    echo "✅ Classification test passed"
    rm test-output.json
fi