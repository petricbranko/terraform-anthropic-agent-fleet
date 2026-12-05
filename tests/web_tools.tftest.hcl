# web_search and web_fetch are disabled automatically when the environment
# cannot reach any host, and every other tool follows the `tools` list.

mock_provider "anthropic" {}

variables {
  allowed_hosts = ["api.example.com"]
  agents = {
    locked        = { system_prompt = "x", environment = "locked" }
    pkg           = { system_prompt = "x", environment = "pkg-managers-only" }
    allowlist     = { system_prompt = "x", environment = "allowlist" }
    forced-on     = { system_prompt = "x", environment = "locked", web_tools = true }
    forced-off    = { system_prompt = "x", environment = "allowlist", web_tools = false }
    not-requested = { system_prompt = "x", environment = "allowlist", tools = ["bash"] }
    no-tools      = { system_prompt = "x", tools = [] }
    with-policy   = { system_prompt = "x", permission_policy = "always_ask" }
  }
}

run "tool_flags" {
  command = plan

  # Flatten configs into { tool = enabled } per agent for readable asserts
  assert {
    condition = alltrue([
      for c in anthropic_beta_agent.this["locked"].tools[0].agent_toolset_20260401.configs :
      c.web_search == null && c.web_fetch == null ? true : (try(c.web_search.enabled, c.web_fetch.enabled) == false)
    ])
    error_message = "locked: web tools should be disabled."
  }

  assert {
    condition = alltrue([
      for c in anthropic_beta_agent.this["pkg"].tools[0].agent_toolset_20260401.configs :
      c.web_search == null && c.web_fetch == null ? true : (try(c.web_search.enabled, c.web_fetch.enabled) == false)
    ])
    error_message = "pkg-managers-only: package managers do not open hosts for web tools, so they should be disabled."
  }

  assert {
    condition = alltrue([
      for c in anthropic_beta_agent.this["allowlist"].tools[0].agent_toolset_20260401.configs :
      [for v in values(c) : v.enabled if v != null][0]
    ])
    error_message = "allowlist: all tools including web tools should be enabled."
  }

  assert {
    condition = alltrue([
      for c in anthropic_beta_agent.this["forced-on"].tools[0].agent_toolset_20260401.configs :
      [for v in values(c) : v.enabled if v != null][0]
    ])
    error_message = "web_tools = true should override the auto-disable."
  }

  assert {
    condition = alltrue([
      for c in anthropic_beta_agent.this["forced-off"].tools[0].agent_toolset_20260401.configs :
      c.web_search == null && c.web_fetch == null ? true : (try(c.web_search.enabled, c.web_fetch.enabled) == false)
    ])
    error_message = "web_tools = false should disable web tools even when hosts are allowed."
  }

  assert {
    condition = [
      for c in anthropic_beta_agent.this["not-requested"].tools[0].agent_toolset_20260401.configs :
      [for v in values(c) : v.enabled if v != null][0]
    ] == [true, false, false, false, false, false, false, false]
    error_message = "Only tools listed in tools should be enabled (order: bash, read, write, edit, glob, grep, web_fetch, web_search)."
  }

  assert {
    condition = alltrue([
      for c in anthropic_beta_agent.this["no-tools"].tools[0].agent_toolset_20260401.configs :
      ![for v in values(c) : v.enabled if v != null][0]
    ])
    error_message = "tools = [] should disable every tool."
  }

  assert {
    condition     = length(anthropic_beta_agent.this["locked"].tools[0].agent_toolset_20260401.configs) == 8
    error_message = "Every built-in tool should be listed explicitly."
  }

  assert {
    condition     = anthropic_beta_agent.this["locked"].tools[0].agent_toolset_20260401.default_config.enabled == false
    error_message = "default_config should disable tools not listed, including future ones."
  }

  assert {
    condition     = anthropic_beta_agent.this["with-policy"].tools[0].agent_toolset_20260401.default_config.permission_policy == "always_ask"
    error_message = "permission_policy should set the toolset default."
  }
}
