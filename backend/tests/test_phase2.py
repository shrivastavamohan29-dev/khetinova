"""
AgriNova — Phase 2 Tests
Covers:
  - All ORM model imports succeed (no circular imports, no missing refs)
  - All Pydantic schema imports succeed
  - All CRUD imports succeed
  - Schema Create/Update/Response round-trips behave correctly
  - Schema validation rejects bad input
  - Enum values are consistent with model expectations

These tests are intentionally offline — they do NOT require a live
PostgreSQL connection.  Database integration tests (actual INSERTs)
require the DB to be running; those are skipped gracefully when
the DB is unavailable.
"""

import uuid
from datetime import date, datetime, timezone

import pytest


# ======================================================================
# 1. Import smoke tests — verify nothing blows up on import
# ======================================================================


class TestModelImports:
    def test_user_model_imports(self) -> None:
        from app.models.user import FarmerProfile, User, UserRole  # noqa: F401

    def test_farm_model_imports(self) -> None:
        from app.models.farm import (  # noqa: F401
            AreaUnit,
            Farm,
            Field,
            IrrigationType,
            OwnershipType,
            SoilType,
        )

    def test_crop_model_imports(self) -> None:
        from app.models.crop import (  # noqa: F401
            Crop,
            CropCategory,
            CropCycle,
            CropStage,
            CycleStatus,
            ExpenseCategory,
            FarmExpense,
            FarmTask,
            HealthStatus,
            TaskStatus,
            TaskType,
        )

    def test_models_init_imports(self) -> None:
        """models/__init__.py re-exports all models without error."""
        from app.models import Crop, CropCycle, Farm, FarmExpense  # noqa: F401
        from app.models import FarmTask, FarmerProfile, Field, User  # noqa: F401

    def test_base_metadata_has_tables(self) -> None:
        """After importing all models, Base.metadata should contain all Phase 2 core tables."""
        import app.models  # noqa: F401 — triggers all model imports
        from app.core.database import Base

        table_names = set(Base.metadata.tables.keys())
        # Phase 2 core tables must all be present (subset check — new phases add more tables)
        required = {
            "users",
            "farmer_profiles",
            "farms",
            "fields",
            "crops",
            "crop_cycles",
            "farm_tasks",
            "farm_expenses",
        }
        assert required.issubset(table_names), (
            f"Missing required tables: {required - table_names}"
        )


# ======================================================================
# 2. Schema import smoke tests
# ======================================================================


class TestSchemaImports:
    def test_base_schema_imports(self) -> None:
        from app.schemas.base import AgriNovaBase, TimestampSchema  # noqa: F401

    def test_user_schema_imports(self) -> None:
        from app.schemas.user import (  # noqa: F401
            FarmerProfileCreate,
            FarmerProfileResponse,
            FarmerProfileUpdate,
            UserCreate,
            UserResponse,
            UserUpdate,
        )

    def test_farm_schema_imports(self) -> None:
        from app.schemas.farm import (  # noqa: F401
            FarmCreate,
            FarmResponse,
            FarmUpdate,
            FieldCreate,
            FieldResponse,
            FieldUpdate,
        )

    def test_crop_schema_imports(self) -> None:
        from app.schemas.crop import (  # noqa: F401
            CropCreate,
            CropCycleCreate,
            CropCycleResponse,
            CropCycleUpdate,
            CropResponse,
            CropUpdate,
            FarmExpenseCreate,
            FarmExpenseResponse,
            FarmExpenseUpdate,
            FarmTaskCreate,
            FarmTaskResponse,
            FarmTaskUpdate,
        )


# ======================================================================
# 3. CRUD import smoke tests
# ======================================================================


class TestCRUDImports:
    def test_crud_base_imports(self) -> None:
        from app.crud.base import CRUDBase  # noqa: F401

    def test_crud_user_imports(self) -> None:
        from app.crud.user import CRUDFarmerProfile, CRUDUser  # noqa: F401
        from app.crud.user import crud_farmer_profile, crud_user  # noqa: F401

    def test_crud_farm_imports(self) -> None:
        from app.crud.farm import CRUDFarm, CRUDField  # noqa: F401
        from app.crud.farm import crud_farm, crud_field  # noqa: F401

    def test_crud_crop_imports(self) -> None:
        from app.crud.crop import CRUDCrop, CRUDCropCycle  # noqa: F401
        from app.crud.crop import crud_crop, crud_crop_cycle  # noqa: F401
        from app.crud.crop import crud_farm_expense, crud_farm_task  # noqa: F401

    def test_crud_init_imports(self) -> None:
        from app.crud import crud_crop, crud_crop_cycle  # noqa: F401
        from app.crud import crud_farm, crud_farm_expense  # noqa: F401
        from app.crud import crud_farm_task, crud_farmer_profile  # noqa: F401
        from app.crud import crud_field, crud_user  # noqa: F401


