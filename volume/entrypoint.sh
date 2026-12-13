#!/bin/sh
set -u

DOMAIN="${CERT_DOMAIN:?CERT_DOMAIN not set}"
EMAIL="${CERT_EMAIL:?CERT_EMAIL not set}"
CF_ARGS="--dns-cloudflare --dns-cloudflare-credentials /cloudflare.ini --dns-cloudflare-propagation-seconds 30"
STAGING=""
[ "${CERT_STAGING:-0}" = "1" ] && STAGING="--staging"

if [ ! -f "/etc/letsencrypt/live/${DOMAIN}/fullchain.pem" ]; then
  echo "No certificate for ${DOMAIN} yet, requesting one..."
  if ! certbot certonly --non-interactive --agree-tos --email "$EMAIL" \
       $STAGING $CF_ARGS -d "$DOMAIN" --deploy-hook /deploy-hook.sh; then
    echo "Initial issuance failed; backing off 1h to avoid LE rate limits"
    sleep 1h
    exit 1
  fi
elif [ ! -s /certs/privkey.pem ]; then
  # Cert exists but the shared copy is missing (e.g. ./volume/certs was wiped)
  RENEWED_LINEAGE="/etc/letsencrypt/live/${DOMAIN}" /deploy-hook.sh
fi

trap 'exit 0' TERM
while :; do
  certbot renew $CF_ARGS --deploy-hook /deploy-hook.sh || echo "renew failed, will retry"
  sleep 12h & wait $!
done
