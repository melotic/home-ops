terraform {
  required_version = ">= 1.5.0"

  required_providers {
    litellm = {
      source  = "registry.terraform.io/BerriAI/litellm"
      version = "~> 1.112"
    }
  }
}

provider "litellm" {
  api_base = var.litellm_api_base
  api_key  = var.litellm_api_key
}

# The provider generates each key value and exports it as litellm_key.client["<alias>"].key.
# Consumer values reach the cluster through writeOutputsToSecret, not through 1Password.
locals {
  keys = {
    hermes      = { models = ["openrouter/*", "qwen3.8-27b"], max_budget = 3, budget_duration = "1d" }
    sillytavern = { models = ["openrouter/*", "qwen3.8-27b", "gemma4*"] }
    pi          = { models = ["openrouter/*", "qwen3.8-27b"] }
    marinara    = { models = ["openrouter/*", "qwen3.8-27b", "gemma4*"] }
    karakeep    = { models = ["qwen3.8-27b", "bge-m3"] }
    sure        = { models = ["qwen3.8-27b"] }
    suggestarr  = { models = ["qwen3.8-27b"] }
  }
}

resource "litellm_key" "client" {
  for_each = local.keys

  key_alias       = each.key
  models          = each.value.models
  max_budget      = try(each.value.max_budget, null)
  budget_duration = try(each.value.budget_duration, null)
  metadata = {
    managed_by       = "terraform"
    one_password_key = "${each.key}-key"
  }
}

output "karakeep_key" {
  value     = litellm_key.client["karakeep"].key
  sensitive = true
}

output "sure_key" {
  value     = litellm_key.client["sure"].key
  sensitive = true
}

output "suggestarr_key" {
  value     = litellm_key.client["suggestarr"].key
  sensitive = true
}
