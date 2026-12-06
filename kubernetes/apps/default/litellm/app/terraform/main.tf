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
# After apply or rotation, copy that value into 1Password item "litellm", field "<alias>-key".
locals {
  keys = {
    hermes      = { models = ["openrouter/*"], max_budget = 3, budget_duration = "1d" }
    sillytavern = { models = ["openrouter/*"], max_budget = null, budget_duration = null }
    pi          = { models = ["*"], max_budget = null, budget_duration = null }
    marinara    = { models = ["openrouter/*"], max_budget = null, budget_duration = null }
    karakeep    = { models = ["*", "bge-m3"], max_budget = null, budget_duration = null }
    sure        = { models = ["*"], max_budget = null, budget_duration = null }
    suggestarr  = { models = ["*"], max_budget = null, budget_duration = null }
  }
}

resource "litellm_key" "client" {
  for_each = local.keys

  key_alias       = each.key
  models          = each.value.models
  max_budget      = each.value.max_budget
  budget_duration = each.value.budget_duration
  metadata = {
    managed_by       = "terraform"
    one_password_key = "${each.key}-key"
  }
}
