#!/bin/bash
echo "Running redaction tests..."

TEST_FILE="test/sample-diffs/sample.diff"
EXPECTED="test/expected-results/redacted.diff"

python3 scripts/security/redact.py --input $TEST_FILE --profile strict

if ! diff -q $TEST_FILE $EXPECTED; then
    echo "❌ Test failed: Redaction output differs"
    exit 1
else
    echo "✅ Test passed"
fi