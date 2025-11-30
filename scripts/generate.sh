#!/bin/bash
set -e

echo "🔨 Generating types from CUE schemas..."

# Clean previous generation
./scripts/clean.sh

# Create output directories
mkdir -p generated/typescript/types
mkdir -p generated/json-schema
mkdir -p generated/docs

# Validate schemas first
echo "✅ Validating schemas..."
./scripts/validate.sh

# Generate JSON Schemas
echo "📋 Generating JSON Schemas..."
./scripts/generate_json_schema.sh

# Generate TypeScript types
echo "📘 Generating TypeScript types..."
./scripts/generate_typescript.sh

echo "✨ Generation complete!"
