#!/bin/sh
set -eu

SRC="${RENEWED_LINEAGE:-/etc/letsencrypt/live/${CERT_DOMAIN:?CERT_DOMAIN not set}}"
DEST="${CERT_DEST:-/certs}"
PDNS_GID="${PDNS_GID:-953}"

# install sets mode/owner at creation (no window where privkey is world-readable),
# then mv swaps atomically so dnsdist never reads a half-written file
install -m 644 -o 0 -g 0           "$SRC/fullchain.pem" "$DEST/fullchain.pem.tmp"
install -m 640 -o 0 -g "$PDNS_GID" "$SRC/privkey.pem"   "$DEST/privkey.pem.tmp"
mv -f "$DEST/fullchain.pem.tmp" "$DEST/fullchain.pem"
mv -f "$DEST/privkey.pem.tmp"   "$DEST/privkey.pem"

# Signal dnsdist to reload
date +%s > "$DEST/.renewed"
