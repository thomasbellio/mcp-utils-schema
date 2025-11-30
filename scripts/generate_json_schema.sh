#!/bin/bash
set -e

echo "Generating JSON Schemas..."

# Create output directory
mkdir -p generated/json-schema

# Export entire packages to JSON Schema format (this resolves cross-file references)
echo "Exporting base schemas..."
cue export ./base/... --out openapi > generated/json-schema/base.json

echo "Exporting core schemas..."
cue export ./core/... --out openapi > generated/json-schema/core.json

echo "Exporting MCP schemas..."
cue export ./mcp/... --out openapi > generated/json-schema/mcp.json

echo "JSON Schemas generated in generated/json-schema/"
