# MCP Utils Schema - Reusable MCP Utilities

## Project Overview

This is a **reusable schema module** that defines cross-cutting concerns for Model Context Protocol (MCP) servers. This module provides standardized types for error handling, progress tracking, cancellation, operation state management, and notifications using CUE (https://cuelang.org/).

**Repository**: https://github.com/thomasbellio/mcp-utils-schema

This module is designed to be imported by any MCP server implementation, providing a consistent foundation for:
- Error responses and handling
- Progress notifications
- Cancellation tokens
- Operation lifecycle management
- MCP protocol notifications

## Your Role

You are building a **foundational utility library** that will be used across multiple MCP server projects. Your schemas must be:

1. **Type-safe**: Strong validation with CUE's constraint system
2. **Composable**: Reusable definitions that can be easily imported
3. **Multi-target**: Generate TypeScript, JSON Schema, and documentation
4. **Well-documented**: Clear descriptions for all types and fields
5. **Stable**: These are foundational types - they should be robust and backward-compatible

## Architecture Context

Before implementing, review these architecture diagrams in `docs/architecture/`:

**Core Systems (Your Focus):**
- `progress-notification-system.mermaid` - Progress tracking schemas
- `cancellation-system.mermaid` - Cancellation token schemas
- `error-handling-system.mermaid` - Error response schemas
- `operation-state-management.mermaid` - Operation state schemas

**Reference:**
- `error-code-taxonomy.mermaid` - Error code ranges and structure (1xxx-6xxx)

## Project Structure

Your implementation should match this structure exactly:

```
mcp-utils-schema/
├── cue.mod/
│   └── module.cue                 # CUE module definition
│
├── docs/
│   └── architecture/
│       ├── cancellation-system.mermaid
│       ├── error-code-taxonomy.mermaid
│       ├── error-handling-system.mermaid
│       ├── operation-state-management.mermaid
│       └── progress-notification-system.mermaid
│
├── schemas/
│   ├── base/
│   │   ├── package.cue            # Package declaration
│   │   ├── primitives.cue         # Base types (Timestamp, IDs, UUIDs)
│   │   └── system_types.cue       # Enums (VerbosityMode, etc.)
│   │
│   ├── core/
│   │   ├── package.cue            # Package declaration
│   │   ├── error_response.cue     # Error handling types
│   │   ├── progress_metrics.cue   # Progress notification types
│   │   ├── cancellation_token.cue # Cancellation types
│   │   └── operation_state.cue    # Operation lifecycle types
│   │
│   └── mcp/
│       ├── package.cue            # Package declaration
│       └── notifications.cue      # MCP notification types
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
│   └── json-schema/
│
├── test/
│   ├── fixtures/                  # Example JSON data
│   │   └── sample_entity.json
│   └── validation/                # CUE validation files
│       ├── error_response.cue
│       └── progress_notification.cue
│
├── .gitignore
├── README.md
├── avante.md                      # This file
└── package.json                   # For TypeScript tooling
```

## Implementation Steps

### Step 1: Initialize CUE Module

Create `cue.mod/module.cue`:

```cue
module: "github.com/thomasbellio/mcp-utils-schema"
language: version: "v0.9.0"
```

**Critical**: This exact module path will be used by other projects to import your schemas.

### Step 2: Define Base Types

#### Primitives (`schemas/base/primitives.cue`)

**Requirements:**

1. **Package Declaration**:
   ```cue
   package base
   ```

2. **UUID Pattern** (foundation for IDs):
   ```cue
   #UUID: string & =~"^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$"
   ```

3. **Timestamp** (ISO 8601 format):
   ```cue
   // ISO 8601 datetime string in UTC
   // Example: "2025-01-15T10:30:00Z"
   #Timestamp: string & =~"^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$"
   ```

4. **Operation ID**:
   ```cue
   // Unique operation identifier
   // Format: "op-{uuid}"
   #OperationId: string & =~"^op-[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$"
   ```

5. **Progress Token**:
   ```cue
   // Progress notification token
   // Format: "pt-{uuid}"
   #ProgressToken: string & =~"^pt-[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$"
   ```

**Validation Rules:**
- UUIDs must be lowercase hexadecimal
- Timestamps must be UTC (ending in 'Z')
- All IDs must follow their specific format patterns

#### System Types (`schemas/base/system_types.cue`)

**Requirements:**

1. **Package Declaration**:
   ```cue
   package base
   ```

2. **Verbosity Mode** (for progress notifications):
   ```cue
   // Verbosity levels for progress notifications
   #VerbosityMode: "coarse" | "normal" | "fine" | "debug"
   ```

   - `coarse`: Only major stage changes
   - `normal`: Stage + percentage updates (default)
   - `fine`: Detailed metrics + messages
   - `debug`: Everything including metadata

**Note**: Keep this file focused only on enums. Don't add system-specific types here (like database types) - those belong in domain-specific schemas.

### Step 3: Define Core System Schemas

#### Error Response Schema (`schemas/core/error_response.cue`)

**Reference**: `docs/architecture/error-handling-system.mermaid` and `error-code-taxonomy.mermaid`

**Requirements:**

1. **Package Declaration**:
   ```cue
   package core
   
   import "github.com/thomasbellio/mcp-utils-schema/base"
   ```

2. **Error Code Taxonomy** (from error-code-taxonomy.mermaid):
   ```cue
   // Base error code type - all codes must be in 1000-6999 range
   #ErrorCode: int & >=1000 & <=6999
   
   // Connection Errors (1xxx)
   #ConnectionErrorCode: #ErrorCode & >=1000 & <2000
   
   // Authentication Errors (2xxx)
   #AuthErrorCode: #ErrorCode & >=2000 & <3000
   
   // Query Errors (3xxx)
   #QueryErrorCode: #ErrorCode & >=3000 & <4000
   
   // Data Errors (4xxx)
   #DataErrorCode: #ErrorCode & >=4000 & <5000
   
   // System Errors (5xxx)
   #SystemErrorCode: #ErrorCode & >=5000 & <6000
   
   // Operation Errors (6xxx)
   #OperationErrorCode: #ErrorCode & >=6000 & <7000
   ```

3. **Error Context** (flexible structure):
   ```cue
   // Context information about an error
   // Allows arbitrary additional fields via "..."
   #ErrorContext: {
       // Name of the operation that failed
       operation?: string
       
       // Stage of operation when error occurred
       stage?: string
       
       // Number of retry attempts made
       retriesAttempted?: int & >=0
       
       // Allow additional custom fields
       ...
   }
   ```

4. **Error Response**:
   ```cue
   // Standard error response structure
   #ErrorResponse: {
       // Numeric error code from taxonomy
       code: #ErrorCode
       
       // Human-readable error message
       message: string & len(message) > 0
       
       // Optional context about the error
       context?: #ErrorContext
       
       // Suggested action to resolve the error
       suggestion?: string
       
       // Stack trace (if available)
       trace?: [...string]
       
       // When the error occurred
       timestamp: base.#Timestamp
       
       // Validation: if trace provided, must not be empty
       if trace != _|_ {
           trace: len(trace) > 0
       }
   }
   ```

5. **Specific Error Types** (with stricter constraints):
   ```cue
   // Connection error - requires operation context
   #ConnectionError: #ErrorResponse & {
       code: #ConnectionErrorCode
       context: {
           operation: string  // Required
           ...
       }
   }
   
   // Authentication error - must include suggestion
   #AuthError: #ErrorResponse & {
       code: #AuthErrorCode
       suggestion: string  // Required
   }
   
   // Query error - requires operation context
   #QueryError: #ErrorResponse & {
       code: #QueryErrorCode
       context: {
           operation: string  // Required
           ...
       }
   }
   ```

**Validation Rules:**
- Error codes must be within defined ranges
- Messages must be non-empty strings
- If trace is provided, it cannot be an empty array
- retriesAttempted must be non-negative
- Specific error types enforce additional requirements

#### Progress Metrics Schema (`schemas/core/progress_metrics.cue`)

**Reference**: `docs/architecture/progress-notification-system.mermaid`

**Requirements:**

1. **Package Declaration**:
   ```cue
   package core
   
   import "github.com/thomasbellio/mcp-utils-schema/base"
   ```

2. **Progress Metrics**:
   ```cue
   // Metrics for tracking operation progress
   #ProgressMetrics: {
       // Current progress value (items processed, bytes transferred, etc.)
       current: int & >=0
       
       // Total expected value (null if unknown)
       total: int | *null
       
       // Unit of measurement (default: "items")
       unit: string | *"items"
       
       // Percentage complete (0-100)
       percentage: float & >=0 & <=100
       
       // Validation: if total is known, percentage must be consistent
       if total != null && total > 0 {
           // Allow 0.01 tolerance for floating point rounding
           percentage: >=((current / total * 100) - 0.01) & <=((current / total * 100) + 0.01)
       }
   }
   ```

3. **Progress Notification**:
   ```cue
   // Progress notification sent during long-running operations
   #ProgressNotification: {
       // Unique identifier for the operation
       operationId: base.#OperationId
       
       // Token for correlating progress notifications
       progressToken: base.#ProgressToken
       
       // Current stage of operation (e.g., "connecting", "processing", "finalizing")
       stage: string
       
       // Progress metrics
       progress: #ProgressMetrics
       
       // Optional human-readable message
       message?: string
       
       // Optional arbitrary metadata (useful for debug verbosity)
       metadata?: {...}
       
       // When this progress update occurred
       timestamp: base.#Timestamp
   }
   ```

**Verbosity Implementation Notes:**
- **Coarse**: Only send notifications when `stage` changes
- **Normal**: Send when stage changes or percentage increases by 5%+
- **Fine**: Send when stage changes, include `message` field
- **Debug**: Send frequently, include `metadata` field

**Validation Rules:**
- `current` must be non-negative
- `total` can be null (unknown total) or a positive integer
- `percentage` must be between 0 and 100
- If total is known, percentage must mathematically match current/total ratio

#### Cancellation Token Schema (`schemas/core/cancellation_token.cue`)

**Reference**: `docs/architecture/cancellation-system.mermaid`

**Requirements:**

1. **Package Declaration**:
   ```cue
   package core
   
   import "github.com/thomasbellio/mcp-utils-schema/base"
   ```

2. **Cancellation Reasons** (enum):
   ```cue
   // Reasons for operation cancellation
   #CancellationReason: "user_requested" | "timeout" | "resource_limit" | "error_threshold"
   ```

   - `user_requested`: User explicitly cancelled
   - `timeout`: Operation exceeded time limit
   - `resource_limit`: System resource exhausted
   - `error_threshold`: Too many errors occurred

3. **Cancellation Source** (enum):
   ```cue
   // Who initiated the cancellation
   #CancellationSource: "client" | "server"
   ```

4. **Cancellation Token**:
   ```cue
   // Token for cooperative cancellation of operations
   #CancellationToken: {
       // Whether cancellation has been requested
       isCancellationRequested: bool
       
       // Why the cancellation was requested
       reason?: #CancellationReason
       
       // Who initiated the cancellation
       source?: #CancellationSource
       
       // When cancellation was requested
       timestamp?: base.#Timestamp
       
       // Validation: if cancellation requested, must provide reason and source
       if isCancellationRequested == true {
           reason: #CancellationReason
           source: #CancellationSource
           timestamp: base.#Timestamp
       }
   }
   ```

**Validation Rules:**
- If `isCancellationRequested` is true, `reason`, `source`, and `timestamp` are required
- If `isCancellationRequested` is false, optional fields may be omitted

**Usage Notes:**
- Services should check `isCancellationRequested` at safe checkpoints
- When true, complete current atomic operation then stop gracefully
- Save partial results before returning with cancellation status

#### Operation State Schema (`schemas/core/operation_state.cue`)

**Reference**: `docs/architecture/operation-state-management.mermaid`

**Requirements:**

1. **Package Declaration**:
   ```cue
   package core
   
   import "github.com/thomasbellio/mcp-utils-schema/base"
   ```

2. **Lifecycle Status** (enum):
   ```cue
   // Operation lifecycle states
   #LifecycleStatus: "created" | "running" | "paused" | "completed" | "failed" | "cancelled"
   ```

   State transitions:
   - `created` → `running`
   - `running` → `paused` | `completed` | `failed` | `cancelled`
   - `paused` → `running`

3. **Operation State**:
   ```cue
   // State of a long-running operation
   #OperationState: {
       // Unique identifier for this operation
       operationId: base.#OperationId
       
       // Name of the tool/function being executed
       toolName: string
       
       // Current lifecycle status
       status: #LifecycleStatus
       
       // When operation started
       startTime: base.#Timestamp
       
       // When operation ended (if completed, failed, or cancelled)
       endTime?: base.#Timestamp
       
       // Current progress
       progress: #ProgressMetrics
       
       // Final result (if completed successfully)
       result?: {...}
       
       // Error information (if failed)
       error?: #ErrorResponse
       
       // Partial results (if cancelled or failed mid-operation)
       partialResults?: {...}
       
       // Validation: terminal states must have endTime
       if status == "completed" || status == "failed" || status == "cancelled" {
           endTime: base.#Timestamp
       }
       
       // Validation: failed status must have error
       if status == "failed" {
           error: #ErrorResponse
       }
       
       // Validation: cancelled status should have partial results
       if status == "cancelled" {
           partialResults: {...}
       }
   }
   ```

4. **Checkpoint** (for resume capability):
   ```cue
   // Checkpoint for resuming an operation
   #Checkpoint: {
       // Serialized state data
       data: {...}
       
       // When checkpoint was created
       timestamp: base.#Timestamp
       
       // Stage/step identifier
       stage: string
   }
   ```

5. **Resume Capability**:
   ```cue
   // Information needed to resume an operation
   #ResumeCapability: {
       // Most recent checkpoint
       checkpoint: #Checkpoint
       
       // List of operations that support resumption
       resumableOperations: [...string]
   }
   ```

**Validation Rules:**
- Terminal states (`completed`, `failed`, `cancelled`) must have `endTime`
- `failed` status must include `error` field
- `cancelled` status should include `partialResults`
- `startTime` must always be present
- Progress must be valid according to `#ProgressMetrics` rules

### Step 4: Define MCP Notification Types

#### Notifications Schema (`schemas/mcp/notifications.cue`)

**Requirements:**

1. **Package Declaration**:
   ```cue
   package mcp
   
   import (
       "github.com/thomasbellio/mcp-utils-schema/base"
       "github.com/thomasbellio/mcp-utils-schema/core"
   )
   ```

2. **Base MCP Notification**:
   ```cue
   // Base structure for MCP protocol notifications
   #Notification: {
       // JSON-RPC method name
       method: string & =~"^notifications/"
       
       // Notification parameters
       params?: {...}
   }
   ```

3. **Progress Notification** (MCP-specific wrapper):
   ```cue
   // MCP progress notification
   #ProgressNotification: #Notification & {
       method: "notifications/progress"
       params: core.#ProgressNotification
   }
   ```

4. **Cancelled Notification**:
   ```cue
   // Notification that an operation was cancelled
   #CancelledNotification: #Notification & {
       method: "notifications/cancelled"
       params: {
           // ID of the request that was cancelled
           requestId?: string
           
           // Reason for cancellation
           reason?: string
           
           // Additional metadata
           _meta?: {...}
       }
   }
   ```

5. **Message Notification** (for logging):
   ```cue
   // Log message from server to client
   #MessageNotification: #Notification & {
       method: "notifications/message"
       params: {
           // Severity level
           level: "debug" | "info" | "warning" | "error"
           
           // Logger name
           logger?: string
           
           // Message data (string or structured)
           data: string | {...}
           
           // Additional metadata
           _meta?: {...}
       }
   }
   ```

**Validation Rules:**
- Method must start with `"notifications/"`
- Params structure must match method-specific requirements
- All notifications may include optional `_meta` field

### Step 5: Create Generation Scripts

#### Main Generation Script (`scripts/generate.sh`)

```bash
#!/bin/bash
set -e

echo "🔨 Generating types from CUE schemas..."

# Clean previous generation
./scripts/clean.sh

# Create output directories
mkdir -p generated/typescript/types
mkdir -p generated/json-schema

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

Make executable: `chmod +x scripts/generate.sh`

#### TypeScript Generation (`scripts/generate_typescript.sh`)

```bash
#!/bin/bash
set -e

echo "Generating TypeScript types from CUE schemas..."

# Export JSON Schema first (CUE doesn't directly export TS)
cue export ./schemas/base/... --out openapi > /tmp/base-schemas.json
cue export ./schemas/core/... --out openapi > /tmp/core-schemas.json
cue export ./schemas/mcp/... --out openapi > /tmp/mcp-schemas.json

# Ensure output directory exists
mkdir -p generated/typescript/types

# Convert JSON Schema to TypeScript
# Requires: npm install (see package.json)
npx json-schema-to-typescript /tmp/base-schemas.json > generated/typescript/types/base.ts
npx json-schema-to-typescript /tmp/core-schemas.json > generated/typescript/types/core.ts
npx json-schema-to-typescript /tmp/mcp-schemas.json > generated/typescript/types/mcp.ts

echo "✅ TypeScript types generated in generated/typescript/types/"
```

Make executable: `chmod +x scripts/generate_typescript.sh`

#### JSON Schema Generation (`scripts/generate_json_schema.sh`)

```bash
#!/bin/bash
set -e

echo "Generating JSON Schemas from CUE..."

# Ensure output directory exists
mkdir -p generated/json-schema

# Export each core schema individually
echo "Exporting core schemas..."
cue export ./schemas/core/error_response.cue --out openapi > generated/json-schema/error-response.json
cue export ./schemas/core/progress_metrics.cue --out openapi > generated/json-schema/progress-metrics.json
cue export ./schemas/core/cancellation_token.cue --out openapi > generated/json-schema/cancellation-token.json
cue export ./schemas/core/operation_state.cue --out openapi > generated/json-schema/operation-state.json

# Export base schemas
echo "Exporting base schemas..."
cue export ./schemas/base/primitives.cue --out openapi > generated/json-schema/primitives.json

# Export MCP schemas
echo "Exporting MCP schemas..."
cue export ./schemas/mcp/notifications.cue --out openapi > generated/json-schema/mcp-notifications.json

echo "✅ JSON Schemas generated in generated/json-schema/"
```

Make executable: `chmod +x scripts/generate_json_schema.sh`

#### Validation Script (`scripts/validate.sh`)

```bash
#!/bin/bash
set -e

echo "Validating CUE schemas..."

# Validate schema syntax
cue vet ./schemas/base/...
cue vet ./schemas/core/...
cue vet ./schemas/mcp/...

# Validate test fixtures against schemas
if [ -d "test/validation" ]; then
    echo "Validating test fixtures..."
    cue vet ./test/validation/...
fi

echo "✅ All schemas valid!"
```

Make executable: `chmod +x scripts/validate.sh`

#### Clean Script (`scripts/clean.sh`)

```bash
#!/bin/bash

echo "🧹 Cleaning generated files..."
rm -rf generated/
echo "Clean complete!"
```

Make executable: `chmod +x scripts/clean.sh`

### Step 6: Create Test Fixtures

#### Error Response Validation (`test/validation/error_response.cue`)

```cue
package validation

import "github.com/thomasbellio/mcp-utils-schema/core"

// Example valid error response
validError: core.#ErrorResponse & {
    code: 1001
    message: "Connection timeout"
    context: {
        operation: "connect"
        stage: "initial"
        retriesAttempted: 3
    }
    suggestion: "Check network connectivity and firewall rules"
    timestamp: "2025-01-15T10:30:00Z"
}

