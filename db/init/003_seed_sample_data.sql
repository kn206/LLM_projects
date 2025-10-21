-- Sample organizations, premiums, and claims
BEGIN;

-- Example organizations in Uganda (UG) and Zambia (ZM)
WITH ug AS (
  SELECT id AS country_id FROM country WHERE code = 'UG'
), zm AS (
  SELECT id AS country_id FROM country WHERE code = 'ZM'
)
INSERT INTO organization (country_id, name, currency)
SELECT country_id, name, currency FROM (
  SELECT (SELECT country_id FROM ug) AS country_id, 'AAR UGANDA' AS name, 'UGX' AS currency
  UNION ALL
  SELECT (SELECT country_id FROM ug), 'OLD MUTUAL UG', 'USD'
  UNION ALL
  SELECT (SELECT country_id FROM ug), 'SOME COMPANY UG', 'UGX'
  UNION ALL
  SELECT (SELECT country_id FROM zm), 'ZAM INSURE', 'ZMW'
) s
ON CONFLICT DO NOTHING;

-- Map names to org_ids
WITH orgs AS (
  SELECT org_id, name FROM organization WHERE name IN ('AAR UGANDA','OLD MUTUAL UG','SOME COMPANY UG','ZAM INSURE')
)
INSERT INTO premiums (org_id, amount, paid_at)
SELECT org_id, amount, NOW() FROM (
  SELECT (SELECT org_id FROM orgs WHERE name = 'SOME COMPANY UG'), 1000.00
  UNION ALL
  SELECT (SELECT org_id FROM orgs WHERE name = 'SOME COMPANY UG'), 1500.00
  UNION ALL
  SELECT (SELECT org_id FROM orgs WHERE name = 'AAR UGANDA'), 2000.00
) p;

WITH orgs AS (
  SELECT org_id, name FROM organization WHERE name IN ('AAR UGANDA','OLD MUTUAL UG','SOME COMPANY UG')
)
INSERT INTO claims (org_id, status, amount, created_at)
SELECT org_id, status, amount, NOW() FROM (
  SELECT (SELECT org_id FROM orgs WHERE name = 'SOME COMPANY UG'), 'PENDING', 500.00
  UNION ALL
  SELECT (SELECT org_id FROM orgs WHERE name = 'SOME COMPANY UG'), 'APPROVED', 750.00
  UNION ALL
  SELECT (SELECT org_id FROM orgs WHERE name = 'AAR UGANDA'), 'PAID', 1000.00
) c;

COMMIT;
