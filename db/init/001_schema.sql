-- PostgreSQL schema for African Organizations DB
-- Schema: public

BEGIN;

-- Safety: drop existing tables in dependency order (idempotent dev runs)
DROP TABLE IF EXISTS claims CASCADE;
DROP TABLE IF EXISTS premiums CASCADE;
DROP TABLE IF EXISTS organization CASCADE;
DROP TABLE IF EXISTS country CASCADE;

-- COUNTRY
CREATE TABLE country (
  id SERIAL PRIMARY KEY,
  code CHAR(2) NOT NULL UNIQUE CHECK (code ~ '^[A-Z]{2}$'),
  name TEXT NOT NULL UNIQUE
);

-- ORGANIZATION
CREATE TABLE organization (
  org_id BIGSERIAL PRIMARY KEY,
  country_id INTEGER NOT NULL REFERENCES country(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  name TEXT NOT NULL,
  currency CHAR(3) NOT NULL CHECK (currency ~ '^[A-Z]{3}$')
);

-- PREMIUMS
CREATE TABLE premiums (
  id BIGSERIAL PRIMARY KEY,
  org_id BIGINT NOT NULL REFERENCES organization(org_id) ON UPDATE CASCADE ON DELETE CASCADE,
  amount NUMERIC(18,2) NOT NULL CHECK (amount >= 0),
  paid_at TIMESTAMPTZ DEFAULT NOW()
);

-- CLAIMS
CREATE TABLE claims (
  id BIGSERIAL PRIMARY KEY,
  org_id BIGINT NOT NULL REFERENCES organization(org_id) ON UPDATE CASCADE ON DELETE CASCADE,
  status TEXT NOT NULL CHECK (status IN ('PENDING','APPROVED','PAID','REJECTED')),
  amount NUMERIC(18,2) NOT NULL CHECK (amount >= 0),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_org_country ON organization(country_id);
CREATE INDEX idx_premiums_org ON premiums(org_id);
CREATE INDEX idx_claims_org ON claims(org_id);
CREATE INDEX idx_claims_status ON claims(status);

-- Useful unique constraint: prevent duplicate org names per country
ALTER TABLE organization
  ADD CONSTRAINT uq_org_country_name UNIQUE(country_id, name);

COMMIT;
