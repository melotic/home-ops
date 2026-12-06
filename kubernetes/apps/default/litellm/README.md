# LiteLLM gateway keys

Client keys are created through the gateway's admin API with a chosen value and stored in the
1Password item `litellm` (vault Zion) as `<alias>-key`; in-cluster consumers read them with an
ExternalSecret like every other app. The Terraform provider is not used: it cannot return a
generated key value, so a Terraform-created key would exist only inside LiteLLM and could never
reach a client.

| alias | models | budget |
| --- | --- | --- |
| hermes | `openrouter/*`, `qwen3.8-27b` | $3 / day |
| sillytavern | `openrouter/*`, `qwen3.8-27b`, `gemma4*` | none |
| pi | `openrouter/*`, `qwen3.8-27b` | none |
| marinara | `openrouter/*`, `qwen3.8-27b`, `gemma4*` | none |
| karakeep | `qwen3.8-27b`, `bge-m3` | none |
| sure | `qwen3.8-27b` | none |
| suggestarr | `qwen3.8-27b` | none |

Only `openrouter/*` costs money, so a key without it can never spend.

## Creating a key

```sh
curl -sS -X POST "$GATEWAY/key/generate" -H "Authorization: Bearer $MASTER_KEY" \
  -H 'Content-Type: application/json' \
  -d '{"key":"sk-<chosen>","key_alias":"<alias>","models":["qwen3.8-27b"]}'
```

Then `op item edit litellm "<alias>-key[password]=sk-<chosen>"`.

## Rotating a key

Generate a new value, delete the old key (`/key/delete` with its value), re-run the create call with
the new value, update 1Password, and restart the consumer.

## Revoking a key

`/key/delete` with the key value. The client's next request is rejected.

## Master key and salt

- The chart reads `LITELLM_MASTER_KEY` from `litellm-secret` and exposes it to the proxy as
  `PROXY_MASTER_KEY`, which is what `config.yaml` references. Rotating it invalidates admin access,
  not the client keys.
- `LITELLM_SALT_KEY` encrypts stored provider credentials. Changing it makes every stored credential
  undecryptable, so it is fixed for the life of the database.
