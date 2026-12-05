# Inline agents and how they merge with folder agents.

mock_provider "anthropic" {}

run "inline_only" {
  command = plan

  variables {
    agents = {
      reviewer = {
        description   = "Reviews pull requests."
        system_prompt = "You review pull requests."
        tools         = ["read", "grep", "glob"]
      }
    }
  }

  assert {
    condition     = keys(anthropic_beta_agent.this) == ["reviewer"]
    error_message = "Inline agent should be created without agents_path."
  }

  assert {
    condition     = anthropic_beta_agent.this["reviewer"].description == "Reviews pull requests."
    error_message = "Inline fields should pass through."
  }
}

run "inline_and_folder_are_merged" {
  command = plan

  variables {
    agents_path   = "./tests/fixtures/agents"
    allowed_hosts = ["api.example.com"]
    agents = {
      reviewer = {
        system_prompt = "You review pull requests."
      }
    }
  }

  assert {
    condition     = length(anthropic_beta_agent.this) == 4
    error_message = "Folder and inline agents should be merged."
  }
}

run "inline_wins_on_key_conflict" {
  command = plan

  variables {
    agents_path   = "./tests/fixtures/agents"
    allowed_hosts = ["api.example.com"]
    agents = {
      support-triage = {
        model         = "claude-haiku-5-5"
        system_prompt = "Inline override."
      }
    }
  }

  assert {
    condition     = anthropic_beta_agent.this["support-triage"].model.id == "claude-haiku-5-5"
    error_message = "Inline agent should replace the folder agent with the same key."
  }

  assert {
    condition     = anthropic_beta_agent.this["support-triage"].system == "Inline override."
    error_message = "Inline agent should not pick up the folder prompt file."
  }
}
