# MCP Utils Schema

Reusable CUE schemas for Model Context Protocol (MCP) server utilities.

**Repository**: https://github.com/thomasbellio/mcp-utils-schema

## Overview

This module provides standardized, type-safe schemas for cross-cutting concerns in MCP servers:

- **Error Handling** - Structured error responses with taxonomy (1xxx-6xxx)
- **Progress Tracking** - Progress notifications with metrics
- **Cancellation** - Cooperative cancellation tokens
- **Operation State** - Lifecycle management for long-running operations
- **MCP Notifications** - Standard MCP protocol notifications

These schemas are designed to be imported by any MCP server implementation, providing a consistent foundation for common operational patterns.

## Prerequisites

- CUE v0.9.0 or later: https://cuelang.org/docs/install/
- Node.js (for TypeScript generation)

## Installation

Install Node.js dependencies:

```bash
npm install
```

## Quick Start

```bash
# Validate all schemas
npm run validate

# Generate TypeScript types and JSON Schemas
npm run generate

# Clean generated files
npm run clean
```

## Using in Your Project

Import these schemas in your CUE files:

```cue
import (
    "github.com/thomasbellio/mcp-utils-schema/base"
    "github.com/thomasbellio/mcp-utils-schema/core"
)

#MyTool: {
    input: {
        cancellationToken: core.#CancellationToken
    }
    output: {
        result: {...}
        error?: core.#ErrorResponse
    }
}
```

## Schema Organization

### Base (`base/`)

Foundational types used across all schemas:

- **primitives.cue** - UUID, Timestamp, OperationId, ProgressToken
- **system_types.cue** - VerbosityMode enum

### Core (`core/`)

Core utility schemas for common MCP server patterns:

- **error_response.cue** - Error handling with structured error codes (1xxx-6xxx taxonomy)
- **progress_metrics.cue** - Progress tracking with metrics and notifications
- **cancellation_token.cue** - Cooperative cancellation patterns
- **operation_state.cue** - Operation lifecycle management

### MCP (`mcp/`)

MCP protocol-specific notification schemas:

- **notifications.cue** - Standard MCP notifications (progress, cancellation, errors, state changes)

## Error Code Taxonomy

Errors follow a structured taxonomy with specific ranges:

- **1000-1999**: Connection errors
- **2000-2999**: Authentication errors
- **3000-3999**: Query errors
- **4000-4999**: Data errors
- **5000-5999**: System errors
- **6000-6999**: Operation errors

Example:
```cue
errorResponse: core.#ErrorResponse & {
    code: 1001
    message: "Failed to connect to database"
    context: {
        operation: "connect"
        retriesAttempted: 3
    }
    suggestion: "Check that the database server is running and accessible"
    timestamp: "2025-01-15T10:30:00Z"
}
```

## Progress Tracking

Progress notifications support multiple verbosity levels:

- **coarse**: Only major stage changes
- **normal**: Stage + percentage updates
- **fine**: Detailed metrics + messages
- **debug**: Everything including metadata

Example:
```cue
progress: core.#ProgressNotification & {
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
```

## Cancellation

Cooperative cancellation with clear reasons and sources:

```cue
cancellationToken: core.#CancellationToken & {
    isCancellationRequested: true
    reason: "user_requested"
    source: "client"
    timestamp: "2025-01-15T10:30:00Z"
}
```

## Generated Outputs

Running `npm run generate` produces:

- `generated/typescript/types/` - TypeScript type definitions
- `generated/json-schema/` - JSON Schema files

These can be imported by TypeScript/JavaScript projects.

## Examples

See `test/validation/` for complete examples:
- `error_response.cue` - Error handling examples
- `progress_notification.cue` - Progress tracking examples

## Architecture

See `docs/architecture/` for detailed architecture diagrams:

- `error-handling-system.mermaid` - Error response structure
- `error-code-taxonomy.mermaid` - Error code ranges
- `progress-notification-system.mermaid` - Progress tracking
- `cancellation-system.mermaid` - Cancellation patterns
- `operation-state-management.mermaid` - Operation lifecycle

## CUE Best Practices

When using these schemas:

1. **Use Definitions**: All types use `#` prefix (e.g., `#ErrorResponse`)
2. **Absolute Imports**: Use full module path in imports
3. **Constraints**: Leverage CUE's validation with `&` and `|`
4. **Conditional Validation**: Use `if` statements for context-dependent requirements

Example:
```cue
import "github.com/thomasbellio/mcp-utils-schema/core"

myError: core.#AuthError & {
    code: 2001
    message: "Invalid credentials"
    suggestion: "Check your username and password"
    timestamp: "2025-01-15T10:30:00Z"
}
```

## Versioning

This project follows semantic versioning:

- **v1.0.x** - Patch: Bug fixes, documentation
- **v1.x.0** - Minor: New features, backward-compatible
- **vx.0.0** - Major: Breaking changes

## Contributing

Contributions welcome! These are foundational schemas, so changes should be:

1. Backward-compatible when possible
2. Well-documented with examples
3. Validated with test fixtures in `test/validation/`

## License

MIT License