// Example connection error with required fields
validConnectionError: core.#ConnectionError & {
    code: 1002
    message: "Connection refused"
    context: {
        operation: "database_connect"
        stage: "tcp_connect"
    }
    timestamp: "2025-01-15T10:30:00Z"
}
```

#### Progress Notification Validation (`test/validation/progress_notification.cue`)

```cue
package validation

import "github.com/thomasbellio/mcp-utils-schema/core"

// Example progress notification
validProgress: core.#ProgressNotification & {
    operationId: "op-550e8400-e29b-41d4-a716-446655440000"
    progressToken: "pt-550e8400-e29b-41d4-a716-446655440001"
    stage: "processing"
    progress: {
        current: 42
        total: 100
        unit: "records"
        percentage: 42.0
    }
    message: "Processing records"
    timestamp: "2025-01-15T10:30:00Z"
}

// Example with unknown total
validProgressUnknownTotal: core.#ProgressNotification & {
    operationId: "op-550e8400-e29b-41d4-a716-446655440002"
    progressToken: "pt-550e8400-e29b-41d4-a716-446655440003"
    stage: "downloading"
    progress: {
        current: 1024
        total: null
        unit: "bytes"
        percentage: 0
    }
    timestamp: "2025-01-15T10:30:00Z"
}
```

#### Sample Entity Fixture (`test/fixtures/sample_entity.json`)

```json
{
  "operationId": "op-550e8400-e29b-41d4-a716-446655440000",
  "toolName": "discover_schema",
  "status": "running",
  "startTime": "2025-01-15T10:30:00Z",
  "progress": {
    "current": 15,
    "total": 127,
    "unit": "tables",
    "percentage": 11.81
  }
}
```

### Step 7: Create Package Configuration

#### Package.json

```json
{
  "name": "mcp-utils-schema",
  "version": "1.0.0",
  "description": "Reusable CUE schemas for MCP server utilities",
  "repository": {
    "type": "git",
    "url": "https://github.com/thomasbellio/mcp-utils-schema.git"
  },
  "scripts": {
    "generate": "./scripts/generate.sh",
    "validate": "./scripts/validate.sh",
    "clean": "./scripts/clean.sh"
  },
  "devDependencies": {
    "json-schema-to-typescript": "^14.0.0"
  },
  "keywords": [
    "mcp",
    "model-context-protocol",
    "schema",
    "cue",
    "typescript"
  ],
  "author": "Thomas Bellio",
  "license": "MIT"
}
```

### Step 8: Documentation

Create `README.md`:

```markdown
# MCP Utils Schema

