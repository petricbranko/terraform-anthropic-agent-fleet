provider "anthropic" {
  organization_id = var.organization_id
}

module "agents" {
  source = "../../"

  agents_path = "${path.module}/agents"

  # Lets `terraform destroy` clean up this example. Keep the default (true) for real stacks.
  deletion_protection = false
}
