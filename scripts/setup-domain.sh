#!/usr/bin/env bash
# One-time domain wiring for kelam.sh: Porkbun (registrar) -> Cloudflare (DNS + Pages).
#
# Prereqs (all yours — this script never creates accounts or buys anything):
#   1. The domain is already REGISTERED at Porkbun.
#   2. API access is enabled for the domain in the Porkbun control panel.
#   3. A Cloudflare account exists and you have an API token with Zone + Pages edit rights.
#   4. The Cloudflare Pages project exists (see LAUNCH.md: `wrangler pages project create`).
#
# It will: create the Cloudflare zone, read the nameservers Cloudflare assigns, point the
# domain's nameservers at them via the Porkbun API, and attach the domain to the Pages project.
#
# Required environment variables:
#   CLOUDFLARE_API_TOKEN   CLOUDFLARE_ACCOUNT_ID
#   PORKBUN_API_KEY        PORKBUN_SECRET_KEY
# Optional:
#   DOMAIN        (default: kelam.sh)
#   PAGES_PROJECT (default: kelam-site)
set -euo pipefail

DOMAIN="${DOMAIN:-kelam.sh}"
PAGES_PROJECT="${PAGES_PROJECT:-kelam-site}"
CF_API="https://api.cloudflare.com/client/v4"
PB_API="https://api.porkbun.com/api/json/v3"

for v in CLOUDFLARE_API_TOKEN CLOUDFLARE_ACCOUNT_ID PORKBUN_API_KEY PORKBUN_SECRET_KEY; do
  [ -n "${!v:-}" ] || { echo "error: \$$v is not set" >&2; exit 1; }
done
command -v jq >/dev/null || { echo "error: jq is required" >&2; exit 1; }

cf() { curl -fsS -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" -H "Content-Type: application/json" "$@"; }

echo "==> Cloudflare: ensure zone for $DOMAIN"
zone=$(cf "$CF_API/zones?name=$DOMAIN" | jq -r '.result[0].id // empty')
if [ -z "$zone" ]; then
  resp=$(cf -X POST "$CF_API/zones" \
    --data "$(jq -n --arg n "$DOMAIN" --arg a "$CLOUDFLARE_ACCOUNT_ID" \
      '{name:$n, account:{id:$a}, type:"full"}')")
  zone=$(echo "$resp" | jq -r '.result.id')
  echo "    created zone $zone"
else
  echo "    zone already exists: $zone"
fi

mapfile -t NS < <(cf "$CF_API/zones/$zone" | jq -r '.result.name_servers[]')
[ "${#NS[@]}" -ge 2 ] || { echo "error: could not read Cloudflare nameservers" >&2; exit 1; }
echo "    Cloudflare nameservers: ${NS[*]}"

echo "==> Porkbun: point $DOMAIN nameservers at Cloudflare"
ns_json=$(printf '%s\n' "${NS[@]}" | jq -R . | jq -s .)
pb_resp=$(curl -fsS -X POST "$PB_API/domain/updateNs/$DOMAIN" \
  -H "Content-Type: application/json" \
  --data "$(jq -n --arg k "$PORKBUN_API_KEY" --arg s "$PORKBUN_SECRET_KEY" --argjson ns "$ns_json" \
    '{apikey:$k, secretapikey:$s, ns:$ns}')")
[ "$(echo "$pb_resp" | jq -r '.status')" = "SUCCESS" ] \
  && echo "    nameservers updated at Porkbun" \
  || { echo "error: Porkbun updateNs failed: $pb_resp" >&2; exit 1; }

echo "==> Cloudflare Pages: attach $DOMAIN to project $PAGES_PROJECT"
dom_resp=$(cf -X POST "$CF_API/accounts/$CLOUDFLARE_ACCOUNT_ID/pages/projects/$PAGES_PROJECT/domains" \
  --data "$(jq -n --arg n "$DOMAIN" '{name:$n}')" || true)
if echo "$dom_resp" | jq -e '.success == true' >/dev/null 2>&1; then
  echo "    attached $DOMAIN to $PAGES_PROJECT"
else
  echo "    note: attach response: $(echo "$dom_resp" | jq -c '.errors // .messages // .' 2>/dev/null || echo "$dom_resp")"
  echo "    (this is fine if the domain is already attached)"
fi

echo
echo "Done. Nameserver propagation can take up to a few hours."
echo "Cloudflare will activate the zone and issue a cert for $DOMAIN automatically once NS resolve."