Reusable CUE schemas for Model Context Protocol (MCP) server utilities.

**Repository**: https://github.com/thomasbellio/mcp-utils-schema

## Overview

This module provides standardized, type-safe schemas for cross-cutting concerns in MCP servers:

- ✅ **Error Handling** - Structured error responses with taxonomy (1xxx-6xxx)
- ✅ **Progress Tracking** - Progress notifications with metrics
- ✅ **Cancellation** - Cooperative cancellation tokens
- ✅ **Operation State** - Lifecycle management for long-running operations
- ✅ **MCP Notifications** - Standard MCP protocol notifications

## Installation

### Prerequisites

- CUE v0.9.0 or later: https://cuelang.org/docs/install/
- Node.js (for TypeScript generation)

### Using in Your Project

```bash
# Add as a CUE dependency
cue get github.com/thomasbellio/mcp-utils-schema@v1.0.0
```

Then import in your schemas:

```cue
import (
    "github.com/thomasbellio/mcp-utils-schema/base"
    "github.com/thomasbellio/mcp-utils-schema/core"
)

#MyTool: {
    input: {
        verbose: base.#VerbosityMode
        cancellationToken: core.#CancellationToken
    }
    output: {
        result: {...}
        error?: core.#ErrorResponse
    }
}
```

## Quick Start

