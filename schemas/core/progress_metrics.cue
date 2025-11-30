package core

import "github.com/thomasbellio/data-systems-mcp/schemas/base"

// #ProgressMetrics represents progress tracking metrics
#ProgressMetrics: {
	current:    int & >=0
	total:      int | *null
	unit:       string | *"items"
	percentage: float & >=0 & <=100
}

// #ProgressNotification represents a progress update notification
#ProgressNotification: {
	operationId:   base.#OperationId
	progressToken: base.#ProgressToken
	stage:         string
	progress:      #ProgressMetrics
	message?:      string
	metadata?: {...}
	timestamp: base.#Timestamp
}

// #VerbosityLevel defines what fields are included based on verbosity
// Note: The actual verbosity filtering is handled at runtime
// Coarse: Only stage changes
// Normal: Stage + percentage
// Fine: Stage + detailed metrics + message
// Debug: Everything + metadata
#VerbosityLevel: {
	mode:              base.#VerbosityMode
	includeStage:      bool
	includePercentage: bool
	includeMetrics:    bool
	includeMessage:    bool
	includeMetadata:   bool
}
