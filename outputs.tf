################################################################################
# Agents
################################################################################

output "agents" {
  description = "Map of agent key to `{ id, name, version, environment_id }`. Start sessions with `id` and `environment_id`; pin with `version`"
  value = {
    for k, a in anthropic_beta_agent.this : k => {
      id             = a.id
      name           = a.name
      version        = a.version
      environment_id = try(anthropic_beta_environment.this[local.agents[k].environment].id, null)
    }
  }
}

output "agent_ids" {
  description = "Map of agent key to agent ID"
  value       = { for k, a in anthropic_beta_agent.this : k => a.id }
}

output "agent_versions" {
  description = "Map of agent key to the current agent version. Increments on every change"
  value       = { for k, a in anthropic_beta_agent.this : k => a.version }
}

################################################################################
# Environments
################################################################################

output "environments" {
  description = "Map of environment key to `{ id, name }`. Only environments used by at least one agent are created"
  value = {
    for k, e in anthropic_beta_environment.this : k => {
      id   = e.id
      name = e.name
    }
  }
}
