# MCP Data Intelligence - CUE Schema Module

This module contains all type definitions for the MCP Data Intelligence system using CUE.

## Prerequisites

- CUE v0.9.0 or later: https://cuelang.org/docs/install/
- Node.js (for TypeScript generation)

## Quick Start

```bash
cd cue-modules

# Validate all schemas
./scripts/validate.sh

# Generate types (TypeScript and JSON Schema)
./scripts/generate.sh

# Clean generated files
./scripts/clean.sh
```

## Schema Organization

- `schemas/base/` - Base types used across all schemas (primitives, system types)
- `schemas/core/` - Core system schemas (errors, progress, cancellation, operation state)
- `schemas/mcp/` - MCP tool interface schemas

## Architecture Documentation

Architecture diagrams and documentation are located in the parent `docs/architecture/` directory:

**Core Systems:**
- `high-level-architecture.mermaid` - Overall system structure
- `progress-notification-system.mermaid` - Progress tracking schemas
- `cancellation-system.mermaid` - Cancellation token schemas
- `error-handling-system.mermaid` - Error response schemas
- `operation-state-management.mermaid` - Operation state schemas

**Data Models:**
- `aggregate-definitions.mermaid` - Aggregate definition schemas
- `data-system-adapter-pattern.mermaid` - Adapter configuration schemas
- `seed-execution-flow.mermaid` - Seed template schemas

**Reference:**
- `error-code-taxonomy.mermaid` - Error code ranges and structure
- `mcp-tool-interface.mermaid` - MCP tool schemas

## Adding New Schemas

1. Create `.cue` file in appropriate directory
2. Define schema with `#TypeName` convention
3. Add package declaration: `package category`
4. Import dependencies: `import "github.com/thomasbellio/data-systems-mcp/schemas/base"`
5. Run `./scripts/validate.sh` to check syntax
6. Run `./scripts/generate.sh` to generate types

## Generated Outputs

- `generated/typescript/types/` - TypeScript type definitions
- `generated/json-schema/` - JSON Schema files
- `generated/docs/` - Auto-generated documentation

## Examples

See `test/fixtures/` for example data that validates against schemas.

## Script Reference

### `./scripts/validate.sh`
Validates all CUE schemas for syntax errors and runs validation tests against fixtures.

### `./scripts/generate.sh`
Main generation script that:
1. Cleans previous generated files
2. Validates schemas
3. Generates JSON Schemas
4. Generates TypeScript types

### `./scripts/generate_json_schema.sh`
Exports CUE schemas to JSON Schema format.

### `./scripts/generate_typescript.sh`
Converts JSON Schemas to TypeScript type definitions using `json-schema-to-typescript`.

### `./scripts/clean.sh`
Removes all generated files from the `generated/` directory.

## CUE Best Practices

1. **Use Definitions (`#TypeName`)**:
   - Always use `#` prefix for reusable types: `#ErrorResponse`, not `ErrorResponse`
   - Definitions can be composed and constrained

2. **Package Declarations**:
   - Every `.cue` file must start with `package name`
   - Files in same directory should use same package name

3. **Import Paths**:
   - Import other packages: `import "github.com/thomasbellio/data-systems-mcp/schemas/base"`
   - Reference imported types: `base.#Timestamp`

4. **Constraints**:
   - Use `&` for AND: `int & >0 & <100`
   - Use `|` for OR: `string | int`
   - Use `*` for defaults: `bool | *false`

5. **Validation**:
   - Add validation logic directly in schema
   - Use conditional constraints where needed

## NPM Scripts

You can also use npm scripts for convenience:

```bash
npm run validate      # Validate schemas
npm run generate      # Generate all types
npm run generate:ts   # Generate TypeScript only
npm run generate:json # Generate JSON Schema only
npm run clean         # Clean generated files
```

## Current Schema Status

### Base Types ✅
- Primitives (UUID, Timestamp, OperationId, ProgressToken)
- System types (SystemType, VerbosityMode, RelationType)

### Core Schemas ✅
- Error responses with error code taxonomy
- Progress metrics and notifications
- Cancellation tokens
- Operation state management

### Data Schemas ✅
- Entity and field definitions
- Relationship graphs
- Aggregate definitions
- Seed templates with DAG execution

### Adapter Schemas ✅
- Base adapter configuration
- PostgreSQL adapter
- Salesforce adapter
- MongoDB adapter

### MCP Schemas ✅
- Tool definitions
- Notification types

## Error Code Ranges

- **1000-1999**: Connection errors
- **2000-2999**: Authentication errors
- **3000-3999**: Query errors
- **4000-4999**: Data errors
- **5000-5999**: System errors
- **6000-6999**: Operation errors

## Contributing

When adding new schemas:
1. Review the architecture diagrams in `../docs/architecture/`
2. Follow the naming conventions and package structure
3. Add validation constraints where appropriate
4. Create test fixtures for your schemas
5. Update this README if adding new schema categories

## License

MIT
