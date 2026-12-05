# Complete

| Agent | Defined in | Environment |
|---|---|---|
| `support-triage` | `agents/` | `locked` |
| `invoice-checker` | `agents/` | `allowlist` (`billing.example.com`), with `web_fetch` on |
| `log-summarizer` | `agents/` | `pkg-managers-only` |
| `data-analyst` | `agents/`, prompt inline in the YAML | `python-data`, a custom environment with pandas preinstalled |
| `pr-reviewer` | inline `agents` map | `pkg-managers-only` |

Names get the `ex-complete-` prefix.

## Usage

```bash
terraform init
terraform plan -var organization_id=<your organization id>
terraform apply -var organization_id=<your organization id>
```

`deletion_protection` is off so `terraform destroy` works. Keep it on for real stacks.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11 |
| <a name="requirement_anthropic"></a> [anthropic](#requirement\_anthropic) | ~> 0.1.0 |

## Providers

No providers.

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_agents"></a> [agents](#module\_agents) | ../../ | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_organization_id"></a> [organization\_id](#input\_organization\_id) | Anthropic organization ID. Run `ant auth status` to see it | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_agent_ids"></a> [agent\_ids](#output\_agent\_ids) | Map of agent key to agent ID |
| <a name="output_agent_versions"></a> [agent\_versions](#output\_agent\_versions) | Map of agent key to the current agent version |
| <a name="output_agents"></a> [agents](#output\_agents) | Map of agent key to `{ id, name, version, environment_id }` |
| <a name="output_environments"></a> [environments](#output\_environments) | Map of environment key to `{ id, name }` |
<!-- END_TF_DOCS -->
