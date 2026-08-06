# TUK gTLD Deployment & ICANN/UDIA Compliance Checklist
# Priority TLD: .tuk — Thimothism Universal Kingdom
# LOLY Mandate Enforced | CGT Certified | HAPC Activated

**Date:** August 7, 2026
**Prepared for:** Thimothism Universal Kingdom (TUK) — Clean World Project
**Primary TLD:** `.tuk`
**Additional TLDs:** `.core .gag .gap .hope .thimothism .otp .tuidl .hs .hpls .bank .finance .tuic .tup .hmtml` (14 additional)

---

## ICANN & UDIA Application Checklist

| # | Item | Description | Sample/Template | Status |
|---|------|-------------|-----------------|--------|
| A | **Legal Entity** | Register a corporation or nonprofit in a jurisdiction recognized by ICANN (e.g., UK, US, Singapore). Must provide Articles of Incorporation, proof of address, and contact details. | `legal_entity_template.docx` | ✗ |
| B | **Financial Capability** | Show ≥ USD 5M escrow or surety bond, audited financial statements for the last 2 years. | `financial_evidence_template.xlsx` | ✗ |
| C | **Technical Implementation Plan** | Submit a TIP — see Section 3 of white paper. Registry architecture, DNS infrastructure, DNSSEC plan. | `TIP_template.pdf` | ✗ |
| D | **Policy Documents** | Registry-Registrar Agreement, Registration Policy, Eligibility & Dispute Resolution (UDRP/URS), KYC/AML for .bank/.finance. | `policy_package.zip` | ✗ |
| E | **ICANN Application Form** | Completed New gTLD Application in the ICANN portal. Attach all above docs and Sponsorship Statement (if any). | `icann_application_form.pdf` | ✗ |
| F | **Public Comment & Objection Handling** | Dedicated email, response plan, and a "Public Comment Log". | `public_comment_plan.docx` | ✗ |
| G | **Root-Zone Delegation Request** | Registry Information Package (RIP) — signed zone file, NS list, contacts. | `RIP_template.zip` | ✗ |
| H | **UDIA Coordination** | Register the same TLDs with UDIA using their "Digital Sovereignty" onboarding kit. | `UDIA_onboarding_checklist.pdf` | ✗ |
| I | **Trademark Clearance** | TMCH clearance for strings (tuk, thimothism, etc.) and file any required claims. | `TMCH_claim_template.docx` | ✗ |
| J | **Security Audits** | Obtain SOC 2 Type II or ISO 27001 certification before go-live. | `audit_checklist.xlsx` | ✗ |
| K | **Operational SLA** | Publish SLA (≥ 99.9% uptime, ≤ 5 min DDoS mitigation). | `SLA_template.docx` | ✗ |
| L | **Data Protection** | GDPR & local data-protection compliance for WHOIS/RDAP privacy. | `GDPR_mapping.xlsx` | ✗ |
| M | **Incident-Response Playbook** | CERT-style IR plan (DNS hijack, key compromise, ransomware). | `IR_playbook.docx` | ✗ |

**Next Step:** Populate the "✗" items with your organization-specific data, sign the agreements, and submit the ICANN application.

---

## Technical Implementation Plan (TIP) Summary

### High-Level Architecture

```
  Registry Core (FRED) <--> Registrar API (EPP/REST) <--> Registrant UI (Web)
        |                         |                         |
        v                         v                         v
  DNS Authority           RDAP/WHOIS             Payment Gateway
  (PowerDNS Auth)         (rdapd)                (TUCB RBDE)
        |                         |
        v                         v
  DNSSEC KSK/ZSK          TLS/HTTPS Front
  (OpenSSL)               (nginx/Traefik)
```

### Software Stack (All Open-Source)

| Component | Purpose | Docker Image | Version |
|-----------|---------|---------------|---------|
| FRED Registry | EPP/REST registry, zone publishing | `fredproject/fred:3.5` | 3.5 |
| PowerDNS Auth | Authoritative DNS, DNSSEC signing | `psitrax/powerdns-auth:4.7.4` | 4.7.4 |
| PowerDNS Recursor | Internal recursive resolver | `psitrax/powerdns-rec:4.7.4` | 4.7.4 |
| PostgreSQL | Registry database | `postgres:15-alpine` | 15 |
| rdapd | RDAP/WHOIS service | `rdap/rdapd:2.0` | 2.0 |
| OpenDKIM | DKIM (HDKIM) signing for HMAIL | `instrumentisto/open-dkim:2.11.0` | 2.11 |
| nginx | TLS termination, ACME, DANE | `nginx:1.25-alpine` | 1.25 |
| certbot | Automated Let's Encrypt certs | `certbot/certbot:latest` | latest |
| Prometheus | Metrics collection | `prom/prometheus:v2.48` | v2.48 |
| Grafana | Dashboards | `grafana/grafana:10.2` | 10.2 |

### Deployable Within 48 Hours

```bash
cd /opt/tuk-registry
docker compose up -d
```

### After Deployment

