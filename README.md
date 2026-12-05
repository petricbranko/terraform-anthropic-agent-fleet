# Anthropic Agent Fleet Terraform module

Terraform module that creates Claude Managed Agents, and the sandbox environments they run in, from a folder of YAML and Markdown files.

[![Terraform Registry](https://img.shields.io/badge/registry-petricbranko%2Fagent--fleet%2Fanthropic-blue)](https://registry.terraform.io/modules/petricbranko/agent-fleet/anthropic)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue)](https://github.com/petricbranko/terraform-anthropic-agent-fleet/blob/main/LICENSE)

## Why

Agent prompts are often edited in a console. When an agent starts misbehaving, nobody can say what changed or when.
With this module every prompt, model and tool change is a pull request. `terraform plan` shows the diff, a teammate reviews it, it ships to dev and then prod, and a bad change is reverted with `git revert`.

## Usage

```
agents/
  support-triage.yaml
  support-triage.md      # system prompt
  invoice-checker.yaml
  invoice-checker.md
```

`agents/support-triage.yaml`:

```yaml
model: claude-sonnet-5-5
description: Triages inbound support tickets.
environment: locked
tools: [bash, read]
```

```hcl
provider "anthropic" {
  organization_id = "<your organization id>"
}

module "agents" {
  source  = "petricbranko/agent-fleet/anthropic"
  version = "~> 0.1"

  agents_path = "${path.module}/agents"
}
```

Each YAML file is one agent. The key is the file name without the extension, and the agent name is `name_prefix` + key.

| Field | Default | Description |
|---|---|---|
| `model` | `default_model` (`claude-sonnet-5-5`) | Model ID. |
| `description` | none | Shown in the console. |
| `environment` | `locked` | A preset below, or a key of `environments`. |
| `tools` | all | Built-in tools to enable: `bash`, `read`, `write`, `edit`, `glob`, `grep`, `web_fetch`, `web_search`. Tools not listed are disabled. |
| `web_tools` | auto | Set `true` or `false` to override the web tool rule in [Notes](#notes). |
| `permission_policy` | provider default | `always_allow`, `always_ask` or `auto` for every tool. |
| `system_prompt` | none | Inline prompt instead of `<key>.md`. Setting both, or neither, is an error. |

Unknown fields, unknown tools, unknown environments, broken YAML and missing prompts fail at `terraform plan`, with the file name in the error.

Agents can also be defined inline. They take the same fields, and `system_prompt` is required. Inline agents are merged with the folder. On a key conflict, the inline agent replaces the file agent.

```hcl
module "agents" {
  source  = "petricbranko/agent-fleet/anthropic"
  version = "~> 0.1"

  agents = {
    pr-reviewer = {
      tools         = ["read", "grep", "glob"]
      system_prompt = file("${path.module}/prompts/pr-reviewer.md")
    }
  }
}
```

An agent is not tied to an environment in the API. The two are paired when a session starts. Use the `agents` output for both IDs:

```hcl
module.agents.agents["support-triage"].id
module.agents.agents["support-triage"].environment_id
```

## Environment presets

| Preset | Network access |
|---|---|
| `locked` | None. |
| `pkg-managers-only` | Public package registries (PyPI, npm, crates.io, Maven, RubyGems, Docker Hub and others) and code hosts (GitHub, GitLab, Bitbucket). Anthropic maintains the host list. |
| `allowlist` | Only the hosts in the `allowed_hosts` variable. |

Only environments used by at least one agent are created.

For anything else, define a custom environment and reference it by key:

```hcl
environments = {
  python-data = {
    allow_package_managers = true
    packages               = { pip = ["pandas", "pyarrow"] }
  }
  internal-api = {
    allowed_hosts = ["api.internal.example.com"]
  }
  open = {
    networking = "unrestricted" # full egress, use with care
  }
}
```

## Prerequisites

- Terraform 1.11 or later.
- The `ant` CLI, logged in with `ant auth login`. `ant auth status` shows your organization ID.
- Unset `ANTHROPIC_API_KEY` and `ANTHROPIC_AUTH_TOKEN`. If either is set, the provider uses it instead of your login, without a warning.
- An organization with access to Claude Managed Agents, and at least the developer role. Admin API keys are not accepted for these resources.
- `organization_id` set in the provider block. Every plan checks that the credentials belong to that organization.

In CI, use a Workload Identity Federation profile through `ANTHROPIC_PROFILE`. See the [provider authentication docs](https://platform.claude.com/docs/en/cli-sdks-libraries/sdks/terraform/authentication).

## Notes

- The `anthropics/anthropic` provider is in beta. Resource arguments can change in minor releases, so this module pins `~> 0.1.0` and stays on 0.x until the provider is stable.
- Every agent change publishes a new agent version. `agent_versions` shows the current one. Sessions that pass only the agent ID use the latest version.
- `deletion_protection` defaults to `true` on agents and environments. To destroy, set it to `false`, run `terraform apply`, then run `terraform destroy`. Removing the argument does not turn protection off. Dev stacks usually set `false`.
- `terraform destroy` deletes environments and archives agents. Archiving cannot be undone.
- Under limited networking, `web_search` and `web_fetch` can reach only `allowed_hosts`. Package manager access does not count. With no allowed hosts they return nothing, so the module disables them unless the environment has `allowed_hosts` or is `unrestricted`. Set `web_tools: true` to keep them on anyway.
- Terraform state contains system prompts. Store it accordingly.
- If an apply fails with a server error during create, the object may exist without being in state. Import it before retrying, or you get a duplicate.

## Examples

- [Minimal](https://github.com/petricbranko/terraform-anthropic-agent-fleet/tree/main/examples/minimal): one agent, one YAML file and one prompt file.
- [Complete](https://github.com/petricbranko/terraform-anthropic-agent-fleet/tree/main/examples/complete): folder and inline agents, all three presets and a custom environment.
- [Multi-stage](https://github.com/petricbranko/terraform-anthropic-agent-fleet/tree/main/examples/multi-stage): one agents folder deployed as dev and prod.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11 |
| <a name="requirement_anthropic"></a> [anthropic](#requirement\_anthropic) | ~> 0.1.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_anthropic"></a> [anthropic](#provider\_anthropic) | ~> 0.1.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [anthropic_beta_agent.this](https://registry.terraform.io/providers/anthropics/anthropic/latest/docs/resources/beta_agent) | resource |
| [anthropic_beta_environment.this](https://registry.terraform.io/providers/anthropics/anthropic/latest/docs/resources/beta_environment) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_agents"></a> [agents](#input\_agents) | Map of agents defined inline. Same fields as the YAML files: `model`, `description`, `environment`, `tools`, `web_tools`, `permission_policy`, `system_prompt` (required here). Merged with the agents from `agents_path`; on a key conflict the inline agent replaces the file agent | `any` | `{}` | no |
| <a name="input_agents_path"></a> [agents\_path](#input\_agents\_path) | Path to a folder of agent definitions. Each `<key>.yaml` (or `.yml`) file is one agent. The system prompt is read from `<key>.md` in the same folder unless the YAML sets `system_prompt` | `string` | `null` | no |
| <a name="input_allowed_hosts"></a> [allowed\_hosts](#input\_allowed\_hosts) | Hosts reachable from the `allowlist` preset environment, for example `["api.github.com", "*.example.com"]`. No scheme, port or path. Required if any agent uses `allowlist` | `list(string)` | `[]` | no |
| <a name="input_create"></a> [create](#input\_create) | Controls whether resources should be created | `bool` | `true` | no |
| <a name="input_default_model"></a> [default\_model](#input\_default\_model) | Model ID used for agents that do not set `model` | `string` | `"claude-sonnet-5-5"` | no |
| <a name="input_deletion_protection"></a> [deletion\_protection](#input\_deletion\_protection) | Whether Terraform refuses to destroy or replace agents and environments. Set to `false` and apply before running `terraform destroy`. Dev stacks usually set `false` | `bool` | `true` | no |
| <a name="input_environments"></a> [environments](#input\_environments) | Map of custom environments, in addition to the presets `locked`, `pkg-managers-only` and `allowlist`. `networking` is `limited` (default) or `unrestricted`. `packages` maps a package manager (`apt`, `cargo`, `gem`, `go`, `npm`, `pip`) to a list of packages to install | <pre>map(object({<br/>    description            = optional(string)<br/>    networking             = optional(string, "limited")<br/>    allowed_hosts          = optional(list(string), [])<br/>    allow_package_managers = optional(bool, false)<br/>    allow_mcp_servers      = optional(bool, false)<br/>    packages               = optional(map(list(string)), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Prefix added to every agent and environment name, for example `dev-`. Lets several stages share one organization | `string` | `""` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_agent_ids"></a> [agent\_ids](#output\_agent\_ids) | Map of agent key to agent ID |
| <a name="output_agent_versions"></a> [agent\_versions](#output\_agent\_versions) | Map of agent key to the current agent version. Increments on every change |
| <a name="output_agents"></a> [agents](#output\_agents) | Map of agent key to `{ id, name, version, environment_id }`. Start sessions with `id` and `environment_id`; pin with `version` |
| <a name="output_environments"></a> [environments](#output\_environments) | Map of environment key to `{ id, name }`. Only environments used by at least one agent are created |
<!-- END_TF_DOCS -->

## License

Apache 2 Licensed. See [LICENSE](https://github.com/petricbranko/terraform-anthropic-agent-fleet/tree/main/LICENSE) for full details.
