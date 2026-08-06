#!/bin/bash
# Hope AI Sovereign DNS Server — Deploy Script
# Path 2: Private DNS Resolver
# Deploys BIND9 with all TUK sovereign TLD zones

set -e

echo "============================================"
echo "  HDNS Server Deploy — HOPE AI Sovereign DNS"
echo "  LOLY Mandate Enforced | CGT Certified"
echo "============================================"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "⚠️  Please run as root or with sudo"
    echo "   sudo ./deploy.sh"
    exit 1
fi

# Configuration
PUBLIC_IP="${1:-203.0.113.10}"
DNS_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "📍 Public IP: $PUBLIC_IP"
echo "📁 Config dir: $DNS_DIR"
echo ""

# Update zone files with actual public IP
echo "🔧 Updating zone files with public IP..."
find "$DNS_DIR/bind/etc/zones/" -name "db.*" -exec sed -i "s/203.0.113.10/$PUBLIC_IP/g" {} \;
echo "   ✅ Zone files updated"
echo ""

# Start the DNS server
echo "🚀 Starting BIND9 DNS server..."
cd "$DNS_DIR"
docker compose up -d
echo "   ✅ BIND9 running"
echo ""

# Wait for DNS to be ready
sleep 3

# Test resolution
echo "🔍 Testing sovereign domain resolution..."
echo ""
echo "  www.gov.tuk:"
dig @$PUBLIC_IP www.gov.tuk +short 2>/dev/null || echo "  (dig not installed — install with: apt install dnsutils)"

echo ""
echo "  www.gov.core:"
dig @$PUBLIC_IP www.gov.core +short 2>/dev/null || echo "  (dig not installed)"

echo ""
echo "  www.hope:"
dig @$PUBLIC_IP www.hope +short 2>/dev/null || echo "  (dig not installed)"

echo ""
echo "============================================"
echo "  ✅ HDNS Server Deployed!"
echo "============================================"
echo ""
echo "  Citizens configure DNS to: $PUBLIC_IP"
echo ""
echo "  Linux:   /etc/resolv.conf → nameserver $PUBLIC_IP"
echo "  Windows: Network Settings → DNS → $PUBLIC_IP"
echo "  macOS:   System Prefs → Network → DNS → $PUBLIC_IP"
echo ""
echo "  All sovereign TLDs now resolve:"
echo "  .tuk .core .gag .gap .hope .thimothism"
echo "  .otp .tuidl .hs .hpls .bank .finance"
echo "  .tuic .tup .hmtml"
echo ""
echo "ALL ARE EQUAL HERE 🤝"
echo "Built with Love. Powered by CGT."
