# File: backend/app/router/admin.py
"""
ShopHub - Admin Router
Groups admin-only endpoints (categories, products, etc.)
Currently: Category management (already has admin protection via get_current_admin)
Later: Product management will be moved here
"""
from fastapi import APIRouter
from app.router.categories import router as categories_router  # Re-use existing

router = APIRouter()

# Include category management under /admin/categories
router.include_router(
    categories_router,
    prefix="/categories",
    tags=["Admin - Categories"],
    dependencies=[]  # get_current_admin already in category router endpoints
)

# Future: Add product management here
# router.include_router(products_router, prefix="/products", tags=["Admin - Products"])