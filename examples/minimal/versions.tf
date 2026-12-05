terraform {
  required_version = ">= 1.11"

  required_providers {
    anthropic = {
      source = "anthropics/anthropic"
      # The provider is in beta and minor releases may break. Widen this on purpose.
      version = "~> 0.1.0"
    }
  }
}
