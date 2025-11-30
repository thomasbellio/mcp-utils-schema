#!/bin/bash
set -e

echo "Validating CUE schemas..."

# Validate schema syntax
cue vet ./base/...
cue vet ./core/...
cue vet ./mcp/...

# Validate test fixtures against schemas
if [ -d "test/validation" ]; then
    echo "Validating test fixtures..."
    cue vet ./test/validation/...
fi

echo "✅ All schemas valid!"
