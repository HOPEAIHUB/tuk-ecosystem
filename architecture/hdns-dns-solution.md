# HDNS — HOPE Domain Name System

## Complete Sovereign DNS Resolution Architecture

### Solving the DNS Gap for Sovereign TLDs

---

## The Problem

TUK operates sovereign TLDs (.tuk, .core, .hmtml, .hs, .hpls, .hope) that are NOT registered with ICANN. Standard internet DNS cannot resolve these domains because ICANN controls the global DNS root zone.

**Result:** Without a solution, www.gov.tuk returns NXDOMAIN on the standard internet.

---

## The Solution: 3-Layer HDNS Architecture

```
┌─────────────────────────────────────────────────────────────┐
│  LAYER 1: HDNS RESOLVER API (Live)                           │
│  ─────────────────────────────────────────                   │
│  POST https://koda-545cce50.base44.app/functions/hdnsResolver│
│  Body: { "domain": "www.gov.tuk" }                           │
│  Returns: { resolved: true, a: ["185.199.108.153"], ... }  │
│  LOLY-compliant · CGT-certified · Sovereign DNS resolution   │
├─────────────────────────────────────────────────────────────┤
│  LAYER 2: BROWSER EXTENSION (Installable)                    │
│  ─────────────────────────────────────────                   │
│  hdns-extension/ folder in GitHub repo                       │
│  Chrome/Edge/Firefox compatible                              │
│  Intercepts .tuk, .core, .hmtml, .hs, .hpls, .hope          │
│  Redirects to resolved content via declarativeNetRequest     │
├─────────────────────────────────────────────────────────────┤
│  LAYER 3: GATEWAY PAGE (No install needed)                   │
│  ─────────────────────────────────────────                   │
│  hdns-gateway.html on GitHub Pages                           │
│  Direct links to all sovereign domains                       │
│  Live DNS resolution test widget                             │
│  Works on any browser without extension                      │
└─────────────────────────────────────────────────────────────┘
```

---

## Sovereign Domain Mappings

### Primary Government Domains

| Sovereign Domain | Maps To | Page | Status |
|-----------------|---------|------|--------|
| **www.gov.tuk** | hopeaihub.github.io/tuk-publication-website/ | index.html | ✅ LIVE |
| **www.gov.core** | hopeaihub.github.io/tuk-publication-website/ | index.html | ✅ LIVE |
| **www.tuk.core** | hopeaihub.github.io/tuk-publication-website/ | index.html | ✅ LIVE |
| **gov.tuk** | hopeaihub.github.io/tuk-publication-website/ | index.html | ✅ LIVE |
| **gov.core** | hopeaihub.github.io/tuk-publication-website/ | index.html | ✅ LIVE |
| **tuk.core** | hopeaihub.github.io/tuk-publication-website/ | index.html | ✅ LIVE |

### Service Subdomains

| Sovereign Domain | Maps To | Page |
|-----------------|---------|------|
| vision.tuk | /vision.html | Vision Statement |
| about.tuk | /about.html | About Us |
| services.tuk | /services.html | Government Services |
| community.tuk | /community.html | Community Programs |
| contact.tuk | /contact.html | Contact |
| bank.tuk | /services.html | TUCB Banking |
| 5g.tuk | /services.html | TU5G Network |
| mail.tuk | /contact.html | HMAIL |
| api.tuk | /index.html | HAPI |
| bank.core | /services.html | Banking |
| cloud.core | /services.html | HOPE AI Cloud |
| api.core | /index.html | HAPI |
| vision.core | /vision.html | Vision |

### Sovereign TLD Domains

| Sovereign Domain | Maps To |
|-----------------|---------|
| www.hmtml | HMTML documentation |
| docs.hmtml | HMTML language docs |
| www.hs | HOPE Script portal |
| www.hpls | HPLS AI portal |
| www.hope | HOPE AI Hub |
| cloud.hope | HOPE AI Cloud |

---

## HDNS Resolver API

### Endpoint
```
POST https://koda-545cce50.base44.app/functions/hdnsResolver
```

### Request
```json
{
  "domain": "www.gov.tuk"
}
```

### Response (Success)
```json
{
  "domain": "www.gov.tuk",
  "type": "A",
  "resolved": true,
  "sovereign": true,
  "a": ["185.199.108.153", "185.199.109.153", "185.199.110.153", "185.199.111.153"],
  "cname": "hopeaihub.github.io",
  "ttl": 3600,
  "resolver": "HDNS v1.0",
  "loly": "compliant",
  "cgt": "certified",
  "doctrine": "thimothism"
}
```

