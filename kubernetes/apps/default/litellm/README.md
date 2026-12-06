# LiteLLM gateway keys

Virtual keys are Terraform state: `app/terraform` declares each key's alias, model allowlist and
budget, and the provider generates the value. The Terraform controller writes the consumer key
values into the `litellm-keys` Secret in `default`, which karakeep, sure and suggestarr read
directly. Keys exist in Postgres (authoritative), the Terraform state Secret and `litellm-keys`, so
recovering them needs no 1Password access.

The 1Password item `litellm` holds only what Terraform cannot generate: `master-key`, `salt-key`,
`openrouter-api-key`, and the Authentik OIDC client pair. `litellm-postgres` holds the database
password.

## Creating a key

Add an entry to `locals.keys` in `app/terraform/main.tf` (alias, models, budget). If an app needs
the value, add an output for it and name that output in `writeOutputsToSecret` in `app/terraform.yaml`.

## Rotating a key

Delete the resource (`tofu taint` from a workstation with the gateway reachable, or remove and
re-add it). The controller recreates it, rewrites `litellm-keys`, and the client picks up the new
value on its next restart.

## Revoking a key

Remove the entry from `locals.keys` and apply. Deleting the resource deletes the key; the client's
next request is rejected.

## Master key and salt

- The chart reads `LITELLM_MASTER_KEY` from `litellm-secret` and exposes it to the proxy as
  `PROXY_MASTER_KEY`, which is the name `config.yaml` references. Rotating it invalidates admin
  access, not the issued virtual keys.
- `LITELLM_SALT_KEY` encrypts stored provider credentials. Changing it makes every stored credential
  undecryptable, so it is fixed for the life of the database.
