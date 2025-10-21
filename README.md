## African Organizations DB (PostgreSQL)

This project provisions a PostgreSQL database for African countries, organizations, premiums, and claims. It seeds all African countries excluding South Africa (ZA) and Namibia (NA).

### Components
- PostgreSQL 16 (Docker)
- pgAdmin 4 (Docker)
- SQL init scripts in `db/init` executed automatically on first container start

### ERD (high level)
```
country (id PK, code CHAR(2) UNIQUE, name UNIQUE)
  └─< organization (org_id PK, country_id FK country.id, name, currency, UNIQUE(country_id, name))
        ├─< premiums (id PK, org_id FK organization.org_id, amount, paid_at)
        └─< claims   (id PK, org_id FK organization.org_id, status ENUM-like check, amount, created_at)
```

### Quickstart

1) Start containers
```bash
docker compose up -d
```

2) Verify init completed
```bash
docker compose logs postgres
```

3) Connect via psql
```bash
docker exec -it africa-db-postgres psql -U africa -d africa_orgs
```

4) Example queries
```sql
-- Countries loaded (should not include ZA or NA)
SELECT code, name FROM country ORDER BY name;

-- Organizations by country
SELECT c.code, c.name AS country, o.org_id, o.name AS org, o.currency
FROM organization o JOIN country c ON c.id = o.country_id
ORDER BY c.code, o.name;

-- Premium totals per org
SELECT o.name AS organization, SUM(p.amount) AS total_premiums
FROM premiums p JOIN organization o ON o.org_id = p.org_id
GROUP BY o.name ORDER BY total_premiums DESC;

-- Claims status breakdown per org
SELECT o.name AS organization, c.status, SUM(c.amount) AS total_amount, COUNT(*) AS num_claims
FROM claims c JOIN organization o ON o.org_id = c.org_id
GROUP BY o.name, c.status
ORDER BY o.name, c.status;
```

### Operational notes
- Tables have foreign key constraints, cascading deletes on child tables, and useful indexes
- Currency is validated as ISO 4217-like `CHAR(3)`; adjust to reference table if needed
- `ON CONFLICT DO NOTHING` in seeds makes re-runs safe

### Optional: Minimal API
You can scaffold a minimal FastAPI service to expose endpoints for countries, organizations, premiums, and claims using SQLAlchemy. Ask to generate it if needed.
