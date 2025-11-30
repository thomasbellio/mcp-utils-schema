package base

// #SystemType represents the type of data system
#SystemType: "postgresql" | "salesforce" | "mongodb" | "filesystem"

// #VerbosityMode represents the level of detail in progress notifications
#VerbosityMode: "coarse" | "normal" | "fine" | "debug"

// #RelationType represents the type of relationship between entities
#RelationType: "one-to-one" | "one-to-many" | "many-to-one" | "many-to-many"
