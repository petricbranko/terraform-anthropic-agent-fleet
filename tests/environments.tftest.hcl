# Preset and custom environments map to the provider networking schema.

mock_provider "anthropic" {}

variables {
  allowed_hosts = ["api.example.com", "*.internal.example.com"]
  agents = {
    a-locked = { system_prompt = "x", environment = "locked" }
    a-pkg    = { system_prompt = "x", environment = "pkg-managers-only" }
    a-allow  = { system_prompt = "x", environment = "allowlist" }
  }
}

run "locked_has_no_egress" {
  command = plan

  assert {
    condition = (
      length(anthropic_beta_environment.this["locked"].config.cloud.networking.limited.allowed_hosts) == 0 &&
      anthropic_beta_environment.this["locked"].config.cloud.networking.limited.allow_package_managers == false &&
      anthropic_beta_environment.this["locked"].config.cloud.networking.limited.allow_mcp_servers == false
    )
    error_message = "locked should be limited networking with no hosts."
  }

  assert {
    condition     = anthropic_beta_environment.this["locked"].config.cloud.networking.unrestricted == null
    error_message = "locked must not set unrestricted."
  }
}

run "pkg_managers_only" {
  command = plan

  assert {
    condition = (
      length(anthropic_beta_environment.this["pkg-managers-only"].config.cloud.networking.limited.allowed_hosts) == 0 &&
      anthropic_beta_environment.this["pkg-managers-only"].config.cloud.networking.limited.allow_package_managers == true &&
      anthropic_beta_environment.this["pkg-managers-only"].config.cloud.networking.limited.allow_mcp_servers == false
    )
    error_message = "pkg-managers-only should only allow package managers."
  }
}

run "allowlist_uses_allowed_hosts" {
  command = plan

  assert {
    condition     = anthropic_beta_environment.this["allowlist"].config.cloud.networking.limited.allowed_hosts == tolist(["api.example.com", "*.internal.example.com"])
    error_message = "allowlist should use var.allowed_hosts."
  }
}

run "unused_environments_are_not_created" {
  command = plan

  variables {
    agents = {
      only-locked = { system_prompt = "x" }
    }
  }

  assert {
    condition     = keys(anthropic_beta_environment.this) == ["locked"]
    error_message = "Only environments referenced by an agent should be created. Default environment is locked."
  }
}

run "custom_environments" {
  command = plan

  variables {
    environments = {
      data-science = {
        description            = "Python data stack."
        allow_package_managers = true
        packages = {
          pip = ["pandas", "numpy"]
        }
      }
      open = {
        networking = "unrestricted"
      }
      unused = {}
    }
    agents = {
      analyst  = { system_prompt = "x", environment = "data-science" }
      explorer = { system_prompt = "x", environment = "open" }
    }
  }

  assert {
    condition     = toset(keys(anthropic_beta_environment.this)) == toset(["data-science", "open"])
    error_message = "Custom environments should be created when used, and only then."
  }

  assert {
    condition     = anthropic_beta_environment.this["data-science"].config.cloud.packages.pip == tolist(["pandas", "numpy"])
    error_message = "packages should pass through."
  }

  assert {
    condition     = anthropic_beta_environment.this["open"].config.cloud.networking.unrestricted != null && anthropic_beta_environment.this["open"].config.cloud.networking.limited == null
    error_message = "networking = unrestricted should set only the unrestricted block."
  }
}
