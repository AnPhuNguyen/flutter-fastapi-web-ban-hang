# File: backend/app/models/cart.py
"""
Pydantic models for Cart operations
"""
from pydantic import BaseModel
from typing import List, Dict

class CartItem(BaseModel):
    product_id: int
    quantity: int

class CartResponse(BaseModel):
    items: List[Dict]  # Each item: product details + quantity
    total_items: int
    total_amount: int