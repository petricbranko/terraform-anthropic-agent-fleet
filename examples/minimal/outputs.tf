output "agents" {
  description = "Map of agent key to `{ id, name, version, environment_id }`"
  value       = module.agents.agents
}
