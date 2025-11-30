package core

import "github.com/thomasbellio/mcp-utils-schema/schemas/base"

// #CancellationReason defines why an operation was cancelled
#CancellationReason: "user_requested" | "timeout" | "resource_limit" | "error_threshold"

// #CancellationSource defines who initiated the cancellation
#CancellationSource: "client" | "server"

// #CancellationToken represents a cancellation request
// Note: If isCancellationRequested is true, reason, source, and timestamp should be provided
// This validation is enforced at runtime
#CancellationToken: {
	isCancellationRequested: bool
	reason?:                 #CancellationReason
	source?:                 #CancellationSource
	timestamp?:              base.#Timestamp
}
