#!/usr/bin/env bash
# Gateway acceptance checks. Run from a workstation with a client's key:
#   LITELLM_URL=https://litellm.melotic.dev LITELLM_KEY=sk-... ./litellm-check.sh
# Exits non-zero on the first failed check.
set -euo pipefail

: "${LITELLM_URL:?set LITELLM_URL}"
: "${LITELLM_KEY:?set LITELLM_KEY}"
MODEL="${LITELLM_MODEL:-qwen3.8-27b}"
OPENROUTER_MODEL="${LITELLM_OPENROUTER_MODEL:-openrouter/deepseek/deepseek-v4.1-flash-1017}"

fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { echo "ok: $*"; }

post() {
  curl -sS -o /tmp/litellm-check.$$ -w '%{http_code}' \
    -H "Authorization: Bearer ${LITELLM_KEY}" -H 'Content-Type: application/json' "$@"
}

models=$(curl -sS -H "Authorization: Bearer ${LITELLM_KEY}" "${LITELLM_URL}/v1/models")
echo "$models" | grep -q "\"${MODEL}\"" || fail "/v1/models does not list ${MODEL}"
pass "/v1/models lists local models"

code=$(post "${LITELLM_URL}/v1/chat/completions" -d "{\"model\":\"${MODEL}\",\"messages\":[{\"role\":\"user\",\"content\":\"reply with the single word ok\"}],\"max_tokens\":8}")
[ "$code" = 200 ] || fail "local completion returned ${code}: $(head -c 300 /tmp/litellm-check.$$)"
pass "local completion"

code=$(post "${LITELLM_URL}/v1/chat/completions" -d "{\"model\":\"${MODEL}\",\"messages\":[{\"role\":\"user\",\"content\":\"count to three\"}],\"max_tokens\":16,\"stream\":true}")
[ "$code" = 200 ] || fail "streaming completion returned ${code}"
pass "streaming completion"

code=$(post "${LITELLM_URL}/v1/chat/completions" -d "{\"model\":\"${OPENROUTER_MODEL}\",\"messages\":[{\"role\":\"user\",\"content\":\"reply with the single word ok\"}],\"max_tokens\":8}")
case "$code" in
  200) pass "openrouter passthrough" ;;
  400|403) echo "skip: openrouter passthrough refused (key does not allow it)" >&2 ;;
  *) fail "openrouter passthrough returned ${code}: $(head -c 300 /tmp/litellm-check.$$)" ;;
esac

code=$(curl -sS -o /dev/null -w '%{http_code}' -H 'Content-Type: application/json' \
  -d "{\"model\":\"${MODEL}\",\"messages\":[{\"role\":\"user\",\"content\":\"hi\"}]}" \
  "${LITELLM_URL}/v1/chat/completions")
[ "$code" = 401 ] || [ "$code" = 403 ] || fail "unauthenticated request returned ${code}, expected 401/403"
pass "unauthenticated request rejected"

code=$(curl -sS -o /dev/null -w '%{http_code}' "${LITELLM_URL}/health/liveliness")
[ "$code" = 200 ] || fail "liveness returned ${code}"
pass "liveness"

rm -f /tmp/litellm-check.$$
echo "all checks passed against ${LITELLM_URL}"