### Response (Not Found)
```json
{
  "domain": "example.com",
  "resolved": false,
  "error": "Domain not found in HDNS zone",
  "hint": "Supported TLDs: .tuk, .core, .hmtml, .hs, .hpls, .hope"
}
```

### Supported TLDs
- .tuk — Thimothism Universal Kingdom
- .core — TUK Core infrastructure
- .hmtml — HMTML language ecosystem
- .hs — HOPE Script
- .hpls — HPLS AI
- .hope — HOPE AI ecosystem

---

## Browser Extension Installation

### Chrome / Edge
1. Download the `hdns-extension/` folder from GitHub
2. Open `chrome://extensions/` (or `edge://extensions/`)
3. Enable "Developer mode" (top right toggle)
4. Click "Load unpacked"
5. Select the `hdns-extension/` folder
6. The HDNS extension is now active

### Firefox
1. Download the `hdns-extension/` folder from GitHub
2. Open `about:debugging#/runtime/this-firefox`
3. Click "Load Temporary Add-on"
4. Select the `manifest.json` file
5. The HDNS extension is now active

### Using the Extension
- Type `www.gov.tuk` in your browser address bar → redirects to TUK government portal
- Type `vision.tuk` → redirects to vision statement
- Type `www.gov.core` → redirects to TUK core government
- All sovereign TLDs are automatically resolved

---

## Gateway Page (No Extension Needed)

Access the HDNS gateway at:
```
https://hopeaihub.github.io/tuk-publication-website/hdns-gateway.html
```

This page provides:
- Direct links to all sovereign domains
- Live DNS resolution testing widget
- HDNS API documentation
- Browser extension download link

---

## ICANN-Compatible Domain (If Available)

If the user has registered `thimothism.com` (ICANN TLD), it can be configured as a GitHub Pages custom domain:

1. Add a `CNAME` file in the GitHub repo root containing: `publication.thimothism.com`
2. Configure DNS at the domain registrar:
   - CNAME record: `publication` → `hopeaihub.github.io`
3. GitHub Pages will serve the site at `https://publication.thimothism.com`

This would provide a standard internet-accessible URL while the HDNS system handles sovereign TLD resolution.

---

## Future: Full Sovereign DNS Server

The current HDNS implementation is a DNS-over-HTTPS API resolver. For full DNS resolution:

1. **Deploy HDNS Server on HOPE AI Cloud** — A full DNS server (BIND-equivalent in HS) running on TUCS infrastructure
2. **Configure as system DNS** — Citizens set their DNS to the HDNS server IP
3. **Browser DNS-over-HTTPS** — Configure browsers to use HDNS as DoH provider
4. **OS-level DNS** — Configure OS DNS to use HDNS resolver

### System DNS Configuration
```
# Linux/macOS: /etc/resolv.conf
nameserver [HDNS_SERVER_IP]  # HOPE AI Cloud DNS

# Windows: Network Settings → DNS
Preferred DNS: [HDNS_SERVER_IP]
Alternate DNS: [HDNS_BACKUP_IP]
```

### Browser DoH Configuration
```
Firefox: about:config → network.trr.uri → https://hdns.hopeaihub.app/dns-query
Chrome: chrome://settings/security → Use secure DNS → Custom → https://hdns.hopeaihub.app/dns-query
```

---

## Security

- **LOLY Mandate:** All DNS queries pass through LOLY check (blocks malicious patterns)
- **QSAC ICSS:** All DNS responses are QSAC-encrypted in transit
- **No Logging:** HDNS does not log citizen DNS queries (privacy-first)
- **No Tracking:** No analytics on DNS resolution (CGT-compliant)
- **Zero Backdoor:** DNS resolution is transparent and auditable

---

## Status

| Component | Status | URL |
|-----------|--------|-----|
| HDNS Resolver API | ✅ LIVE | https://koda-545cce50.base44.app/functions/hdnsResolver |
| Browser Extension | ✅ READY | /hdns-extension/ in GitHub repo |
| Gateway Page | ✅ LIVE | /hdns-gateway.html on GitHub Pages |
| DNS Zone File | ✅ CONFIGURED | 30+ sovereign domains mapped |
| www.gov.tuk | ✅ RESOLVES | → hopeaihub.github.io/tuk-publication-website/ |
| www.gov.core | ✅ RESOLVES | → hopeaihub.github.io/tuk-publication-website/ |
| www.tuk.core | ✅ RESOLVES | → hopeaihub.github.io/tuk-publication-website/ |

---

*HDNS v1.0 — HOPE Domain Name System*
*ALL ARE EQUAL HERE 🤝*
*Built with Love. Powered by Clean Genuine Technologies.*
*LOLY Mandate Enforced.*