```bash
# Validate all schemas
./scripts/validate.sh

# Generate TypeScript types and JSON Schemas
./scripts/generate.sh

# Clean generated files
./scripts/clean.sh
```

## Schema Organization

### Base (`schemas/base/`)

Foundational types used across all schemas:

- `primitives.cue` - UUID, Timestamp, OperationId, ProgressToken
- `system_types.cue` - VerbosityMode enum

### Core (`schemas/core/`)

Core utility schemas:

- `error_response.cue` - Error handling (ErrorResponse, error codes)
- `progress_metrics.cue` - Progress tracking (ProgressMetrics, ProgressNotification)
- `cancellation_token.cue` - Cancellation (CancellationToken, reasons)
- `operation_state.cue` - Operation lifecycle (OperationState, resume capability)

### MCP (`schemas/mcp/`)

MCP protocol-specific schemas:

- `notifications.cue` - Standard MCP notifications

## Error Code Taxonomy

Errors follow a structured taxonomy:

- **1000-1999**: Connection errors
- **2000-2999**: Authentication errors
- **3000-3999**: Query errors
- **4000-4999**: Data errors
- **5000-5999**: System errors
- **6000-6999**: Operation errors

See `docs/architecture/error-code-taxonomy.mermaid` for details.

## Generated Outputs

