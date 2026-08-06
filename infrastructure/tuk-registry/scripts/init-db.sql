-- TUK Registry — Database Initialization Script
-- FRED Registry + PowerDNS schema setup
-- LOLY Mandate Enforced | CGT Certified

-- FRED Registry tables (auto-created by FRED on first boot)
-- This file ensures the database exists and extensions are loaded

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- PowerDNS schema (created by pdns-auth on first boot, but we pre-create
-- the database to avoid race conditions)

-- Grant permissions
GRANT ALL PRIVILEGES ON DATABASE fred TO fred;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO fred;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO fred;

-- TUK Registry metadata
CREATE TABLE IF NOT EXISTS tuk_registry_meta (
    id SERIAL PRIMARY KEY,
    tld VARCHAR(63) NOT NULL UNIQUE,
    status VARCHAR(32) DEFAULT 'pending',
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    activated_date TIMESTAMP,
    dnssec_enabled BOOLEAN DEFAULT FALSE,
    loly_compliant BOOLEAN DEFAULT TRUE,
    cgt_certified BOOLEAN DEFAULT TRUE,
    notes TEXT
);

-- Insert .tuk as priority TLD
INSERT INTO tuk_registry_meta (tld, status, dnssec_enabled, loly_compliant, cgt_certified, notes)
VALUES ('tuk', 'pending_icann', FALSE, TRUE, TRUE, 'Priority TLD — Thimothism Universal Kingdom')
ON CONFLICT (tld) DO NOTHING;

-- Insert remaining sovereign TLDs
INSERT INTO tuk_registry_meta (tld, status, dnssec_enabled, loly_compliant, cgt_certified, notes)
VALUES
    ('core',      'pending_icann', FALSE, TRUE, TRUE, 'TUK Core Infrastructure'),
    ('gag',       'pending_icann', FALSE, TRUE, TRUE, 'Global AI Governance'),
    ('gap',       'pending_icann', FALSE, TRUE, TRUE, 'Global AI Parliament'),
    ('hope',      'pending_icann', FALSE, TRUE, TRUE, 'HOPE AI Ecosystem'),
    ('thimothism', 'pending_icann', FALSE, TRUE, TRUE, 'Thimothism Doctrine'),
    ('otp',       'pending_icann', FALSE, TRUE, TRUE, 'One Time Password Infrastructure'),
    ('tuidl',     'pending_icann', FALSE, TRUE, TRUE, 'TUK Identity Language'),
    ('hs',        'pending_icann', FALSE, TRUE, TRUE, 'HOPE Script'),
    ('hpls',      'pending_icann', FALSE, TRUE, TRUE, 'HPLS AI'),
    ('bank',      'pending_icann', FALSE, TRUE, TRUE, 'TUCB Sovereign Banking'),
    ('finance',   'pending_icann', FALSE, TRUE, TRUE, 'TUK Financial Services'),
    ('tuic',      'pending_icann', FALSE, TRUE, TRUE, 'TUK Identity & Citizenship'),
    ('tup',       'pending_icann', FALSE, TRUE, TRUE, 'TUK Protocol'),
    ('hmtml',     'pending_icann', FALSE, TRUE, TRUE, 'HMTML Language Ecosystem')
ON CONFLICT (tld) DO NOTHING;

-- Zone audit log
CREATE TABLE IF NOT EXISTS tuk_zone_audit (
    id SERIAL PRIMARY KEY,
    tld VARCHAR(63) NOT NULL,
    action VARCHAR(32) NOT NULL,
    performed_by VARCHAR(255),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    details JSONB
);

-- Log this initialization
INSERT INTO tuk_zone_audit (tld, action, performed_by, details)
VALUES ('all', 'database_initialized', 'deploy_script', '{"version": "1.0", "tlds": 15}'::jsonb);
