################################################################################
# Environments
################################################################################

resource "anthropic_beta_environment" "this" {
  for_each = local.environments

  name                = "${var.name_prefix}${each.key}"
  description         = each.value.description
  deletion_protection = var.deletion_protection

  config = {
    cloud = {
      # Always set networking: a create without it gets unrestricted egress.
      networking = each.value.networking == "unrestricted" ? {
        unrestricted = {}
        limited      = null
        } : {
        unrestricted = null
        limited = {
          allowed_hosts          = each.value.allowed_hosts
          allow_package_managers = each.value.allow_package_managers
          allow_mcp_servers      = each.value.allow_mcp_servers
        }
      }

      packages = length(flatten(values(each.value.packages))) == 0 ? null : {
        type  = "packages"
        apt   = try(each.value.packages.apt, null)
        cargo = try(each.value.packages.cargo, null)
        gem   = try(each.value.packages.gem, null)
        go    = try(each.value.packages.go, null)
        npm   = try(each.value.packages.npm, null)
        pip   = try(each.value.packages.pip, null)
      }
    }
  }

  lifecycle {
    precondition {
      condition     = each.key != "allowlist" || length(var.allowed_hosts) > 0
      error_message = "An agent uses the allowlist environment but allowed_hosts is empty. Set allowed_hosts, or use the locked environment."
    }
  }
}

################################################################################
# Agents
################################################################################

resource "anthropic_beta_agent" "this" {
  for_each = local.agents

  name                = "${var.name_prefix}${each.key}"
  description         = each.value.description
  system              = each.value.system_prompt
  deletion_protection = var.deletion_protection

  model = {
    id = each.value.model
  }

  # Every built-in tool is listed with an explicit enabled flag, so the plan
  # shows exactly which tools an agent has.
  tools = [
    {
      agent_toolset_20260401 = {
        default_config = {
          enabled           = false
          permission_policy = each.value.permission_policy
        }
        configs = [
          for t in local.builtin_tools : { (t) = { enabled = each.value.tool_enabled[t] } }
        ]
      }
    },
  ]

  lifecycle {
    precondition {
      condition     = length(each.value.errors) == 0
      error_message = "Invalid agent definition:\n  ${join("\n  ", each.value.errors)}"
    }
  }
}
