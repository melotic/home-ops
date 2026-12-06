variable "litellm_api_base" {
  type        = string
  description = "Gateway URL the provider calls; internal-only, reachable from the tofu controller."
}

variable "litellm_api_key" {
  type        = string
  sensitive   = true
  description = "Gateway master key from 1Password item \"litellm\", field \"master-key\"."
}