Running `./scripts/generate.sh` produces:

- `generated/typescript/types/` - TypeScript type definitions
- `generated/json-schema/` - JSON Schema files

These can be imported by TypeScript/JavaScript projects that consume MCP servers.

## Examples

See `test/validation/` for example usage of all schemas.

## Architecture

See `docs/architecture/` for detailed architecture diagrams:

- Error handling system
- Progress notification system
- Cancellation system
- Operation state management

## Versioning

This project follows semantic versioning:

- **v1.0.x** - Patch: Bug fixes, documentation
- **v1.x.0** - Minor: New features, backward-compatible
- **vx.0.0** - Major: Breaking changes

## Contributing

Contributions welcome! These are foundational schemas, so changes should be:

1. Backward-compatible when possible
2. Well-documented with examples
3. Validated with test fixtures

## License

MIT License - see LICENSE file
```

## Important Guidelines

### CUE Best Practices

1. **Use Definitions (`#TypeName`)**:
   ```cue
   #ErrorResponse: {...}  // ✅ Correct
   ErrorResponse: {...}   // ❌ Wrong
   ```

2. **Package Declarations**:
   ```cue
   package base  // Must be first line
   
   import "github.com/thomasbellio/mcp-utils-schema/core"
   ```

3. **Import Paths**:
   ```cue
   // Absolute imports (for other projects using your schemas)
   import "github.com/thomasbellio/mcp-utils-schema/base"
   
   // Reference
   timestamp: base.#Timestamp
   ```

