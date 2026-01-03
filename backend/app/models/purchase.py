# File: backend/app/models/purchase.py
"""
Pydantic models for Purchase and Admin purchased orders
"""
from pydantic import BaseModel
from typing import Optional
from datetime import datetime

class PurchaseCreate(BaseModel):
    order_id: int

class PurchaseResponse(BaseModel):
    purchase_id: int
    order_id: int
    purchase_time: datetime
    is_processed: bool

class AdminPurchasedOrder(BaseModel):
    order_id: int
    user_name: str
    created_at: datetime
    total_amount: int
    processed: bool

    class Config:
        from_attributes = True