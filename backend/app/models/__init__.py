# Import order: base mixins → independent tables → FK-dependent tables
# This file is imported by alembic/env.py to register all models.

from app.models.base import TimestampMixin  # noqa: F401
from app.models.user import FarmerProfile, User  # noqa: F401
from app.models.farm import Farm, Field  # noqa: F401
from app.models.crop import Crop, CropCycle, FarmExpense, FarmTask  # noqa: F401
from app.models.agriculture import (  # noqa: F401
    CropGroup, CropVariety, Disease, FarmingPractice,
    Fertilizer, GrowthStage, Nutrient, Pest, Season, Treatment,
)
from app.models.marketplace import (  # noqa: F401
    Cart, CartItem, CropListing, Order, OrderItem,
    Product, ProductCategory,
)
from app.models.livestock import Livestock, LivestockHealthRecord, Vaccination  # noqa: F401
from app.models.education import Course, EducationCategory, GovernmentScheme, Lesson  # noqa: F401
from app.models.notification import Notification  # noqa: F401
