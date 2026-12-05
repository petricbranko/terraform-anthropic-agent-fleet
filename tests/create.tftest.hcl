# create = false creates nothing, even with valid agents.

mock_provider "anthropic" {}

run "create_false" {
  command = apply

  variables {
    create      = false
    agents_path = "./tests/fixtures/agents"
  }

  assert {
    condition     = length(anthropic_beta_agent.this) == 0 && length(anthropic_beta_environment.this) == 0
    error_message = "No resources should be planned when create = false."
  }

  assert {
    condition     = output.agents == {} && output.environments == {}
    error_message = "Outputs should be empty maps when create = false."
  }
}
