from pydantic import BaseModel
from typing import Optional, List


class CountryOut(BaseModel):
    id: int
    code: str
    name: str

    class Config:
        from_attributes = True


class OrganizationCreate(BaseModel):
    country_id: int
    name: str
    currency: str


class OrganizationOut(BaseModel):
    org_id: int
    country_id: int
    name: str
    currency: str

    class Config:
        from_attributes = True


class PremiumCreate(BaseModel):
    org_id: int
    amount: float


class ClaimCreate(BaseModel):
    org_id: int
    status: str
    amount: float


class PremiumOut(BaseModel):
    id: int
    org_id: int
    amount: float

    class Config:
        from_attributes = True


class ClaimOut(BaseModel):
    id: int
    org_id: int
    status: str
    amount: float

    class Config:
        from_attributes = True
