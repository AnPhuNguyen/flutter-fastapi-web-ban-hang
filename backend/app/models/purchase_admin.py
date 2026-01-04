# File: backend/app/models/purchase_admin.py
"""
Pydantic models for Admin Purchased Orders
"""
from pydantic import BaseModel
from datetime import datetime

class AdminPurchasedOrder(BaseModel):
    order_id: int
    user_name: str
    created_at: datetime
    total_amount: int
    processed: bool

    class Config:
        from_attributes = True