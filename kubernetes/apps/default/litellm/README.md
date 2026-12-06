# LiteLLM gateway keys

Virtual keys are Terraform state, not git state: the module in `app/terraform` declares each
key's alias, model allowlist and budget, and the provider generates the value. 1Password item
`litellm` (vault Zion) is the only place a key value is kept.

## Creating a key

Add an entry to `locals.keys` in `app/terraform/main.tf` (alias, models, budget), commit, let the
Terraform controller apply, then copy `litellm_key.client["<alias>"].key` from the controller's
output into field `<alias>-key` of the 1Password item.

## Rotating a key

`tofu taint` the resource (or delete it) so the module recreates it, apply, copy the new value into
the same 1Password field, and let ExternalSecret refresh pick it up. The client keeps working only
after its pod has the new value.

## Revoking a key

Remove the entry from `locals.keys` and apply. Deleting the resource deletes the key; the client's
next request is rejected.

## Notes

- The chart reads `LITELLM_MASTER_KEY` from the `litellm-secret` Secret and exposes it to the proxy
  as `PROXY_MASTER_KEY`. Rotating the master key invalidates every issued virtual key's admin access,
  not the keys themselves.
- `LITELLM_SALT_KEY` encrypts stored provider credentials. Changing it makes every stored credential
  undecryptable, so it is fixed for the life of the database.
