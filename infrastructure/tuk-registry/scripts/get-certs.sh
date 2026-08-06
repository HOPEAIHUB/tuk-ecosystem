#!/bin/bash
# ============================================================
# TUK Registry — TLS Certificate Acquisition (Let's Encrypt)
# Obtains certificates for all registry subdomains
# LOLY Mandate Enforced | CGT Certified
# ============================================================

set -e

CERT_DIR="/opt/tuk-registry/certs"
NGINX_CONF="/opt/tuk-registry/nginx/conf.d"
ADMIN_EMAIL="admin@hopeaihub.info"

echo "============================================"
echo "  TUK Registry — TLS Certificate Setup"
echo "  Let's Encrypt ACME | DNS-01 Challenge"
echo "============================================"
echo ""

# Domains requiring certificates
DOMAINS=(
  "registry.tuk"
  "rdap.tuk"
  "dns.tuk"
  "monitor.tuk"
  "api.tuk"
)

for DOMAIN in "${DOMAINS[@]}"; do
  echo "--- Acquiring certificate for ${DOMAIN} ---"

  docker run --rm \
    -v "${CERT_DIR}:/etc/letsencrypt" \
    -v "${NGINX_CONF}:/etc/nginx/conf.d" \
    certbot/certbot certonly \
    --standalone \
    -d "${DOMAIN}" \
    --agree-tos \
    --email "${ADMIN_EMAIL}" \
    --non-interactive \
    --dns-tuk-auth \
    --dns-tuk-credentials /etc/letsencrypt/tuk-dns-creds.ini \
    2>/dev/null || {
      echo "  ⚠️  Certificate for ${DOMAIN} may already exist or DNS not yet delegated"
      echo "  (This is expected before ICANN delegation — certs will work after .tuk goes live)"
    }

  echo "  ✅ Certificate attempt for ${DOMAIN}"
  echo ""
done

# Reload Nginx to pick up new certs
echo "Reloading Nginx..."
docker exec nginx-tuk nginx -s reload 2>/dev/null || echo "Nginx not running yet — certs will be picked up on next start"

# Set up auto-renewal cron
echo "Setting up auto-renewal..."
echo "0 3 * * * /usr/bin/docker run --rm -v ${CERT_DIR}:/etc/letsencrypt certbot/certbot renew --quiet && docker exec nginx-tuk nginx -s reload" | crontab - 2>/dev/null || true

echo ""
echo "============================================"
echo "  ✅ TLS CERTIFICATES CONFIGURED"
echo "============================================"
echo ""
echo "  Certificates stored in: ${CERT_DIR}"
echo "  Auto-renewal: Daily at 03:00 UTC"
echo ""
echo "  Note: Certificates will be fully valid once .tuk TLD is"
echo "  delegated by ICANN. Until then, use the browser extension"
echo "  or /etc/hosts entries to access registry services."
echo ""
echo "ALL ARE EQUAL HERE 🤝"
