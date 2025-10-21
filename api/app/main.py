from fastapi import FastAPI, Depends, HTTPException
from sqlalchemy.orm import Session
from .db import get_db
from . import models, schemas

app = FastAPI(title="African Orgs API")


@app.get("/countries", response_model=list[schemas.CountryOut])
def list_countries(db: Session = Depends(get_db)):
    return db.query(models.Country).order_by(models.Country.name).all()


@app.get("/organizations", response_model=list[schemas.OrganizationOut])
def list_organizations(db: Session = Depends(get_db)):
    return db.query(models.Organization).order_by(models.Organization.name).all()


@app.post("/organizations", response_model=schemas.OrganizationOut)
def create_organization(payload: schemas.OrganizationCreate, db: Session = Depends(get_db)):
    country = db.query(models.Country).filter(models.Country.id == payload.country_id).first()
    if not country:
        raise HTTPException(status_code=400, detail="Invalid country_id")
    org = models.Organization(country_id=payload.country_id, name=payload.name, currency=payload.currency)
    db.add(org)
    db.commit()
    db.refresh(org)
    return org


@app.post("/premiums", response_model=schemas.PremiumOut)
def create_premium(payload: schemas.PremiumCreate, db: Session = Depends(get_db)):
    org = db.query(models.Organization).filter(models.Organization.org_id == payload.org_id).first()
    if not org:
        raise HTTPException(status_code=400, detail="Invalid org_id")
    p = models.Premium(org_id=payload.org_id, amount=payload.amount)
    db.add(p)
    db.commit()
    db.refresh(p)
    return p


@app.post("/claims", response_model=schemas.ClaimOut)
def create_claim(payload: schemas.ClaimCreate, db: Session = Depends(get_db)):
    org = db.query(models.Organization).filter(models.Organization.org_id == payload.org_id).first()
    if not org:
        raise HTTPException(status_code=400, detail="Invalid org_id")
    c = models.Claim(org_id=payload.org_id, status=payload.status, amount=payload.amount)
    db.add(c)
    db.commit()
    db.refresh(c)
    return c
