locals {
  create = var.create

  # Built-in tools of agent_toolset_20260401
  builtin_tools = ["bash", "read", "write", "edit", "glob", "grep", "web_fetch", "web_search"]
  web_tools     = ["web_fetch", "web_search"]

  agent_fields        = ["model", "description", "environment", "tools", "web_tools", "permission_policy", "system_prompt"]
  permission_policies = ["always_allow", "always_ask", "auto"]
  default_environment = "locked"
}

################################################################################
# Environments
################################################################################

locals {
  preset_environments = {
    locked = {
      description            = "No outbound network access."
      networking             = "limited"
      allowed_hosts          = []
      allow_package_managers = false
      allow_mcp_servers      = false
      packages               = {}
    }
    pkg-managers-only = {
      description            = "Outbound access to public package registries and code hosts only."
      networking             = "limited"
      allowed_hosts          = []
      allow_package_managers = true
      allow_mcp_servers      = false
      packages               = {}
    }
    allowlist = {
      description            = "Outbound access to an explicit list of hosts only."
      networking             = "limited"
      allowed_hosts          = var.allowed_hosts
      allow_package_managers = false
      allow_mcp_servers      = false
      packages               = {}
    }
  }

  environment_definitions = merge(local.preset_environments, var.environments)

  # Under limited networking, web_search and web_fetch can only reach allowed_hosts.
  # Package manager and MCP allowances do not apply to them.
  environment_allows_web = {
    for k, e in local.environment_definitions : k => e.networking == "unrestricted" || length(e.allowed_hosts) > 0
  }

  # Only environments that at least one agent uses are created
  used_environments = toset([for a in values(local.agent_specs) : a.environment])

  environments = local.create ? {
    for k, e in local.environment_definitions : k => e if contains(local.used_environments, k)
  } : {}
}

################################################################################
# Agents
################################################################################

locals {
  agent_files = var.agents_path == null ? [] : sort(fileset(var.agents_path, "*.{yaml,yml}"))

  file_agents = {
    for f in local.agent_files : trimsuffix(trimsuffix(f, ".yaml"), ".yml") => {
      source      = "${var.agents_path}/${f}"
      parsed      = can(yamldecode(file("${var.agents_path}/${f}")))
      spec        = try(yamldecode(file("${var.agents_path}/${f}")), null)
      prompt_path = "${var.agents_path}/${trimsuffix(trimsuffix(f, ".yaml"), ".yml")}.md"
    }
  }

  inline_agents = {
    for k, v in var.agents : k => {
      source      = "agents[\"${k}\"]"
      parsed      = true
      spec        = v
      prompt_path = null
    }
  }

  # Inline agents replace file agents with the same key
  raw_agents = merge(local.file_agents, local.inline_agents)

  # Normalize each definition. Nothing here may fail: problems are collected in
  # `errors` and reported by a precondition, so they show up at plan time with
  # the file name attached.
  agent_inputs = {
    for k, a in local.raw_agents : k => {
      source    = a.source
      parsed    = a.parsed
      is_object = a.spec == null || can(keys(a.spec))
      unknown   = try(sort(setsubtract(keys(a.spec), local.agent_fields)), [])

      model             = try(tostring(a.spec.model), null)
      description       = try(tostring(a.spec.description), null)
      environment       = try(tostring(a.spec.environment), null)
      tools             = try([for t in tolist(a.spec.tools) : tostring(t)], null)
      web_tools         = try(tobool(a.spec.web_tools), null)
      permission_policy = try(tostring(a.spec.permission_policy), null)
      inline_prompt     = try(tostring(a.spec.system_prompt), null)
      file_prompt       = try(file(a.prompt_path), null)
      prompt_path       = a.prompt_path

      # Fields that are set but have the wrong type
      bad_types = compact([
        try(a.spec.model, null) != null && !can(tostring(a.spec.model)) ? "model must be a string" : "",
        try(a.spec.description, null) != null && !can(tostring(a.spec.description)) ? "description must be a string" : "",
        try(a.spec.environment, null) != null && !can(tostring(a.spec.environment)) ? "environment must be a string" : "",
        try(a.spec.tools, null) != null && !can([for t in tolist(a.spec.tools) : tostring(t)]) ? "tools must be a list of tool names" : "",
        try(a.spec.web_tools, null) != null && !can(tobool(a.spec.web_tools)) ? "web_tools must be true or false" : "",
        try(a.spec.permission_policy, null) != null && !can(tostring(a.spec.permission_policy)) ? "permission_policy must be a string" : "",
        try(a.spec.system_prompt, null) != null && !can(tostring(a.spec.system_prompt)) ? "system_prompt must be a string" : "",
      ])
    }
  }

  agent_specs = {
    for k, a in local.agent_inputs : k => {
      model             = coalesce(a.model, var.default_model)
      description       = a.description
      environment       = coalesce(a.environment, local.default_environment)
      tools             = a.tools == null ? local.builtin_tools : distinct(a.tools)
      web_tools         = a.web_tools
      permission_policy = a.permission_policy
      system_prompt     = a.inline_prompt != null ? a.inline_prompt : a.file_prompt

      errors = [for e in compact(concat(
        [a.parsed ? "" : "could not parse YAML"],
        [a.is_object ? "" : "must be a map of fields"],
        [length(a.unknown) == 0 ? "" : "unknown field(s): ${join(", ", a.unknown)}. Allowed: ${join(", ", local.agent_fields)}"],
        a.bad_types,
        [a.inline_prompt != null && a.file_prompt != null ? "system prompt is set twice: remove system_prompt or ${a.prompt_path}" : ""],
        [a.inline_prompt == null && a.file_prompt == null ? (a.prompt_path == null ? "system_prompt is required" : "no system prompt: create ${a.prompt_path} or set system_prompt") : ""],
        [trimspace(a.inline_prompt != null ? a.inline_prompt : (a.file_prompt != null ? a.file_prompt : "x")) == "" ? "system prompt is empty" : ""],
        [contains(keys(local.environment_definitions), coalesce(a.environment, local.default_environment)) ? "" : "environment \"${coalesce(a.environment, local.default_environment)}\" does not exist. Use one of: ${join(", ", keys(local.environment_definitions))}"],
        [length(setsubtract(a.tools == null ? [] : a.tools, local.builtin_tools)) == 0 ? "" : "unknown tool(s): ${join(", ", sort(setsubtract(a.tools == null ? [] : a.tools, local.builtin_tools)))}. Allowed: ${join(", ", local.builtin_tools)}"],
        [a.permission_policy == null || contains(local.permission_policies, coalesce(a.permission_policy, "auto")) ? "" : "permission_policy must be one of: ${join(", ", local.permission_policies)}"],
      )) : "${a.source}: ${e}"]
    }
  }

  agents = local.create ? {
    for k, a in local.agent_specs : k => merge(a, {
      # A web tool is on when it is in `tools` and either `web_tools` says so or,
      # if `web_tools` is unset, the environment lets it reach at least one host.
      tool_enabled = {
        for t in local.builtin_tools : t => contains(a.tools, t) && (
          contains(local.web_tools, t) ? coalesce(a.web_tools, lookup(local.environment_allows_web, a.environment, false)) : true
        )
      }
    })
  } : {}
}
