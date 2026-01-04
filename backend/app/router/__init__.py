# File: backend/app/routers/__init__.py
"""
Export routers for import in main.py
"""
from .auth import router as auth_router
from .categories import router as categories_router
from .products import router as products_router
from .orders import router as orders_router
from .purchases import router as purchases_router
from .admin import router as admin_router