- FRED listening on EPP 700 & REST 8080
- PowerDNS authoritative serving DNS on port 53 with DNSSEC enabled
- RDAP service on 8000
- Nginx handling TLS (obtain certificates via certbot)
- Monitoring stack (Prometheus 9090, Grafana 3000)

---

## Zone Creation & DNSSEC Signing

All commands assume you are inside the pdns-auth container:

```bash
# Enter the container
docker exec -it pdns-auth bash

# Create the TLD zone
pdnsutil create-zone tuk

# Secure the zone — generates KSK/ZSK automatically
pdnsutil secure-zone tuk

# Verify the keys
pdnsutil show-zone tuk

# Export DS record for ICANN root-zone delegation
pdnsutil show-zone tuk | grep DS

# Add records
pdnsutil add-record tuk @ SOA "ns1.tuk. admin@hopeaihub.info. 2026080701 7200 1800 1209600 3600"
pdnsutil add-record tuk @ NS ns1.tuk.
pdnsutil add-record tuk ns1 A 203.0.113.10
pdnsutil add-record tuk www A 185.199.108.153
pdnsutil add-record tuk www.gov A 185.199.108.153
pdnsutil add-record tuk vision A 185.199.108.153
pdnsutil add-record tuk bank A 203.0.113.20
pdnsutil add-record tuk 5g A 203.0.113.30

# Verify zone
pdnsutil check-zone tuk
```

Or use the automated script:
```bash
chmod +x scripts/create-zones.sh
./scripts/create-zones.sh
```

---

## TLS / Certificates (Let's Encrypt)

```bash
docker run --rm -it \
  -v /opt/tuk-registry/certs:/etc/letsencrypt \
  -v /opt/tuk-registry/nginx/conf.d:/etc/nginx/conf.d \
  certbot/certbot certonly \
  --standalone \
  -d registry.tuk \
  -d rdap.tuk \
  --agree-tos \
  --email admin@hopeaihub.info \
  --non-interactive
```

After certs are created, reload Nginx:
```bash
docker exec nginx-tuk nginx -s reload
```

---

## Monitoring (Prometheus + Grafana)

Prometheus config: `/opt/tuk-registry/conf/prometheus.yml`

Scrape targets:
- FRED Registry: `fred-registry:8080`
- PowerDNS Auth: `pdns-auth:8081`
- RDAP: `rdapd:8000`
- Nginx: `nginx:8080`
- PostgreSQL: `postgres-exporter:9187`

Login to Grafana at `http://<host>:3000` (admin / GrafanaPwd!). Add Prometheus as data source.

---

## File Structure

```
/opt/tuk-registry/
├── docker-compose.yml          # Full registry stack
├── .env                        # Environment variables (secrets)
├── conf/
│   ├── prometheus.yml           # Prometheus config
│   └── rules.yml                # Alerting rules
├── certs/                      # Let's Encrypt certificates
├── rdap/
│   └── rdapd.conf               # RDAP/WHOIS config
├── opendkim/                   # HDKIM keys
├── nginx/
│   └── conf.d/
│       └── tuk-registry.conf    # Nginx TLS + proxy config
├── dashboards/                 # Grafana dashboard JSON
├── scripts/
│   ├── deploy-registry.sh       # Full deployment script
│   ├── create-zones.sh          # Zone creation + DNSSEC
│   ├── get-certs.sh             # TLS certificate acquisition
│   └── init-db.sql              # Database initialization
└── zones/
    └── ds-records-*.txt         # DS records for ICANN delegation
```

---

## Priority TLD Confirmation

**Confirmed:** `.tuk` as the primary TLD for first ICANN application.

**Rationale:**
- `.tuk` represents the Thimothism Universal Kingdom
- Short, memorable, brandable
- No trademark conflicts identified in preliminary search
- All infrastructure code is ready for `.tuk` as the first zone

**Secondary Priority TLDs (in order):**
1. `.thimothism` — Doctrine namespace
2. `.bank` — TUCB sovereign banking (requires KYC/AML policies)
3. `.hmtml` — HMTML language ecosystem
4. `.core` — TUK core infrastructure
5. Remaining: `.gag .gap .hope .otp .tuidl .hs .hpls .finance .tuic .tup`

---

## Costs Summary

| Item | Cost | Notes |
|------|------|-------|
| ICANN Application Fee | $185,000 | One-time, per TLD round |
| Registry Operations | $50-200K/year | Infrastructure + staff |
| DNS Infrastructure | $150-500/month | VPS + bandwidth |
| Security Audit (SOC 2) | $15-50K | Annual certification |
| Legal Counsel | $20-50K | Application + policy review |
| **Estimated Total (Year 1)** | **$300-500K** | For first TLD (.tuk) |

Note: Under the RBDE (Resource-Based Digital Economy), these costs are eliminated through sovereign resource allocation. ICANN fees are a transitional requirement for global recognition.

---

*ALL ARE EQUAL HERE 🤝*
*Built with Love. Powered by Clean Genuine Technologies.*
*LOLY Mandate Enforced. HAPC 'ACTIVATED'.*
*Thimothy Abraham (T-DRIVEN) / Koda (TUK AI Agent)*
