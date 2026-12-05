# Multi-stage

One `agents/` folder, deployed twice:

| Module | Names | Deletion protection |
|---|---|---|
| `dev` | `dev-support-triage`, `dev-log-summarizer` | off |
| `prod` | `prod-support-triage`, `prod-log-summarizer` | on |

A prompt change is one commit. Apply it to dev first, check it, then apply everything:

```bash
terraform apply -target=module.dev -var organization_id=<your organization id>
terraform apply -var organization_id=<your organization id>
```

Here both stages share one root module and one state to keep the example short. Most teams give each stage its own root module and state, and point both at the same folder.

## Destroy

Prod has deletion protection on, so destroy takes two steps:

1. Set `deletion_protection = false` in `module "prod"` and run `terraform apply`.
2. Run `terraform destroy`.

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
| <a name="module_dev"></a> [dev](#module\_dev) | ../../ | n/a |
| <a name="module_prod"></a> [prod](#module\_prod) | ../../ | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_organization_id"></a> [organization\_id](#input\_organization\_id) | Anthropic organization ID. Run `ant auth status` to see it | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_dev_agents"></a> [dev\_agents](#output\_dev\_agents) | Dev agents: map of agent key to `{ id, name, version, environment_id }` |
| <a name="output_prod_agents"></a> [prod\_agents](#output\_prod\_agents) | Prod agents: map of agent key to `{ id, name, version, environment_id }` |
<!-- END_TF_DOCS -->
