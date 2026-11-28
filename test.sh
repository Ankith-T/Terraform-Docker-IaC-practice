#!/usr/bin/env bash
set -u

EXPECTED="Hello from Terraform-managed Nginx"

echo "Testing http://web from test-client..."
RESPONSE=$(docker exec test-client wget -qO- http://web 2>&1)
STATUS=$?

if [ $STATUS -ne 0 ]; then
  echo "FAIL: request failed (wget exit code $STATUS)"
  echo "$RESPONSE"
  exit 1
fi

if echo "$RESPONSE" | grep -q "$EXPECTED"; then
  echo "PASS: response contained expected content"
  exit 0
else
  echo "FAIL: expected content not found"
  echo "$RESPONSE"
  exit 1
fi
