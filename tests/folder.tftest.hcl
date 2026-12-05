# Folder mode: YAML parsing, prompt files, defaults and naming.

mock_provider "anthropic" {
  mock_resource "anthropic_beta_agent" {
    defaults = {
      id      = "agent_mock"
      version = 1
    }
  }
  mock_resource "anthropic_beta_environment" {
    defaults = {
      id = "env_mock"
    }
  }
}

variables {
  agents_path   = "./tests/fixtures/agents"
  allowed_hosts = ["api.example.com"]
}

run "loads_every_yaml_and_yml_file" {
  command = plan

  assert {
    condition     = toset(keys(anthropic_beta_agent.this)) == toset(["support-triage", "invoice-checker", "log-summarizer"])
    error_message = "Expected one agent per YAML file, keyed by file name."
  }
}

run "reads_prompt_from_md_file" {
  command = plan

  assert {
    condition     = trimspace(anthropic_beta_agent.this["support-triage"].system) == "You triage support tickets. Reply with a category and a priority."
    error_message = "System prompt should come from support-triage.md."
  }
}

run "reads_inline_system_prompt" {
  command = plan

  assert {
    condition     = anthropic_beta_agent.this["invoice-checker"].system == "You check invoices against purchase orders."
    error_message = "System prompt should come from system_prompt in the YAML."
  }
}

run "applies_defaults" {
  command = plan

  assert {
    condition     = anthropic_beta_agent.this["log-summarizer"].model.id == "claude-sonnet-5-5"
    error_message = "Agents without model should use default_model."
  }

  assert {
    condition     = anthropic_beta_agent.this["invoice-checker"].model.id == "claude-opus-5-5"
    error_message = "model from YAML should win over default_model."
  }

  assert {
    condition     = anthropic_beta_agent.this["support-triage"].deletion_protection == true
    error_message = "deletion_protection should default to true."
  }
}

run "default_model_is_configurable" {
  command = plan

  variables {
    default_model = "claude-haiku-5-5"
  }

  assert {
    condition     = anthropic_beta_agent.this["log-summarizer"].model.id == "claude-haiku-5-5"
    error_message = "default_model should apply to agents without model."
  }
}

run "name_prefix_applies_to_agents_and_environments" {
  command = plan

  variables {
    name_prefix         = "dev-"
    deletion_protection = false
  }

  assert {
    condition     = anthropic_beta_agent.this["support-triage"].name == "dev-support-triage"
    error_message = "Agent name should be name_prefix + key."
  }

  assert {
    condition     = anthropic_beta_environment.this["locked"].name == "dev-locked"
    error_message = "Environment name should be name_prefix + key."
  }

  assert {
    condition     = anthropic_beta_agent.this["support-triage"].deletion_protection == false && anthropic_beta_environment.this["locked"].deletion_protection == false
    error_message = "deletion_protection should pass through to agents and environments."
  }
}

run "outputs" {
  command = apply

  assert {
    condition     = output.agents["support-triage"] == { id = "agent_mock", name = "support-triage", version = 1, environment_id = "env_mock" }
    error_message = "agents output should expose id, name, version and environment_id."
  }

  assert {
    condition     = output.agent_ids["invoice-checker"] == "agent_mock" && output.agent_versions["invoice-checker"] == 1
    error_message = "agent_ids and agent_versions should be plain maps."
  }

  assert {
    condition     = output.environments["allowlist"] == { id = "env_mock", name = "allowlist" }
    error_message = "environments output should expose id and name."
  }
}
