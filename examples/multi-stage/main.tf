provider "anthropic" {
  organization_id = var.organization_id
}

# Both stages read the same folder, so a merged prompt change reaches dev and
# prod from one commit. Apply with -target=module.dev first to try it in dev.
# Real setups usually keep each stage in its own root module and state.

module "dev" {
  source = "../../"

  agents_path = "${path.module}/agents"

  name_prefix         = "dev-"
  deletion_protection = false
}

module "prod" {
  source = "../../"

  agents_path = "${path.module}/agents"

  name_prefix         = "prod-"
  deletion_protection = true
}
