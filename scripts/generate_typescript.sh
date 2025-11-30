#!/bin/bash
set -e

echo "Generating TypeScript types..."

# Create output directory
mkdir -p generated/typescript/types

# Export JSON Schema first
echo "Exporting schemas to JSON Schema format..."
cue export ./base/... --out openapi > /tmp/base-schemas.json
cue export ./core/... --out openapi > /tmp/core-schemas.json
cue export ./mcp/... --out openapi > /tmp/mcp-schemas.json

# Check if json-schema-to-typescript is available
if ! command -v json2ts &> /dev/null; then
    echo "⚠️  json-schema-to-typescript not found. Installing locally..."
    npm install json-schema-to-typescript
fi

# Convert JSON Schema to TypeScript
echo "Converting JSON Schemas to TypeScript..."
npx json2ts /tmp/base-schemas.json > generated/typescript/types/base.ts
npx json2ts /tmp/core-schemas.json > generated/typescript/types/core.ts
npx json2ts /tmp/mcp-schemas.json > generated/typescript/types/mcp.ts

echo "TypeScript types generated in generated/typescript/types/"
