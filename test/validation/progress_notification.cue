package validation

import "github.com/thomasbellio/mcp-utils-schema/schemas/core"

// Example progress notification
progressNotification: core.#ProgressNotification & {
	operationId:   "op-123e4567-e89b-12d3-a456-426614174000"
	progressToken: "pt-123e4567-e89b-12d3-a456-426614174001"
	stage:         "discovering_entities"
	progress: {
		current:    50
		total:      100
		unit:       "entities"
		percentage: 50.0
	}
	message:   "Discovered 50 out of 100 entities"
	timestamp: "2025-01-15T10:30:00.000Z"
}