# ======================================================================
# 4. UserCreate schema validation
# ======================================================================


class TestUserCreateSchema:
    def test_valid_user_create(self) -> None:
        from app.schemas.user import UserCreate

        u = UserCreate(
            name="Ravi Kumar",
            email="ravi@example.com",
            password="securepass123",
        )
        assert u.name == "Ravi Kumar"
        assert u.email == "ravi@example.com"
        assert u.role == "farmer"

    def test_name_too_short_raises(self) -> None:
        from pydantic import ValidationError

        from app.schemas.user import UserCreate

        with pytest.raises(ValidationError):
            UserCreate(name="R", email="r@example.com", password="pass1234")

    def test_password_too_short_raises(self) -> None:
        from pydantic import ValidationError

        from app.schemas.user import UserCreate

        with pytest.raises(ValidationError):
            UserCreate(name="Ravi Kumar", email="r@example.com", password="short")

    def test_invalid_email_raises(self) -> None:
        from pydantic import ValidationError

        from app.schemas.user import UserCreate

        with pytest.raises(ValidationError):
            UserCreate(name="Ravi Kumar", email="not-an-email", password="pass1234")

    def test_invalid_role_raises(self) -> None:
        from pydantic import ValidationError

        from app.schemas.user import UserCreate

        with pytest.raises(ValidationError):
            UserCreate(
                name="Ravi",
                email="r@example.com",
                password="pass1234",
                role="superuser",
            )

    def test_no_hashed_password_in_response_schema(self) -> None:
        """hashed_password must not be a field on UserResponse."""
        from app.schemas.user import UserResponse

        fields = UserResponse.model_fields
        assert "hashed_password" not in fields
        assert "password" not in fields


# ======================================================================
# 5. FarmerProfileCreate schema validation
# ======================================================================


class TestFarmerProfileSchema:
    def test_valid_farmer_profile_create(self) -> None:
        from app.schemas.user import FarmerProfileCreate

        fp = FarmerProfileCreate(
            language="hi",
            state="Maharashtra",
            district="Pune",
            village="Shivpur",
            farming_experience=10,
            preferred_crops=["wheat", "rice"],
        )
        assert fp.state == "Maharashtra"
        assert fp.farming_experience == 10
        assert fp.preferred_crops == ["wheat", "rice"]

    def test_experience_out_of_range_raises(self) -> None:
        from pydantic import ValidationError

        from app.schemas.user import FarmerProfileCreate

        with pytest.raises(ValidationError):
            FarmerProfileCreate(farming_experience=150)

    def test_all_fields_optional(self) -> None:
        from app.schemas.user import FarmerProfileCreate

        fp = FarmerProfileCreate()
        assert fp.state is None
        assert fp.preferred_crops is None


# ======================================================================
# 6. FarmCreate schema validation
# ======================================================================


class TestFarmSchema:
    def test_valid_farm_create(self) -> None:
        from app.schemas.farm import FarmCreate

        f = FarmCreate(
            name="North Field Farm",
            area=12.5,
            area_unit="acre",
            soil_type="alluvial",
            latitude=18.52,
            longitude=73.85,
        )
        assert f.name == "North Field Farm"
        assert f.area == 12.5

    def test_latitude_out_of_range_raises(self) -> None:
        from pydantic import ValidationError

        from app.schemas.farm import FarmCreate

        with pytest.raises(ValidationError):
            FarmCreate(name="Bad Farm", latitude=100.0)

    def test_longitude_out_of_range_raises(self) -> None:
        from pydantic import ValidationError

        from app.schemas.farm import FarmCreate

        with pytest.raises(ValidationError):
            FarmCreate(name="Bad Farm", longitude=200.0)

    def test_negative_area_raises(self) -> None:
        from pydantic import ValidationError

        from app.schemas.farm import FarmCreate

        with pytest.raises(ValidationError):
            FarmCreate(name="Bad Farm", area=-5.0)


# ======================================================================
# 7. CropCreate schema validation
# ======================================================================


class TestCropSchema:
    def test_valid_crop_create(self) -> None:
        from app.schemas.crop import CropCreate

        c = CropCreate(
            name="Wheat",
            category="cereal",
            scientific_name="Triticum aestivum",
            description="A staple cereal crop.",
        )
        assert c.name == "Wheat"
        assert c.category == "cereal"

    def test_empty_name_raises(self) -> None:
        from pydantic import ValidationError

        from app.schemas.crop import CropCreate

        with pytest.raises(ValidationError):
            CropCreate(name="")


# ======================================================================
# 8. CropCycleCreate schema validation
# ======================================================================


