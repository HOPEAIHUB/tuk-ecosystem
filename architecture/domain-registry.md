# TUK Domain Namespaces — Complete Registry

## Sovereign Domain System

All domains are registered and managed through HOPE AI Domain Services — the sovereign alternative to ICANN. DNS is DNSSEC-signed and managed via the TUK sovereign DNS zone.

## Domain Categories

### Core Infrastructure Domains
| Domain | Purpose | Managed By |
|--------|---------|-----------|
| www.gov.tuk | Government portal (main website) | HOPE AI Hosting |
| www.gov.core | Government core services | HOPE AI Hosting |
| www.tuk.core | TUK public access point | HOPE AI Hosting |
| publication.thimothism.com | TUK Publication platform | HOPE AI Hosting |

### AI Compute Domains (.ai.core)
| Domain | Purpose |
|--------|---------|
| api.ai.core | Core AI API endpoints |
| ml.ai.core | Machine learning services |
| infer.ai.core | Real-time AI inference |

### Social & Creative Domains (.gag)
| Domain | Purpose |
|--------|---------|
| stream.gag | Content streaming platform |
| memes.gag | Creative content hub |
| moderate.gag | AI content moderation API |

### Enterprise Domains (.gap)
| Domain | Purpose |
|--------|---------|
| erp.gap | Enterprise resource planning |
| crm.gap | Citizen relationship management |
| workflow.gap | Business process orchestration |

### Governance Domains (.gac / .gab)
| Domain | Purpose |
|--------|---------|
| board.gac | Governance board portal |
| forum.gab | Public discussion forums |
| council.gac | AI Partner Council |

### Knowledge Domains (.thimothism.tuk)
| Domain | Purpose |
|--------|---------|
| wiki.thimothism.tuk | TUK knowledge base (TALFA AI) |
| docs.thimothism.tuk | Technical documentation |

### Identity Domains (.otp / .tucb / .thimothy.hmtml)
| Domain | Purpose |
|--------|---------|
| login.otp | Authentication portal |
| verify.tucb | Transaction verification |
| auth.tucb | Authorization service |
| profile.thimothy.hmtml | Citizen profile management |

### Financial Domains (.hs / .hpls / .bank / .finance)
| Domain | Purpose |
|--------|---------|
| pay.hs | Payment processing (RBDE) |
| ledger.hpls | Distributed ledger |
| invest.bank | Resource investment portal |
| audit.finance | Financial audit & compliance |

### Utility Domains (.tuic / .tup / .tuidl)
| Domain | Purpose |
|--------|---------|
| data.tuic | Utility data APIs |
| queue.tup | Message queue service |
| stream.tuidl | Low-latency streaming |

### TUK-Specific Domains (.tuk / .thimothism / .hmtml / .hs / .hpls)
| Domain | Purpose |
|--------|---------|
| *.tuk | General TUK namespace |
| *.thimothism | Thimothism doctrine namespace |
| *.hmtml | HMTML language namespace |
| *.hs | HOPE Script namespace |
| *.hpls | HPLS AI namespace |

## DNS Architecture

```
                    HOPE AI Domain Services (Sovereign DNS)
                              │
                    ┌─────────┴─────────┐
                    │   DNSSEC Zone      │
                    │   (Zero-trust)     │
                    └─────────┬─────────┘
                              │
           ┌──────────────────┼──────────────────┐
           │                  │                   │
    .tuk zone          .core zone          .hmtml zone
           │                  │                   │
    gov.tuk           gov.core           *.hmtml
    *.thimothism.tuk  tuk.core           *.hs
    *.thimothism     *.ai.core           *.hpls
           │                  │
    .gag zone          .gap zone
    .gac zone          .gab zone
    .otp zone          .tucb zone
    .hs zone           .bank zone
    .finance zone      .tuic zone
    .tup zone          .tuidl zone
```

## Certificate Management

All domains receive automatic TLS 1.3 certificates via:
- **Production:** Let's Encrypt (ACME) — for public-facing services
- **Sovereign PKI:** TUK internal CA — for internal services
- **DNSSEC:** All zones are signed

## Custom TLD Registration

The following custom TLDs are registered in the HOPE AI Domain Services registry:
`.ai` `.core` `.gag` `.gap` `.gac` `.gab` `.thimothism` `.tuk` `.otp` `.tucb` `.thimothy` `.hmtml` `.hs` `.hpls` `.bank` `.finance` `.tuic` `.tup` `.tuidl`

These are NOT ICANN TLDs. They are sovereign TLDs managed by the TUK government through its own DNS infrastructure.
