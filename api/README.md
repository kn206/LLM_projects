## Minimal API for African Orgs

### Setup
```bash
cd api
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env  # adjust if your DB connection differs
```

### Run
```bash
uvicorn app.main:app --reload --port 8000
```

### Test
- GET `http://localhost:8000/countries`
- POST `http://localhost:8000/organizations` JSON: `{ "country_id": <id>, "name": "ACME UG", "currency": "UGX" }`
- POST `http://localhost:8000/premiums` JSON: `{ "org_id": <org_id>, "amount": 1234.56 }`
- POST `http://localhost:8000/claims` JSON: `{ "org_id": <org_id>, "status": "PENDING", "amount": 100.00 }`
