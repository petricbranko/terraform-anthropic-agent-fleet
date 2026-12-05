output "dev_agents" {
  description = "Dev agents: map of agent key to `{ id, name, version, environment_id }`"
  value       = module.dev.agents
}

output "prod_agents" {
  description = "Prod agents: map of agent key to `{ id, name, version, environment_id }`"
  value       = module.prod.agents
}
