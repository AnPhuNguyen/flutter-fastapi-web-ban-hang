# File: backend/app/models/category.py
"""
Updated Pydantic model - product_count is always int (0 if none)
"""
from pydantic import BaseModel
from typing import Optional

class CategoryBase(BaseModel):
    category_name: str

class CategoryCreate(CategoryBase):
    pass

class CategoryUpdate(CategoryBase):
    pass

class CategoryResponse(BaseModel):
    category_id: int
    category_name: str
    product_count: int = 0  # Default 0, always present

    class Config:
        from_attributes = True