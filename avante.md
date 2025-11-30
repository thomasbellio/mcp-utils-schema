# MCP Data Intelligence - CUE Schema Module

## Project Overview

This is the **schema definition module** for the MCP Data Intelligence system. All data structures, types, and validation rules are defined here using CUE (https://cuelang.org/). This module generates TypeScript types, JSON Schemas, and documentation that will be consumed by other modules in the system.

## Your Role

You are building the foundational schema layer for a Model Context Protocol (MCP) server that enables AI agents to discover, analyze, and seed data across various data systems (PostgreSQL, Salesforce, MongoDB, etc.). Your schemas must be:

1. **Type-safe**: Strong validation with CUE's constraint system
2. **Composable**: Reusable definitions across schemas
3. **Multi-target**: Generate TypeScript, JSON Schema, and documentation
4. **Well-documented**: Clear descriptions for all types and fields

## Architecture Context

Before implementing, review these architecture diagrams in `../docs/architecture/`:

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

## Project Structure

Create this structure:

```
mcp-data-intelligence-schemas/
├── cue.mod/
│   └── module.cue                 # CUE module definition
│
├── schemas/
│   ├── base/
│   │   ├── primitives.cue         # Base types (Timestamp, IDs, etc.)
│   │   ├── system_types.cue       # SystemType, VerbosityMode enums
│   │   └── package.cue            # Package declaration
│   │
│   ├── core/
│   │   ├── error_response.cue     # Error handling types
│   │   ├── progress_metrics.cue   # Progress notification types
│   │   ├── cancellation_token.cue # Cancellation types
│   │   ├── operation_state.cue    # Operation lifecycle types
│   │   └── package.cue
│   │
│   ├── data/
│   │   ├── entity.cue             # Entity and field definitions
│   │   ├── relationship.cue       # Relationship graph types
│   │   ├── aggregate.cue          # Aggregate definition types
│   │   ├── seed_template.cue      # Seed execution types
│   │   └── package.cue
│   │
│   ├── adapters/
│   │   ├── adapter_config.cue     # Base adapter configuration
│   │   ├── postgresql.cue         # PostgreSQL-specific types
│   │   ├── salesforce.cue         # Salesforce-specific types
│   │   └── package.cue
│   │
│   └── mcp/
│       ├── tools.cue              # MCP tool definitions
│       ├── notifications.cue      # MCP notification types
│       └── package.cue
│
├── scripts/
│   ├── generate.sh                # Main generation script
│   ├── generate_typescript.sh     # Generate TS types
│   ├── generate_json_schema.sh    # Generate JSON Schema
│   ├── validate.sh                # Validate all schemas
│   └── clean.sh                   # Clean generated files
│
├── generated/                     # Generated files (git-ignored)
│   ├── typescript/
│   │   └── types/
│   ├── json-schema/
│   └── docs/
│
├── test/
│   ├── fixtures/                  # Test data to validate against schemas
│   └── validation/                # CUE files that validate fixtures
│
├── .gitignore
├── README.md
└── package.json                   # For TypeScript tooling

```

## Implementation Steps

### Step 1: Initialize CUE Module

Create `cue.mod/module.cue`:

```cue
module: "github.com/your-org/mcp-data-intelligence-schemas"
language: version: "v0.9.0"
```

### Step 2: Define Base Types

In `schemas/base/primitives.cue`:

**Requirements:**
- ISO 8601 timestamp string with validation regex
- Operation ID format: `op-{uuid}`
- Progress token format: `pt-{uuid}`
- UUID validation pattern

**Key Types to Define:**
- `#Timestamp` - ISO 8601 datetime string
- `#OperationId` - Unique operation identifier
- `#ProgressToken` - Progress notification token
- `#UUID` - Standard UUID format

**CUE Patterns to Use:**
- String constraints: `string & =~"pattern"`
- Composition: Define UUID once, compose into IDs
- Comments: Use `//` for field documentation

In `schemas/base/system_types.cue`:

**Requirements:**
- SystemType enum: `"postgresql" | "salesforce" | "mongodb" | "filesystem"`
- VerbosityMode enum: `"coarse" | "normal" | "fine" | "debug"`
- RelationType enum: `"one-to-one" | "one-to-many" | "many-to-one" | "many-to-many"`

**Remember:** Each package file must start with `package base`

### Step 3: Define Core System Schemas

#### Error Response Schema (`schemas/core/error_response.cue`)

Reference: `../docs/architecture/error-handling-system.mermaid` and `error-code-taxonomy.mermaid`

**Requirements:**

1. **Error Code Ranges** (from error-code-taxonomy.mermaid):
   - Connection errors: 1000-1999
   - Auth errors: 2000-2999
   - Query errors: 3000-3999
   - Data errors: 4000-4999
   - System errors: 5000-5999
   - Operation errors: 6000-6999

2. **Error Response Structure**:
   ```cue
   #ErrorResponse: {
       code: #ErrorCode
       message: string & len(message) > 0
       context?: #ErrorContext
       suggestion?: string
       trace?: [...string]
       timestamp: base.#Timestamp
   }
   ```

3. **Error Context** (dynamic fields allowed):
   ```cue
   #ErrorContext: {
       systemType?: base.#SystemType
       operation?: string
       stage?: string
       retriesAttempted?: int & >=0
       ... // Allow additional fields
   }
   ```

4. **Specific Error Types**:
   - `#ConnectionError` - Must include systemType in context
   - `#AuthError` - Must include suggestion field
   - `#QueryError` - Must include operation in context

**Validation Rules:**
- Error codes must be in valid range
- Messages must be non-empty
- If trace exists, must have at least one entry
- retriesAttempted must be non-negative

#### Progress Metrics Schema (`schemas/core/progress_metrics.cue`)

Reference: `../docs/architecture/progress-notification-system.mermaid`

**Requirements:**

1. **Progress Metrics**:
   ```cue
   #ProgressMetrics: {
       current: int & >=0
       total: int | *null  // Nullable with default null
       unit: string | *"items"  // Default to "items"
       percentage: float & >=0 & <=100
   }
   ```

2. **Percentage Validation**:
   - If total is provided and > 0, percentage must match `(current/total) * 100`
   - Allow 0.01 tolerance for floating point

3. **Progress Notification**:
   ```cue
   #ProgressNotification: {
       operationId: base.#OperationId
       progressToken: base.#ProgressToken
       stage: string
       progress: #ProgressMetrics
       message?: string
       metadata?: {...}  // Allow arbitrary metadata
       timestamp: base.#Timestamp
   }
   ```

4. **Verbosity-Specific Fields**:
   - Coarse: Only stage changes
   - Normal: Stage + percentage
   - Fine: Stage + detailed metrics + message
   - Debug: Everything + metadata

#### Cancellation Token Schema (`schemas/core/cancellation_token.cue`)

Reference: `../docs/architecture/cancellation-system.mermaid`

**Requirements:**

1. **Cancellation Token**:
   ```cue
   #CancellationToken: {
       isCancellationRequested: bool
       reason?: string
       source?: "client" | "server"
       timestamp?: base.#Timestamp
   }
   ```

2. **Validation**:
   - If `isCancellationRequested` is true, `reason` and `source` must be provided
   - timestamp should be set when cancellation is requested

3. **Cancellation Reasons** (enum):
   - `"user_requested"` - User explicitly cancelled
   - `"timeout"` - Operation exceeded time limit
   - `"resource_limit"` - System resource exhausted
   - `"error_threshold"` - Too many errors occurred

#### Operation State Schema (`schemas/core/operation_state.cue`)

Reference: `../docs/architecture/operation-state-management.mermaid`

**Requirements:**

1. **Lifecycle Status** (enum):
   - `"created"`, `"running"`, `"paused"`, `"completed"`, `"failed"`, `"cancelled"`

2. **Operation State**:
   ```cue
   #OperationState: {
       operationId: base.#OperationId
       toolName: string
       status: #LifecycleStatus
       startTime: base.#Timestamp
       endTime?: base.#Timestamp
       progress: #ProgressMetrics
       result?: {...}
       error?: #ErrorResponse
       partialResults?: {...}
   }
   ```

3. **State Transition Validation**:
   - If status is `"completed"` or `"failed"`, `endTime` must be provided
   - If status is `"failed"`, `error` must be provided
   - If status is `"cancelled"`, `partialResults` should be provided

4. **Resume Capability**:
   ```cue
   #ResumeCapability: {
       checkpoint: #Checkpoint
       resumableOperations: [...string]
   }
   
   #Checkpoint: {
       data: {...}
       timestamp: base.#Timestamp
       stage: string
   }
   ```

### Step 4: Define Data Model Schemas

#### Entity Schema (`schemas/data/entity.cue`)

Reference: `../docs/architecture/data-system-adapter-pattern.mermaid`

**Requirements:**

1. **Entity Definition**:
   ```cue
   #Entity: {
       name: string & len(name) > 0
       fields: [...#Field] & len(fields) > 0
       primaryKey: [...#Field]
       indexes: [...#Index]
   }
   ```

2. **Field Definition**:
   ```cue
   #Field: {
       name: string & len(name) > 0
       type: #DataType
       nullable: bool | *false
       constraints: [...#Constraint]
   }
   ```

3. **Data Types** (enum):
   - Primitives: `"string"`, `"integer"`, `"float"`, `"boolean"`, `"date"`, `"timestamp"`
   - Complex: `"json"`, `"array"`, `"binary"`

4. **Constraints**:
   ```cue
   #Constraint: {
       type: "unique" | "foreign_key" | "check" | "default"
       definition: string
   }
   ```

#### Relationship Schema (`schemas/data/relationship.cue`)

Reference: `../docs/architecture/data-system-adapter-pattern.mermaid`

**Requirements:**

1. **Relationship**:
   ```cue
   #Relationship: {
       sourceEntity: string
       targetEntity: string
       sourceField: string
       targetField: string
       relationshipType: base.#RelationType
       confidence: float & >=0 & <=1
   }
   ```

2. **Relationship Graph**:
   ```cue
   #RelationshipGraph: {
       relationships: [...#Relationship]
       systemType: base.#SystemType
   }
   ```

3. **Validation**:
   - Source and target entities must be non-empty
   - Confidence must be between 0 and 1
   - For explicit foreign keys, confidence should be 1.0

#### Aggregate Schema (`schemas/data/aggregate.cue`)

Reference: `../docs/architecture/aggregate-definitions.mermaid`

**Requirements:**

1. **Entity Reference**:
   ```cue
   #EntityReference: {
       systemType: base.#SystemType
       entityName: string & len(entityName) > 0
       fields: [...string] | *[]  // Empty means all fields
       filter?: {...}
   }
   ```

2. **Aggregate Dependency**:
   ```cue
   #AggregateDependency: {
       aggregateName: string & len(aggregateName) > 0
       dependencyType: "required" | "optional"
       cardinality: "one" | "many"
   }
   ```

3. **Aggregate Definition**:
   ```cue
   #AggregateDefinition: {
       name: string & =~"^[A-Z][a-zA-Z0-9]*$"  // PascalCase
       description?: string
       entities: [...#EntityReference] & len(entities) > 0
       dependencies: [...#AggregateDependency] | *[]
       seedTemplate?: #SeedTemplate
   }
   ```

4. **Validation**:
   - Aggregate name must be PascalCase
   - Must have at least one entity
   - Dependencies must not create circular references (validate in separate tool)

#### Seed Template Schema (`schemas/data/seed_template.cue`)

Reference: `../docs/architecture/seed-execution-flow.mermaid`

**Requirements:**

1. **Seed Step**:
   ```cue
   #SeedStep: {
       stepId: string & =~"^step-[a-z0-9-]+$"
       entity: #EntityReference
       count: int & >0 | *1
       dataGenerator: string
       dependsOn: [...string]  // stepIds this depends on
   }
   ```

2. **DAG (Directed Acyclic Graph)**:
   ```cue
   #DAG: {
       nodes: [...string]
       edges: [...#DAGEdge]
   }
   
   #DAGEdge: {
       from: string
       to: string
       // Validation: no self-loops
       from != to
   }
   ```

3. **Seed Template**:
   ```cue
   #SeedTemplate: {
       steps: [...#SeedStep] & len(steps) > 0
       dependencyGraph: #DAG
   }
   ```

4. **Validation**:
   - All stepIds must be unique
   - All dependsOn references must exist in steps
   - DAG must have no cycles (validate in separate tool)
   - Step count must be positive

### Step 5: Define Adapter Schemas

#### Adapter Config (`schemas/adapters/adapter_config.cue`)

**Requirements:**

1. **Base Adapter Config**:
   ```cue
   #AdapterConfig: {
       systemType: base.#SystemType
       connectionParams: {...}  // System-specific
       timeout?: int & >0 | *30000  // Default 30 seconds
       retryPolicy?: #RetryPolicy
   }
   ```

2. **Retry Policy**:
   ```cue
   #RetryPolicy: {
       maxRetries: int & >=0 & <=10
       backoffMs: int & >0
       exponential: bool | *true
   }
   ```

#### PostgreSQL Schema (`schemas/adapters/postgresql.cue`)

**Requirements:**

1. **PostgreSQL Connection Params**:
   ```cue
   #PostgreSQLConnectionParams: {
       host: string
       port: int & >0 & <65536 | *5432
       database: string
       username: string
       password: string
       ssl?: bool | *false
       schema?: string | *"public"
   }
   ```

2. **PostgreSQL Adapter Config**:
   ```cue
   #PostgreSQLAdapterConfig: #AdapterConfig & {
       systemType: "postgresql"
       connectionParams: #PostgreSQLConnectionParams
   }
   ```

#### Salesforce Schema (`schemas/adapters/salesforce.cue`)

**Requirements:**

1. **Salesforce Connection Params**:
   ```cue
   #SalesforceConnectionParams: {
       instanceUrl: string & =~"^https://.*salesforce.com$"
       accessToken: string
       apiVersion?: string | *"v59.0"
   }
   ```

2. **Salesforce Adapter Config**:
   ```cue
   #SalesforceAdapterConfig: #AdapterConfig & {
       systemType: "salesforce"
       connectionParams: #SalesforceConnectionParams
   }
   ```

### Step 6: Define MCP Tool Schemas

#### Tools Schema (`schemas/mcp/tools.cue`)

Reference: `../docs/architecture/mcp-tool-interface.mermaid`

**Requirements:**

For each tool, define:
- Tool name
- Description
- Input schema (parameters)
- Output schema (result type)

**Tools to Define:**

1. **discover_schema**:
   ```cue
   #DiscoverSchemaInput: {
       systemType: base.#SystemType
       connectionParams: {...}
       verbose?: base.#VerbosityMode | *"normal"
   }
   
   #DiscoverSchemaOutput: {
       entities: [...#Entity]
       systemType: base.#SystemType
   }
   ```

2. **analyze_relationships**:
   ```cue
   #AnalyzeRelationshipsInput: {
       systemType: base.#SystemType
       connectionParams: {...}
       scope?: [...string]  // Specific entities to analyze
   }
   
   #AnalyzeRelationshipsOutput: {
       relationshipGraph: #RelationshipGraph
   }
   ```

3. **detect_aggregates**:
   ```cue
   #DetectAggregatesInput: {
       relationshipGraph: #RelationshipGraph
       hint?: string  // User guidance
   }
   
   #DetectAggregatesOutput: {
       suggestedAggregates: [...#AggregateDefinition]
   }
   ```

4. **save_aggregate**:
   ```cue
   #SaveAggregateInput: {
       aggregate: #AggregateDefinition
   }
   
   #SaveAggregateOutput: {
       saved: bool
       aggregateName: string
   }
   ```

5. **generate_seed_plan**:
   ```cue
   #GenerateSeedPlanInput: {
       aggregateName: string
       count?: int & >0 | *1
       options?: {...}
   }
   
   #GenerateSeedPlanOutput: {
       seedTemplate: #SeedTemplate
       estimatedDuration?: int  // milliseconds
   }
   ```

6. **execute_seed**:
   ```cue
   #ExecuteSeedInput: {
       seedTemplate: #SeedTemplate
       targetSystem: #AdapterConfig
       dryRun?: bool | *false
   }
   
   #ExecuteSeedOutput: {
       success: bool
       recordsCreated: int & >=0
       partialResults?: {...}
   }
   ```

### Step 7: Create Generation Scripts

#### Main Generation Script (`scripts/generate.sh`)

**Requirements:**

```bash
#!/bin/bash
set -e

echo "🔨 Generating types from CUE schemas..."

# Clean previous generation
./scripts/clean.sh

# Create output directories
mkdir -p generated/typescript/types
mkdir -p generated/json-schema
mkdir -p generated/docs

# Generate TypeScript types
echo "📘 Generating TypeScript types..."
./scripts/generate_typescript.sh

# Generate JSON Schemas
echo "📋 Generating JSON Schemas..."
./scripts/generate_json_schema.sh

# Validate all schemas
echo "✅ Validating schemas..."
./scripts/validate.sh

echo "✨ Generation complete!"
```

#### TypeScript Generation (`scripts/generate_typescript.sh`)

**Requirements:**

```bash
#!/bin/bash
set -e

# Generate TypeScript types from CUE schemas
# Note: CUE doesn't have direct TS export, so we export JSON Schema
# and use json-schema-to-typescript

# Export JSON Schema first
cue export ./schemas/core/... --out openapi > /tmp/core-schemas.json
cue export ./schemas/data/... --out openapi > /tmp/data-schemas.json
cue export ./schemas/adapters/... --out openapi > /tmp/adapter-schemas.json
cue export ./schemas/mcp/... --out openapi > /tmp/mcp-schemas.json

# Convert JSON Schema to TypeScript
# (Requires: npm install -g json-schema-to-typescript)
npx json-schema-to-typescript /tmp/core-schemas.json > generated/typescript/types/core.ts
npx json-schema-to-typescript /tmp/data-schemas.json > generated/typescript/types/data.ts
npx json-schema-to-typescript /tmp/adapter-schemas.json > generated/typescript/types/adapters.ts
npx json-schema-to-typescript /tmp/mcp-schemas.json > generated/typescript/types/mcp.ts

echo "TypeScript types generated in generated/typescript/types/"
```

#### JSON Schema Generation (`scripts/generate_json_schema.sh`)

**Requirements:**

```bash
#!/bin/bash
set -e

# Export each schema package to JSON Schema format
cue export ./schemas/core/error_response.cue --out openapi > generated/json-schema/error-response.json
cue export ./schemas/core/progress_metrics.cue --out openapi > generated/json-schema/progress-metrics.json
cue export ./schemas/core/cancellation_token.cue --out openapi > generated/json-schema/cancellation-token.json
cue export ./schemas/core/operation_state.cue --out openapi > generated/json-schema/operation-state.json

cue export ./schemas/data/entity.cue --out openapi > generated/json-schema/entity.json
cue export ./schemas/data/relationship.cue --out openapi > generated/json-schema/relationship.json
cue export ./schemas/data/aggregate.cue --out openapi > generated/json-schema/aggregate.json
cue export ./schemas/data/seed_template.cue --out openapi > generated/json-schema/seed-template.json

cue export ./schemas/adapters/postgresql.cue --out openapi > generated/json-schema/postgresql-adapter.json
cue export ./schemas/adapters/salesforce.cue --out openapi > generated/json-schema/salesforce-adapter.json

cue export ./schemas/mcp/tools.cue --out openapi > generated/json-schema/mcp-tools.json

echo "JSON Schemas generated in generated/json-schema/"
```

#### Validation Script (`scripts/validate.sh`)

**Requirements:**

```bash
#!/bin/bash
set -e

echo "Validating CUE schemas..."

# Validate schema syntax
cue vet ./schemas/...

# Validate test fixtures against schemas
if [ -d "test/validation" ]; then
    echo "Validating test fixtures..."
    cue vet ./test/validation/...
fi

echo "✅ All schemas valid!"
```

#### Clean Script (`scripts/clean.sh`)

**Requirements:**

```bash
#!/bin/bash

echo "🧹 Cleaning generated files..."
rm -rf generated/
echo "Clean complete!"
```

### Step 8: Create Test Fixtures

In `test/fixtures/`, create sample data that validates against your schemas:

**Example: User Aggregate Fixture**

```cue
// test/validation/user_aggregate.cue
package validation

import "data"

// This fixture must conform to AggregateDefinition schema
userAggregate: data.#AggregateDefinition & {
    name: "User"
    description: "User aggregate with profile and contact information"
    entities: [
        {
            systemType: "postgresql"
            entityName: "users"
            fields: ["id", "username", "email", "created_at"]
        },
        {
            systemType: "postgresql"
            entityName: "user_profiles"
            fields: ["user_id", "first_name", "last_name", "bio"]
        },
        {
            systemType: "postgresql"
            entityName: "addresses"
            fields: ["id", "user_id", "street", "city", "country"]
        }
    ]
    dependencies: []
}
```

Run: `cue vet test/validation/user_aggregate.cue` to validate.

### Step 9: Documentation

Create `README.md`:

**Requirements:**

1. Overview of the schema module
2. How to install CUE
3. How to run generation scripts
4. How to validate schemas
5. How to add new schemas
6. Schema reference documentation

**Example Structure:**

```markdown
# MCP Data Intelligence - Schema Definitions

This module contains all type definitions for the MCP Data Intelligence system using CUE.

## Prerequisites

- CUE v0.9.0 or later: https://cuelang.org/docs/install/
- Node.js (for TypeScript generation)

## Quick Start

```bash
# Validate all schemas
./scripts/validate.sh

# Generate types
./scripts/generate.sh

# Clean generated files
./scripts/clean.sh
```

## Schema Organization

- `schemas/base/` - Base types used across all schemas
- `schemas/core/` - Core system schemas (errors, progress, cancellation)
- `schemas/data/` - Data model schemas (entities, relationships, aggregates)
- `schemas/adapters/` - Adapter configuration schemas
- `schemas/mcp/` - MCP tool interface schemas

## Adding New Schemas

1. Create `.cue` file in appropriate directory
2. Define schema with `#TypeName` convention
3. Add package declaration: `package category`
4. Import dependencies: `import "base"`
5. Run `./scripts/validate.sh` to check syntax
6. Run `./scripts/generate.sh` to generate types

## Generated Outputs

- `generated/typescript/types/` - TypeScript type definitions
- `generated/json-schema/` - JSON Schema files
- `generated/docs/` - Auto-generated documentation

## Examples

See `test/fixtures/` for example data that validates against schemas.
```

## Important Guidelines

### CUE Best Practices

1. **Use Definitions (`#TypeName`)**:
   - Always use `#` prefix for reusable types: `#ErrorResponse`, not `ErrorResponse`
   - Definitions can be composed and constrained

2. **Package Declarations**:
   - Every `.cue` file must start with `package name`
   - Files in same directory should use same package name

3. **Import Paths**:
   - Import other packages: `import "base"`, `import "core"`
   - Reference imported types: `base.#Timestamp`

4. **Constraints**:
   - Use `&` for AND: `int & >0 & <100`
   - Use `|` for OR: `string | int`
   - Use `*` for defaults: `bool | *false`

5. **Validation**:
   - Add validation logic directly in schema
   - Use conditional constraints: `if field != _|_ { ... }`

6. **Documentation**:
   - Add comments above fields: `// Description`
   - Use block comments for complex explanations

### Code Organization

1. **One schema concept per file**:
   - `error_response.cue` - Error types only
   - `progress_metrics.cue` - Progress types only

2. **Shared types in base//**:
   - If type is used in 3+ places, move to `base/`

3. **Package coherence**:
   - Related types in same package
   - Example: `error_response.cue` and `error_codes.cue` both in `core/`

### Validation Strategy

1. **Schema validation**:
   - Run `cue vet` on every change
   - No schema should fail validation

2. **Fixture validation**:
   - Create test fixtures that use your schemas
   - Validate fixtures with `cue vet`

3. **Cross-reference**:
   - Ensure generated JSON Schema matches CUE intent
   - Validate that TypeScript types are correct

## Success Criteria

Your implementation is complete when:

1. ✅ All schemas defined in CUE
2. ✅ All scripts executable and working
3. ✅ `./scripts/validate.sh` passes with no errors
4. ✅ `./scripts/generate.sh` produces valid TypeScript and JSON Schema
5. ✅ Test fixtures validate against schemas
6. ✅ README.md is comprehensive
7. ✅ All error codes (1xxx-6xxx) are properly constrained
8. ✅ All architecture diagram requirements are reflected in schemas

## Common Pitfalls to Avoid

1. ❌ Don't use lowercase for definitions - use `#TypeName`, not `typeName`
2. ❌ Don't forget package declarations
3. ❌ Don't create circular imports
4. ❌ Don't make scripts non-executable (`chmod +x scripts/*.sh`)
5. ❌ Don't forget to validate percentage calculations in ProgressMetrics
6. ❌ Don't allow self-loops in DAG edges
7. ❌ Don't forget PascalCase validation for aggregate names

## Questions to Ask Before Starting

Before you begin implementation, consider:

1. Should I add additional validation constraints based on architecture diagrams?
2. Are there edge cases in the diagrams that need schema constraints?
3. Should any types have more restrictive defaults?
4. Are package boundaries logical and maintainable?

## Reference Architecture

Always refer back to `../docs/architecture/*.mermaid` files when:
- Defining field names
- Setting validation rules
- Understanding type relationships
- Determining required vs optional fields

Good luck! This is the foundation of the entire system - precision and correctness are critical.
```

