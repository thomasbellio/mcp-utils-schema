package core

import "github.com/thomasbellio/data-systems-mcp/schemas/base"

// #LifecycleStatus represents the lifecycle status of an operation
#LifecycleStatus: "created" | "running" | "paused" | "completed" | "failed" | "cancelled"

// #Checkpoint represents a savepoint for resuming operations
#Checkpoint: {
	data:      {...}
	timestamp: base.#Timestamp
	stage:     string
}

// #ResumeCapability defines whether an operation can be resumed
#ResumeCapability: {
	checkpoint:          #Checkpoint
	resumableOperations: [...string]
}

// #OperationState represents the current state of an operation
// Note: Runtime validation should ensure:
// - If status is "completed" or "failed", endTime must be provided
// - If status is "failed", error must be provided  
// - If status is "cancelled", partialResults should be provided
#OperationState: {
	operationId: base.#OperationId
	toolName:    string
	status:      #LifecycleStatus
	startTime:   base.#Timestamp
	endTime?:    base.#Timestamp
	progress:    #ProgressMetrics
	result?: {...}
	error?:          #ErrorResponse
	partialResults?: {...}
}