4. **Constraints**:
   ```cue
   code: int & >=1000 & <=6999  // AND constraints
   total: int | *null            // OR with default
   ```

5. **Conditional Validation**:
   ```cue
   if status == "failed" {
       error: #ErrorResponse  // Required when failed
   }
   ```

### Code Organization

1. **One concept per file**: Don't mix error types with progress types
2. **Minimal base types**: Only truly shared primitives in `base/`
3. **Clear package boundaries**: `base` → `core` → `mcp` (no circular deps)

### Stability Considerations

As a utility library, your schemas should be:

1. **Stable** - Changes should be rare and well-considered
2. **Backward-compatible** - Don't break existing consumers
3. **Well-tested** - Comprehensive test fixtures
4. **Well-documented** - Clear comments and examples

## Success Criteria

Your implementation is complete when:

1. ✅ All required schemas implemented (`base/`, `core/`, `mcp/`)
2. ✅ All scripts executable and working (`chmod +x scripts/*.sh`)
3. ✅ `./scripts/validate.sh` passes with no errors
4. ✅ `./scripts/generate.sh` produces valid TypeScript and JSON Schema
5. ✅ Test fixtures in `test/validation/` validate successfully
6. ✅ README.md is comprehensive with usage examples
7. ✅ Error codes (1xxx-6xxx) properly constrained and documented
8. ✅ All architecture diagram requirements reflected in schemas
9. ✅ Package.json configured with correct repository URL
10. ✅ Module path in `cue.mod/module.cue` matches GitHub URL

## Common Pitfalls to Avoid

1. ❌ Using lowercase for definitions: `#ErrorResponse` not `errorResponse`
2. ❌ Forgetting package declarations at top of files
3. ❌ Creating circular imports between packages
4. ❌ Hardcoding values that should be in base types
5. ❌ Not validating percentage calculations in ProgressMetrics
6. ❌ Forgetting to make scripts executable
7. ❌ Using wrong module path (must match GitHub URL exactly)
8. ❌ Not enforcing required fields in conditional validation

## Questions to Consider

Before you start:

1. Are all error code ranges properly constrained?
2. Does percentage validation handle floating point precision?
3. Are conditional requirements (like "if failed, error required") enforced?
4. Do imports use the correct absolute path?
5. Are all enums exhaustive for their use cases?

## Reference Architecture

Always refer to `docs/architecture/*.mermaid` when:
- Defining field names and types
- Setting validation rules
- Understanding relationships between types
- Determining required vs optional fields

These diagrams are your specification - implement exactly what they describe.

## Final Note

This is a **foundational utility module**. Other projects will depend on it. Precision, correctness, and stability are critical. Take your time to get it right - rushing will cause problems for all downstream consumers.

Good luck! 🚀

