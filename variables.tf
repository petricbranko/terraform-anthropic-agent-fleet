variable "create" {
  description = "Controls whether resources should be created"
  type        = bool
  default     = true
}

################################################################################
# Agents
################################################################################

variable "agents_path" {
  description = "Path to a folder of agent definitions. Each `<key>.yaml` (or `.yml`) file is one agent. The system prompt is read from `<key>.md` in the same folder unless the YAML sets `system_prompt`"
  type        = string
  default     = null

  validation {
    condition     = var.agents_path == null || length(fileset(coalesce(var.agents_path, "."), "*.{yaml,yml}")) > 0
    error_message = "No *.yaml or *.yml files found in agents_path. Check the path, or set agents_path = null."
  }
}

variable "agents" {
  description = <<-EOT
    Map of agents defined inline. Same fields as the YAML files: `model`, `description`, `environment`, `tools`, `web_tools`, `permission_policy`, `system_prompt` (required here). Merged with the agents from `agents_path`; on a key conflict the inline agent replaces the file agent
  EOT
  type        = any
  default     = {}

  validation {
    condition     = can(keys(var.agents))
    error_message = "agents must be a map of agent key to agent definition."
  }
}

variable "default_model" {
  description = "Model ID used for agents that do not set `model`"
  type        = string
  default     = "claude-sonnet-5-5"

  validation {
    condition     = length(trimspace(var.default_model)) > 0
    error_message = "default_model must not be empty."
  }
}

################################################################################
# Environments
################################################################################

variable "environments" {
  description = "Map of custom environments, in addition to the presets `locked`, `pkg-managers-only` and `allowlist`. `networking` is `limited` (default) or `unrestricted`. `packages` maps a package manager (`apt`, `cargo`, `gem`, `go`, `npm`, `pip`) to a list of packages to install"
  type = map(object({
    description            = optional(string)
    networking             = optional(string, "limited")
    allowed_hosts          = optional(list(string), [])
    allow_package_managers = optional(bool, false)
    allow_mcp_servers      = optional(bool, false)
    packages               = optional(map(list(string)), {})
  }))
  default = {}

  validation {
    condition     = length(setintersection(keys(var.environments), ["locked", "pkg-managers-only", "allowlist"])) == 0
    error_message = "Custom environments cannot use the preset names locked, pkg-managers-only or allowlist. Pick another key."
  }

  validation {
    condition     = alltrue([for e in values(var.environments) : contains(["limited", "unrestricted"], e.networking)])
    error_message = "environments[*].networking must be \"limited\" or \"unrestricted\"."
  }

  validation {
    condition     = alltrue([for e in values(var.environments) : e.networking == "limited" || (length(e.allowed_hosts) == 0 && !e.allow_package_managers && !e.allow_mcp_servers)])
    error_message = "allowed_hosts, allow_package_managers and allow_mcp_servers only apply to networking = \"limited\"."
  }

  validation {
    condition     = alltrue([for e in values(var.environments) : length(setsubtract(keys(e.packages), ["apt", "cargo", "gem", "go", "npm", "pip"])) == 0])
    error_message = "environments[*].packages keys must be one of: apt, cargo, gem, go, npm, pip."
  }

  validation {
    condition     = alltrue([for e in values(var.environments) : e.networking == "unrestricted" || e.allow_package_managers || length(flatten(values(e.packages))) == 0])
    error_message = "Installing packages under limited networking requires allow_package_managers = true."
  }

  validation {
    condition     = alltrue([for h in flatten([for e in values(var.environments) : e.allowed_hosts]) : can(regex("^(\\*\\.)?[A-Za-z0-9-]+(\\.[A-Za-z0-9-]+)+$", h))])
    error_message = "allowed_hosts entries must be bare hostnames like \"api.example.com\" or \"*.example.com\". No scheme, port or path."
  }
}

variable "allowed_hosts" {
  description = "Hosts reachable from the `allowlist` preset environment, for example `[\"api.github.com\", \"*.example.com\"]`. No scheme, port or path. Required if any agent uses `allowlist`"
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for h in var.allowed_hosts : can(regex("^(\\*\\.)?[A-Za-z0-9-]+(\\.[A-Za-z0-9-]+)+$", h))])
    error_message = "allowed_hosts entries must be bare hostnames like \"api.example.com\" or \"*.example.com\". No scheme, port or path."
  }
}

################################################################################
# Naming and lifecycle
################################################################################

variable "name_prefix" {
  description = "Prefix added to every agent and environment name, for example `dev-`. Lets several stages share one organization"
  type        = string
  default     = ""
}

variable "deletion_protection" {
  description = "Whether Terraform refuses to destroy or replace agents and environments. Set to `false` and apply before running `terraform destroy`. Dev stacks usually set `false`"
  type        = bool
  default     = true
}
