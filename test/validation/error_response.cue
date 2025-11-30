package validation

import "github.com/thomasbellio/mcp-utils-schema/schemas/core"

// Example connection error
connectionError: core.#ConnectionError & {
	code:    1001
	message: "Failed to connect to PostgreSQL database"
	context: {
		systemType:       "postgresql"
		operation:        "connect"
		retriesAttempted: 3
	}
	suggestion: "Check that the database server is running and accessible"
	timestamp:  "2025-01-15T10:30:00.000Z"
}

// Example auth error
authError: core.#AuthError & {
	code:       2001
	message:    "Invalid credentials provided"
	suggestion: "Verify your username and password are correct"
	timestamp:  "2025-01-15T10:30:00.000Z"
}

// Example query error
queryError: core.#QueryError & {
	code:    3001
	message: "SQL syntax error in query"
	context: {
		operation: "executeQuery"
		stage:     "parsing"
	}
	suggestion: "Check your SQL syntax"
	timestamp:  "2025-01-15T10:30:00.000Z"
}
