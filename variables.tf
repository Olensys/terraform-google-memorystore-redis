variable "name" {
  description = "Cluster name. Starts with a lowercase letter; lowercase letters, digits and hyphens; ends with a letter or digit; at most 63 characters."
  type        = string
  validation {
    condition     = can(regex("^[a-z]([a-z0-9-]{0,61}[a-z0-9])?$", var.name))
    error_message = "name must match ^[a-z]([a-z0-9-]{0,61}[a-z0-9])?$ (1 to 63 characters)."
  }
}

variable "context" {
  description = "Deployment context used for naming, tagging and environment-dependent defaults."
  type = object({
    organization = string
    environment  = string
    application  = string
    component    = optional(string)
    owner        = string
    cost_center  = string
    extra_tags   = optional(map(string), {})
  })
  validation {
    condition     = contains(["dev", "staging", "prod", "test", "shared"], var.context.environment)
    error_message = "context.environment must be one of dev, staging, prod, test, shared."
  }
}

variable "project_id" {
  description = "Project that hosts the cluster and its service connection policy."
  type        = string
}

variable "create" {
  description = "Whether to create any resources. Set false to create nothing."
  type        = bool
  default     = true
}

variable "region" {
  description = "Region of the cluster and of the Private Service Connect subnet."
  type        = string
}

variable "network" {
  description = "Consumer network. name is the VPC network name and subnet_name the name of its Private Service Connect subnet (purpose PRIVATE_SERVICE_CONNECT) in var.region."
  type = object({
    name        = string
    subnet_name = string
  })
}

variable "shard_count" {
  description = "Number of shards in the cluster."
  type        = number
  default     = 1
  validation {
    condition     = var.shard_count >= 1 && floor(var.shard_count) == var.shard_count
    error_message = "shard_count must be a whole number >= 1."
  }
}

variable "replica_count" {
  description = "Replicas per shard (0, 1 or 2). Null resolves to 1 in prod and 0 elsewhere."
  type        = number
  default     = null
  validation {
    condition     = var.replica_count == null || contains([0, 1, 2], var.replica_count)
    error_message = "replica_count must be null, 0, 1 or 2."
  }
}

variable "node_type" {
  description = "Node type of every shard."
  type        = string
  default     = "REDIS_STANDARD_SMALL"
  validation {
    condition     = contains(["REDIS_SHARED_CORE_NANO", "REDIS_STANDARD_SMALL", "REDIS_HIGHMEM_MEDIUM", "REDIS_HIGHMEM_XLARGE"], var.node_type)
    error_message = "node_type must be one of REDIS_SHARED_CORE_NANO, REDIS_STANDARD_SMALL, REDIS_HIGHMEM_MEDIUM, REDIS_HIGHMEM_XLARGE."
  }
}

variable "auth_enabled" {
  description = "Enable IAM authentication (AUTH_MODE_IAM_AUTH). Redis Cluster uses IAM, not a password."
  type        = bool
  default     = true
}

variable "transit_encryption" {
  description = "Enable in-transit encryption (TLS with server authentication)."
  type        = bool
  default     = true
}

variable "persistence" {
  description = "Data persistence. mode is DISABLED, RDB (snapshots every rdb_snapshot_period: ONE_HOUR, SIX_HOURS, TWELVE_HOURS or TWENTY_FOUR_HOURS) or AOF (a log of every write, flushed with aof_append_fsync: NEVER, EVERYSEC or ALWAYS). Null leaves it to the service default, which is no persistence: data is lost when a node restarts. Set it when Redis holds data that cannot be rebuilt."
  type = object({
    mode                = string
    rdb_snapshot_period = optional(string, "SIX_HOURS")
    aof_append_fsync    = optional(string, "EVERYSEC")
  })
  default = null
  validation {
    condition     = var.persistence == null || contains(["DISABLED", "RDB", "AOF"], try(var.persistence.mode, ""))
    error_message = "persistence.mode must be DISABLED, RDB or AOF."
  }
  validation {
    condition     = var.persistence == null || contains(["ONE_HOUR", "SIX_HOURS", "TWELVE_HOURS", "TWENTY_FOUR_HOURS"], try(var.persistence.rdb_snapshot_period, ""))
    error_message = "persistence.rdb_snapshot_period must be ONE_HOUR, SIX_HOURS, TWELVE_HOURS or TWENTY_FOUR_HOURS."
  }
  validation {
    condition     = var.persistence == null || contains(["NEVER", "EVERYSEC", "ALWAYS"], try(var.persistence.aof_append_fsync, ""))
    error_message = "persistence.aof_append_fsync must be NEVER, EVERYSEC or ALWAYS."
  }
}

variable "labels" {
  description = "Labels merged onto the cluster, applied last. Must already be normalised by the caller."
  type        = map(string)
  default     = {}
}