class TestCropCycleSchema:
    def test_valid_crop_cycle_create(self) -> None:
        from app.schemas.crop import CropCycleCreate

        field_id = uuid.uuid4()
        crop_id = uuid.uuid4()
        cc = CropCycleCreate(
            field_id=field_id,
            crop_id=crop_id,
            variety="HD-2967",
            sowing_date=date(2026, 11, 1),
            expected_harvest_date=date(2027, 3, 15),
            status="planned",
            health_status="unknown",
        )
        assert cc.field_id == field_id
        assert cc.variety == "HD-2967"

    def test_defaults_applied(self) -> None:
        from app.schemas.crop import CropCycleCreate

        cc = CropCycleCreate(
            field_id=uuid.uuid4(),
            crop_id=uuid.uuid4(),
        )
        assert cc.status == "planned"
        assert cc.health_status == "unknown"


# ======================================================================
# 9. FarmExpenseCreate schema validation
# ======================================================================


class TestFarmExpenseSchema:
    def test_valid_expense_create(self) -> None:
        from app.schemas.crop import FarmExpenseCreate

        e = FarmExpenseCreate(
            category="seed",
            amount=1500.0,
            expense_date=date(2026, 11, 5),
        )
        assert e.amount == 1500.0
        assert e.category == "seed"

    def test_zero_amount_raises(self) -> None:
        from pydantic import ValidationError

        from app.schemas.crop import FarmExpenseCreate

        with pytest.raises(ValidationError):
            FarmExpenseCreate(
                category="seed",
                amount=0,
                expense_date=date(2026, 11, 5),
            )

    def test_negative_amount_raises(self) -> None:
        from pydantic import ValidationError

        from app.schemas.crop import FarmExpenseCreate

        with pytest.raises(ValidationError):
            FarmExpenseCreate(
                category="seed",
                amount=-100,
                expense_date=date(2026, 11, 5),
            )


# ======================================================================
# 10. FarmTaskCreate schema validation
# ======================================================================


class TestFarmTaskSchema:
    def test_valid_task_create(self) -> None:
        from app.schemas.crop import FarmTaskCreate

        t = FarmTaskCreate(
            title="Apply nitrogen fertilizer",
            task_type="fertilization",
            due_date=date(2026, 12, 1),
        )
        assert t.title == "Apply nitrogen fertilizer"
        assert t.status == "pending"

    def test_empty_title_raises(self) -> None:
        from pydantic import ValidationError

        from app.schemas.crop import FarmTaskCreate

        with pytest.raises(ValidationError):
            FarmTaskCreate(title="")


# ======================================================================
# 11. Enum value consistency
# ======================================================================


class TestEnumValues:
    def test_user_role_values(self) -> None:
        from app.models.user import UserRole

        assert UserRole.FARMER.value == "farmer"
        assert UserRole.OFFICER.value == "officer"
        assert UserRole.ADMIN.value == "admin"

    def test_crop_category_values(self) -> None:
        from app.models.crop import CropCategory

        assert CropCategory.CEREAL.value == "cereal"
        assert CropCategory.VEGETABLE.value == "vegetable"

    def test_cycle_status_values(self) -> None:
        from app.models.crop import CycleStatus

        assert CycleStatus.PLANNED.value == "planned"
        assert CycleStatus.ACTIVE.value == "active"
        assert CycleStatus.COMPLETED.value == "completed"

    def test_task_status_values(self) -> None:
        from app.models.crop import TaskStatus

        assert TaskStatus.PENDING.value == "pending"
        assert TaskStatus.COMPLETED.value == "completed"

    def test_health_status_values(self) -> None:
        from app.models.crop import HealthStatus

        assert HealthStatus.HEALTHY.value == "healthy"
        assert HealthStatus.UNKNOWN.value == "unknown"

    def test_soil_type_values(self) -> None:
        from app.models.farm import SoilType

        assert SoilType.ALLUVIAL.value == "alluvial"
        assert SoilType.BLACK.value == "black"

    def test_area_unit_values(self) -> None:
        from app.models.farm import AreaUnit

        assert AreaUnit.ACRE.value == "acre"
        assert AreaUnit.HECTARE.value == "hectare"
        assert AreaUnit.BIGHA.value == "bigha"


# ======================================================================
# 12. TimestampSchema round-trip
# ======================================================================


class TestTimestampSchema:
    def test_timestamp_schema_accepts_datetimes(self) -> None:
        from app.schemas.base import TimestampSchema

        now = datetime.now(timezone.utc)
        ts = TimestampSchema(created_at=now, updated_at=now)
        assert ts.created_at == now

    def test_from_attributes_config(self) -> None:
        """Ensure from_attributes is enabled on all schema bases."""
        from app.schemas.base import AgriNovaBase

        assert AgriNovaBase.model_config.get("from_attributes") is True
