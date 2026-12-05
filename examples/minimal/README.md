# Minimal

One agent, defined by `agents/support-triage.yaml` and its prompt `agents/support-triage.md`. It runs in the `locked` environment, which has no network access.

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
| <a name="output_agents"></a> [agents](#output\_agents) | Map of agent key to `{ id, name, version, environment_id }` |
<!-- END_TF_DOCS -->
