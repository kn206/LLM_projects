from sqlalchemy import Column, Integer, BigInteger, Numeric, Text, CHAR, ForeignKey, CheckConstraint, text
from sqlalchemy.orm import declarative_base, relationship

Base = declarative_base()


class Country(Base):
    __tablename__ = "country"

    id = Column(Integer, primary_key=True)
    code = Column(CHAR(2), nullable=False, unique=True)
    name = Column(Text, nullable=False, unique=True)

    organizations = relationship("Organization", back_populates="country")


class Organization(Base):
    __tablename__ = "organization"

    org_id = Column(BigInteger, primary_key=True)
    country_id = Column(Integer, ForeignKey("country.id", onupdate="CASCADE", ondelete="RESTRICT"), nullable=False)
    name = Column(Text, nullable=False)
    currency = Column(CHAR(3), nullable=False)

    __table_args__ = (
        CheckConstraint(text("currency ~ '^[A-Z]{3}$'"), name="chk_currency"),
    )

    country = relationship("Country", back_populates="organizations")
    premiums = relationship("Premium", back_populates="organization", cascade="all, delete-orphan")
    claims = relationship("Claim", back_populates="organization", cascade="all, delete-orphan")


class Premium(Base):
    __tablename__ = "premiums"

    id = Column(BigInteger, primary_key=True)
    org_id = Column(BigInteger, ForeignKey("organization.org_id", onupdate="CASCADE", ondelete="CASCADE"), nullable=False)
    amount = Column(Numeric(18, 2), nullable=False)

    organization = relationship("Organization", back_populates="premiums")


class Claim(Base):
    __tablename__ = "claims"

    id = Column(BigInteger, primary_key=True)
    org_id = Column(BigInteger, ForeignKey("organization.org_id", onupdate="CASCADE", ondelete="CASCADE"), nullable=False)
    status = Column(Text, nullable=False)
    amount = Column(Numeric(18, 2), nullable=False)

    organization = relationship("Organization", back_populates="claims")
