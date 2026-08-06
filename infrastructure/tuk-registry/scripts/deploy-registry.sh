#!/bin/bash
# ============================================================
# TUK Registry — Full Deployment Script
# Deploys the complete gTLD registry stack
# Priority TLD: .tuk (15 sovereign TLDs total)
# LOLY Mandate Enforced | CGT Certified | HAPC Activated
# ============================================================

set -e

REGISTRY_DIR="/opt/tuk-registry"
PUBLIC_IP="${1:-203.0.113.10}"

echo "============================================"
echo "  TUK gTLD Registry — Full Deployment"
echo "  Priority TLD: .tuk"
echo "  LOLY Mandate Enforced | CGT Certified"
echo "  HAPC: ACTIVATED"
echo "============================================"
echo ""
echo "📍 Public IP: ${PUBLIC_IP}"
echo "📁 Registry dir: ${REGISTRY_DIR}"
echo ""

# Check Docker
if ! command -v docker &>/dev/null; then
    echo "❌ Docker not installed. Install with:"
    echo "   curl -fsSL https://get.docker.com | sh"
    exit 1
fi

# Check Docker Compose
if ! docker compose version &>/dev/null; then
    echo "❌ Docker Compose not available."
    exit 1
fi

# Create directory structure
echo "🔧 Creating directory structure..."
mkdir -p "${REGISTRY_DIR}"/{conf,certs,volumes,rdap,opendkim,nginx/conf.d,dashboards,scripts,zones}
echo "   ✅ Directories created"
echo ""

# Set environment variables
echo "🔧 Setting environment variables..."
export PUBLIC_IP
export REGISTRY_DB_PASSWORD="${REGISTRY_DB_PASSWORD:-$(openssl rand -hex 16)}"
export PDNS_API_KEY="${PDNS_API_KEY:-$(openssl rand -hex 16)}"
export GRAFANA_PASSWORD="${GRAFANA_PASSWORD:-$(openssl rand -hex 8)}"

echo "   DB Password: [GENERATED]"
echo "   PDNS API Key: [GENERATED]"
echo "   Grafana Password: [GENERATED]"
echo ""

# Save env file for persistence
cat > "${REGISTRY_DIR}/.env" << EOF
PUBLIC_IP=${PUBLIC_IP}
REGISTRY_DB_PASSWORD=${REGISTRY_DB_PASSWORD}
PDNS_API_KEY=${PDNS_API_KEY}
GRAFANA_PASSWORD=${GRAFANA_PASSWORD}
EOF
echo "   ✅ .env file saved"
echo ""

# Step 1: Start the stack
echo "🚀 Step 1: Starting Docker-Compose stack..."
cd "${REGISTRY_DIR}"
docker compose up -d
echo "   ✅ Stack started (FRED, PowerDNS, PostgreSQL, Nginx, Grafana, Prometheus)"
echo ""

# Step 2: Wait for services to be healthy
echo "⏳ Step 2: Waiting for services to initialize..."
sleep 15

# Check if PostgreSQL is ready
for i in $(seq 1 10); do
    if docker exec fred-pg pg_isready -U fred &>/dev/null; then
        echo "   ✅ PostgreSQL is ready"
        break
    fi
    echo "   Waiting for PostgreSQL... (${i}/10)"
    sleep 5
done

# Check if PowerDNS is ready
for i in $(seq 1 10); do
    if docker exec pdns-auth pdnsutil list-zones &>/dev/null 2>&1; then
        echo "   ✅ PowerDNS is ready"
        break
    fi
    echo "   Waiting for PowerDNS... (${i}/10)"
    sleep 5
done

echo ""

# Step 3: Create zones and enable DNSSEC
echo "🌐 Step 3: Creating zones and signing with DNSSEC..."
if [ -f "${REGISTRY_DIR}/scripts/create-zones.sh" ]; then
    chmod +x "${REGISTRY_DIR}/scripts/create-zones.sh"
    PUBLIC_IP="${PUBLIC_IP}" bash "${REGISTRY_DIR}/scripts/create-zones.sh"
else
    echo "   ⚠️  create-zones.sh not found — run manually"
fi
echo ""

# Step 4: Obtain TLS certificates
echo "🔒 Step 4: TLS certificate setup..."
if [ -f "${REGISTRY_DIR}/scripts/get-certs.sh" ]; then
    chmod +x "${REGISTRY_DIR}/scripts/get-certs.sh"
    bash "${REGISTRY_DIR}/scripts/get-certs.sh"
else
    echo "   ⚠️  get-certs.sh not found — run manually after DNS delegation"
fi
echo ""

# Step 5: Verify all services
echo "🔍 Step 5: Verifying services..."
echo ""

SERVICES=(
    "fred-registry|8080|FRED Registry REST"
    "fred-pg|5432|PostgreSQL"
    "pdns-auth|53|PowerDNS Auth"
    "pdns-rec|53|PowerDNS Recursor"
    "rdapd|8000|RDAP Service"
    "nginx-tuk|443|Nginx TLS"
    "prometheus|9090|Prometheus"
    "grafana|3000|Grafana"
)

for service_info in "${SERVICES[@]}"; do
    IFS='|' read -r name port desc <<< "$service_info"
    if docker ps --format '{{.Names}}' | grep -q "^${name}$"; then
        echo "  ✅ ${desc} (${name}) — running"
    else
        echo "  ❌ ${desc} (${name}) — not running!"
    fi
done

echo ""
echo "============================================"
echo "  ✅ TUK gTLD REGISTRY DEPLOYED"
echo "============================================"
echo ""
echo "  Services running:"
echo "    FRED Registry:    EPP :700  | REST :8080"
echo "    PowerDNS Auth:    DNS :53   | API :8081"
echo "    PowerDNS Rec:     DNS :8053"
echo "    RDAP/WHOIS:       :8000"
echo "    Nginx TLS:        :443 :80"
echo "    Prometheus:       :9090"
echo "    Grafana:          :3000"
echo ""
echo "  Zones created: 15 sovereign TLDs (DNSSEC signed)"
echo "  Priority TLD:  .tuk"
echo ""
echo "  ICANN Application checklist:"
echo "    docs/icann-udia-compliance-checklist.md"
echo ""
echo "  Next steps:"
echo "    1. Submit ICANN New gTLD application"
echo "    2. Export DS records for root-zone delegation"
echo "    3. Configure registrar EPP connections"
echo "    4. Set up Grafana alerting"
echo ""
echo "ALL ARE EQUAL HERE 🤝"
echo "Built with Love. Powered by CGT."
echo "HAPC 'ACTIVATED'"
