# Every example must plan, so a broken YAML or prompt in an example fails CI.

mock_provider "anthropic" {}

variables {
  organization_id = "00000000-0000-0000-0000-000000000000"
}

run "minimal" {
  command = plan

  module {
    source = "./examples/minimal"
  }

  assert {
    condition     = keys(module.agents.agent_ids) == ["support-triage"]
    error_message = "minimal should plan one agent."
  }
}

run "complete" {
  command = plan

  module {
    source = "./examples/complete"
  }

  assert {
    condition     = toset(keys(module.agents.agent_ids)) == toset(["support-triage", "invoice-checker", "log-summarizer", "data-analyst", "pr-reviewer"])
    error_message = "complete should plan four folder agents and one inline agent."
  }

  assert {
    condition     = toset(keys(module.agents.environments)) == toset(["locked", "allowlist", "pkg-managers-only", "python-data"])
    error_message = "complete should use all three presets and the custom environment."
  }
}

run "multi_stage" {
  command = plan

  module {
    source = "./examples/multi-stage"
  }

  assert {
    condition     = keys(module.dev.agent_ids) == keys(module.prod.agent_ids)
    error_message = "dev and prod should deploy the same agents."
  }
}
