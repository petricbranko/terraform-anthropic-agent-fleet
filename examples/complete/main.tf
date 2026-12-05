provider "anthropic" {
  organization_id = var.organization_id
}

locals {
  name = "ex-${basename(path.cwd)}"
}

module "agents" {
  source = "../../"

  # Folder mode: one agent per YAML file in ./agents
  agents_path = "${path.module}/agents"

  # Inline mode: merged with the folder. On a key conflict the inline agent wins.
  agents = {
    pr-reviewer = {
      description       = "Reviews pull requests for bugs and missing tests."
      environment       = "pkg-managers-only"
      tools             = ["bash", "read", "glob", "grep"]
      permission_policy = "always_ask"
      system_prompt     = file("${path.module}/prompts/pr-reviewer.md")
    }
  }

  default_model = "claude-sonnet-5-5"

  # Hosts for the `allowlist` preset
  allowed_hosts = ["billing.example.com"]

  # Custom environments, next to the presets
  environments = {
    python-data = {
      description            = "Python with the data stack preinstalled."
      allow_package_managers = true
      packages = {
        pip = ["pandas", "pyarrow"]
      }
    }
  }

  name_prefix         = "${local.name}-"
  deletion_protection = false
}
