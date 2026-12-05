output "agents" {
  description = "Map of agent key to `{ id, name, version, environment_id }`"
  value       = module.agents.agents
}

output "agent_ids" {
  description = "Map of agent key to agent ID"
  value       = module.agents.agent_ids
}

output "agent_versions" {
  description = "Map of agent key to the current agent version"
  value       = module.agents.agent_versions
}

output "environments" {
  description = "Map of environment key to `{ id, name }`"
  value       = module.agents.environments
}
