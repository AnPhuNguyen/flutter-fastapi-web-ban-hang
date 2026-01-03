# File: backend/app/database.py
"""
Database configuration and session management for ShopHub FastAPI backend
Uses SQLAlchemy with pyodbc driver for Microsoft SQL Server
"""
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, declarative_base
from typing import Generator

# Update this URL to match your exact SQL Server setup
# Example for local named instance: DESKTOP-24QOS1E
# Driver: Use ODBC Driver 17 or 18 (install if needed)
server_name = 'DESKTOP-24QOS1E'
database_name = 'Qlweb_ban_hang'
username = 'sa'
password = '12345678'

SQLALCHEMY_DATABASE_URL = (
    "mssql+pyodbc:"
    f"//{username}"
    f":{password}"
    f"@{server_name}"
    f"/{database_name}"
    "?driver=ODBC+Driver+17+for+SQL+Server"
    "&TrustServerCertificate=yes"
)

engine = create_engine(
    SQLALCHEMY_DATABASE_URL,
    pool_pre_ping=True,
    fast_executemany=True  # Improves performance for bulk operations
)

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

Base = declarative_base()

def get_db() -> Generator:
    """Dependency to get DB session"""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()