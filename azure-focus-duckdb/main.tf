terraform {
  required_providers {
    external = {
      source  = "hashicorp/external"
      version = "~> 2.3"
    }
  }
}

variable "storage_account" {
  type = string
}

variable "container" {
  type = string
}

data "external" "billed_cost_by_subscription" {
  program = [
    "nix", "shell", "nixpkgs#duckdb", "nixpkgs#jq",
    "--command", "bash", "${path.module}/query-focus-export.sh",
  ]

  query = {
    storage_account = var.storage_account
    container       = var.container
  }
}

output "summary" {
  value = data.external.billed_cost_by_subscription.result.summary
}
