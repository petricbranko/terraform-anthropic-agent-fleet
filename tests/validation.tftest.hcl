# Bad definitions fail at plan time, before anything is created.

mock_provider "anthropic" {}

run "unknown_field_in_yaml" {
  command = plan
  variables {
    agents_path = "./tests/fixtures/unknown-field"
  }
  expect_failures = [anthropic_beta_agent.this]
}

run "unparseable_yaml" {
  command = plan
  variables {
    agents_path = "./tests/fixtures/bad-yaml"
  }
  expect_failures = [anthropic_beta_agent.this]
}

run "prompt_set_twice" {
  command = plan
  variables {
    agents_path = "./tests/fixtures/both-prompts"
  }
  expect_failures = [anthropic_beta_agent.this]
}

run "prompt_missing" {
  command = plan
  variables {
    agents_path = "./tests/fixtures/no-prompt"
  }
  expect_failures = [anthropic_beta_agent.this]
}

run "unknown_tool" {
  command = plan
  variables {
    agents_path = "./tests/fixtures/bad-tool"
  }
  expect_failures = [anthropic_beta_agent.this]
}

run "inline_prompt_missing" {
  command = plan
  variables {
    agents = { a = { description = "no prompt" } }
  }
  expect_failures = [anthropic_beta_agent.this]
}

run "empty_prompt" {
  command = plan
  variables {
    agents = { a = { system_prompt = "   " } }
  }
  expect_failures = [anthropic_beta_agent.this]
}

run "unknown_environment" {
  command = plan
  variables {
    agents = { a = { system_prompt = "x", environment = "lockd" } }
  }
  expect_failures = [anthropic_beta_agent.this]
}

run "bad_permission_policy" {
  command = plan
  variables {
    agents = { a = { system_prompt = "x", permission_policy = "yolo" } }
  }
  expect_failures = [anthropic_beta_agent.this]
}

run "wrong_type" {
  command = plan
  variables {
    agents = { a = { system_prompt = "x", tools = "bash" } }
  }
  expect_failures = [anthropic_beta_agent.this]
}

run "allowlist_without_hosts" {
  command = plan
  variables {
    agents = { a = { system_prompt = "x", environment = "allowlist" } }
  }
  expect_failures = [anthropic_beta_environment.this]
}

run "empty_agents_path" {
  command = plan
  variables {
    agents_path = "./tests/fixtures/does-not-exist"
  }
  expect_failures = [var.agents_path]
}

run "agents_not_a_map" {
  command = plan
  variables {
    agents = ["a"]
  }
  expect_failures = [var.agents]
}

run "custom_environment_shadows_preset" {
  command = plan
  variables {
    environments = { locked = {} }
  }
  expect_failures = [var.environments]
}

run "host_with_scheme" {
  command = plan
  variables {
    allowed_hosts = ["https://api.example.com"]
  }
  expect_failures = [var.allowed_hosts]
}

run "packages_without_package_managers" {
  command = plan
  variables {
    environments = { py = { packages = { pip = ["requests"] } } }
  }
  expect_failures = [var.environments]
}
