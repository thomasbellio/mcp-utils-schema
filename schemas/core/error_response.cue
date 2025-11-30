package core

import "github.com/thomasbellio/mcp-utils-schema/schemas/base"

// #ErrorCode represents error codes in specific ranges
// 1000-1999: Connection errors
// 2000-2999: Authentication errors
// 3000-3999: Query errors
// 4000-4999: Data errors
// 5000-5999: System errors
// 6000-6999: Operation errors
#ErrorCode: int & >=1000 & <=6999

// #ConnectionErrorCode represents connection error codes (1000-1999)
#ConnectionErrorCode: int & >=1000 & <=1999

// #AuthErrorCode represents authentication error codes (2000-2999)
#AuthErrorCode: int & >=2000 & <=2999

// #QueryErrorCode represents query error codes (3000-3999)
#QueryErrorCode: int & >=3000 & <=3999

// #DataErrorCode represents data error codes (4000-4999)
#DataErrorCode: int & >=4000 & <=4999

// #SystemErrorCode represents system error codes (5000-5999)
#SystemErrorCode: int & >=5000 & <=5999

// #OperationErrorCode represents operation error codes (6000-6999)
#OperationErrorCode: int & >=6000 & <=6999

// #ErrorContext provides dynamic context information for errors
#ErrorContext: {
	systemType?:       base.#SystemType
	operation?:        string
	stage?:            string
	retriesAttempted?: int & >=0
	...
}

// #ErrorResponse represents a structured error response
#ErrorResponse: {
	code:        #ErrorCode
	message:     string & =~".+" // Non-empty string
	context?:    #ErrorContext
	suggestion?: string
	trace?: [...string] // Optional trace with zero or more entries
	timestamp:          base.#Timestamp
}

// #ConnectionError represents a connection error
// Must include systemType in context
#ConnectionError: #ErrorResponse & {
	code: #ConnectionErrorCode
	context: {
		systemType: base.#SystemType
		...
	}
}

// #AuthError represents an authentication error
// Must include suggestion field
#AuthError: #ErrorResponse & {
	code:       #AuthErrorCode
	suggestion: string
}

// #QueryError represents a query error
// Must include operation in context
#QueryError: #ErrorResponse & {
	code: #QueryErrorCode
	context: {
		operation: string
		...
	}
}
