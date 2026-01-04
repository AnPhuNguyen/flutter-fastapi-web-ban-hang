# File: backend/app/main.py
"""
ShopHub FastAPI Backend - Main entry point
"""
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.router import (
    auth_router,
    categories_router,
    products_router,
    orders_router,
    purchases_router,
    admin_router  # ← Now correctly imported
)
app = FastAPI(
    title="ShopHub API",
    description="E-commerce backend built with FastAPI",
    version="1.0.0"
)

# CORS - allow Flutter web & Android
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Restrict in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(auth_router, prefix="/api/v1/auth", tags=["Authentication"])
app.include_router(categories_router, prefix="/api/v1/categories", tags=["Categories"])
app.include_router(products_router, prefix="/api/v1/products", tags=["Products"])
app.include_router(orders_router, prefix="/api/v1", tags=["Orders & Cart"])  # ← Changed: no /orders prefix here
app.include_router(purchases_router, prefix="/api/v1/purchases", tags=["Purchases (Admin)"])
app.include_router(admin_router, prefix="/api/v1/admin", tags=["Admin"])

@app.get("/",description="test")
def root():
    return {"message": "Welcome to ShopHub FastAPI Backend!"}
