terraform {
  required_providers {
    external = {
      source  = "hashicorp/external"
      version = "~> 2.3"
    }
  }
}

variable "bucket" {
  type = string
}

data "external" "billed_cost_by_project" {
  program = [
    "nix", "shell", "nixpkgs#duckdb", "nixpkgs#jq",
    "--command", "bash", "${path.module}/query-focus-export.sh",
  ]

  query = {
    bucket = var.bucket
  }
}

output "summary" {
  value = data.external.billed_cost_by_project.result.summary
}
