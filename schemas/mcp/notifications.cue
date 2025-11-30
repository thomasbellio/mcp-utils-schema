package mcp

import (
	"github.com/thomasbellio/data-systems-mcp/schemas/base"
	"github.com/thomasbellio/data-systems-mcp/schemas/core"
)

// #ProgressNotification represents MCP progress notifications
#ProgressNotification: core.#ProgressNotification

// #CancellationNotification represents MCP cancellation notifications
#CancellationNotification: {
	operationId:       base.#OperationId
	cancellationToken: core.#CancellationToken
	timestamp:         base.#Timestamp
}

// #ErrorNotification represents MCP error notifications
#ErrorNotification: {
	operationId: base.#OperationId
	error:       core.#ErrorResponse
	timestamp:   base.#Timestamp
}

// #StateChangeNotification represents MCP operation state change notifications
#StateChangeNotification: {
	operationId: base.#OperationId
	oldState:    core.#LifecycleStatus
	newState:    core.#LifecycleStatus
	timestamp:   base.#Timestamp
}
