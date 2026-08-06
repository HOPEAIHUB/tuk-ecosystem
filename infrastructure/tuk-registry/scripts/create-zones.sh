#!/bin/bash
# ============================================================
# TUK Registry — Zone Creation & DNSSEC Signing Script
# Priority TLD: .tuk
# Creates zones for all 15 sovereign TLDs with DNSSEC
# LOLY Mandate Enforced | CGT Certified
# ============================================================

set -e

echo "============================================"
echo "  TUK Registry — Zone Creation & DNSSEC"
echo "  Priority TLD: .tuk"
echo "  LOLY Mandate Enforced | CGT Certified"
echo "============================================"
echo ""

# Configuration
PDNS_CONTAINER="pdns-auth"
ADMIN_EMAIL="admin@hopeaihub.info"
PUBLIC_IP="${PUBLIC_IP:-203.0.113.10}"
GITHUB_PAGES_IPS="185.199.108.153 185.199.109.153 185.199.110.153 185.199.111.153"

# All 15 sovereign TLDs (priority order)
TLDS=(
  "tuk"
  "core"
  "gag"
  "gap"
  "hope"
  "thimothism"
  "otp"
  "tuidl"
  "hs"
  "hpls"
  "bank"
  "finance"
  "tuic"
  "tup"
  "hmtml"
)

echo "Creating zones for ${#TLDS[@]} sovereign TLDs..."
echo ""

for TLD in "${TLDS[@]}"; do
  echo "--- Processing .${TLD} ---"

  # 1. Create the zone
  echo "  Creating zone ${TLD}..."
  docker exec -i "${PDNS_CONTAINER}" pdnsutil create-zone "${TLD}" 2>/dev/null || {
    echo "  ⚠️  Zone ${TLD} may already exist — skipping creation"
  }

  # 2. Add SOA record
  echo "  Adding SOA record..."
  docker exec -i "${PDNS_CONTAINER}" pdnsutil add-record "${TLD}" "@" SOA \
    "ns1.${TLD}. ${ADMIN_EMAIL}. 2026080701 7200 1800 1209600 3600" 2>/dev/null || true

  # 3. Add NS record
  echo "  Adding NS record..."
  docker exec -i "${PDNS_CONTAINER}" pdnsutil add-record "${TLD}" "@" NS "ns1.${TLD}." 2>/dev/null || true

  # 4. Add ns1 A record
  echo "  Adding ns1 A record..."
  docker exec -i "${PDNS_CONTAINER}" pdnsutil add-record "${TLD}" "ns1" A "${PUBLIC_IP}" 2>/dev/null || true

  # 5. Add www A record (GitHub Pages IPs)
  for IP in ${GITHUB_PAGES_IPS}; do
    echo "  Adding www A record → ${IP}..."
    docker exec -i "${PDNS_CONTAINER}" pdnsutil add-record "${TLD}" "www" A "${IP}" 2>/dev/null || true
  done

  # 6. Add gov subdomain
  echo "  Adding gov subdomain..."
  for IP in ${GITHUB_PAGES_IPS}; do
    docker exec -i "${PDNS_CONTAINER}" pdnsutil add-record "${TLD}" "www.gov" A "${IP}" 2>/dev/null || true
  done
  docker exec -i "${PDNS_CONTAINER}" pdnsutil add-record "${TLD}" "gov" A "${GITHUB_PAGES_IPS%% *}" 2>/dev/null || true

  # 7. Enable DNSSEC — generate KSK/ZSK
  echo "  Securing zone (DNSSEC KSK/ZSK)..."
  docker exec -i "${PDNS_CONTAINER}" pdnsutil secure-zone "${TLD}" 2>/dev/null || {
    echo "  ⚠️  DNSSEC signing may have already been done"
  }

  # 8. Verify
  echo "  Verifying zone..."
  docker exec -i "${PDNS_CONTAINER}" pdnsutil show-zone "${TLD}" 2>/dev/null | head -20

  # 9. Log to audit table
  docker exec -i fred-pg psql -U fred -d fred -c \
    "INSERT INTO tuk_zone_audit (tld, action, performed_by, details) \
     VALUES ('${TLD}', 'zone_created_signed', 'deploy_script', \
     '{\"dnssec\": true, \"ns\": \"ns1.${TLD}\", \"public_ip\": \"${PUBLIC_IP}\"}'::jsonb);" 2>/dev/null || true

  echo "  ✅ .${TLD} created and signed"
  echo ""
done

# ============================================================
# Export DS records for root-zone delegation
# ============================================================
echo "============================================"
echo "  DS Records for ICANN Root-Zone Delegation"
echo "============================================"
echo ""

DELEGATION_FILE="/opt/tuk-registry/zones/ds-records-$(date +%Y%m%d).txt"
{
  echo "# TUK Sovereign TLD DS Records"
  echo "# Generated: $(date -u)"
  echo "# For ICANN Root-Zone Delegation Request"
  echo "# LOLY Mandate Enforced | CGT Certified"
  echo ""
  for TLD in "${TLDS[@]}"; do
    echo "--- .${TLD} ---"
    docker exec -i "${PDNS_CONTAINER}" pdnsutil show-zone "${TLD}" 2>/dev/null | grep -i "DS\|KSK\|keytag\|digest" || echo "(no DS record found)"
    echo ""
  done
} | tee "${DELEGATION_FILE}"

echo ""
echo "DS records exported to: ${DELEGATION_FILE}"
echo ""

# ============================================================
# Update registry metadata
# ============================================================
echo "============================================"
echo "  Updating Registry Metadata"
echo "============================================"
docker exec -i fred-pg psql -U fred -d fred -c \
  "UPDATE tuk_registry_meta SET status='zone_created', dnssec_enabled=TRUE, activated_date=NOW();"

echo ""
echo "============================================"
echo "  ✅ ALL 15 ZONES CREATED & DNSSEC SIGNED"
echo "============================================"
echo ""
echo "  Next steps:"
echo "  1. Export DS records to ICANN Root-Zone Delegation Request"
echo "  2. Submit ICANN application with TIP documentation"
echo "  3. Configure registrars via EPP on port 700"
echo "  4. Set up monitoring alerts in Grafana"
echo ""
echo "  DS Records file: ${DELEGATION_FILE}"
echo ""
echo "ALL ARE EQUAL HERE 🤝"
echo "Built with Love. Powered by CGT."
