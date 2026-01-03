# File: backend/app/models/product.py
"""
Pydantic models for Product API requests and responses
"""
from pydantic import BaseModel
from typing import Optional

class ProductBase(BaseModel):
    product_name: str
    product_description: Optional[str] = None
    price: int
    stock_quantity: int
    image_url: Optional[str] = None
    category_id: Optional[int] = None  # None means Uncategorized

class ProductCreate(ProductBase):
    pass

class ProductUpdate(ProductBase):
    pass

class ProductResponse(BaseModel):
    product_id: int
    product_name: str
    product_description: Optional[str]
    price: int
    stock_quantity: int
    image_url: Optional[str]
    category_id: Optional[int]
    category_name: Optional[str] = None  # Joined for convenience

    class Config:
        from_attributes = True