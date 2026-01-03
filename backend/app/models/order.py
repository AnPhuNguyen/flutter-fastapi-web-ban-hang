# File: backend/app/models/order.py
"""
Pydantic models for Order/Checkout
"""
from pydantic import BaseModel
from typing import Optional, List
from datetime import datetime

class OrderItemBase(BaseModel):
    product_id: int
    quantity: int

class OrderCreate(BaseModel):
    items: List[OrderItemBase]

class OrderItemResponse(BaseModel):
    product_id: int
    product_name: str
    quantity: int
    price: int  # price at time of purchase
    subtotal: int

class OrderResponse(BaseModel):
    order_id: int
    created_at: datetime
    is_purchased: bool
    total_amount: int
    items: List[OrderItemResponse]

class OrderHistoryResponse(BaseModel):
    order_id: int
    created_at: datetime
    is_purchased: bool
    total_amount: int
    item_count: int