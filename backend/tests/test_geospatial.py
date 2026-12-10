"""
AgriNova — Geospatial Tests (Phase 1)
Tests:
  - WGS-84 coordinate validation
  - Haversine mathematical distance accuracy
  - Bounding box index pre-filtering calculations
  - Boundary conditions (poles, equator, anti-meridian)
  - Pydantic schema coordinate pair validation
  - Database SQL Haversine query & index-backed bounding box filtering
  - Radius filtering & nearby distance sorting
  - Field coordinate storage and proximity querying
  - API authorization & error handling
"""

import math
import uuid
from contextlib import asynccontextmanager
import pytest
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine
from sqlalchemy.pool import NullPool

from app.core.config import settings
from app.core.geo import (
    bounding_box,
    haversine_distance_km,
    validate_coordinates,
)
from app.crud.farm import crud_farm, crud_field
from app.crud.user import crud_farmer_profile, crud_user
from app.schemas.farm import FarmCreate, FarmUpdate, FieldCreate, FieldUpdate
from app.schemas.user import FarmerProfileCreate, UserCreate


@asynccontextmanager
async def get_isolated_test_session():
    """Context manager for a clean, isolated database session with NullPool."""
    engine = create_async_engine(settings.DATABASE_URL, poolclass=NullPool)
    session_factory = async_sessionmaker(bind=engine, expire_on_commit=False, class_=AsyncSession)
    async with session_factory() as session:
        try:
            yield session
        finally:
            await session.close()
    await engine.dispose()


# ======================================================================
# 1. Coordinate Validation Unit Tests
# ======================================================================


class TestCoordinateValidation:
    def test_valid_coordinates(self) -> None:
        """Standard valid global coordinates."""
        validate_coordinates(0.0, 0.0)
        validate_coordinates(30.9010, 75.8573)
        validate_coordinates(-33.8688, 151.2093)
        validate_coordinates(90.0, 180.0)
        validate_coordinates(-90.0, -180.0)

    def test_allow_none(self) -> None:
        """Allow None when explicitly permitted."""
        validate_coordinates(None, None, allow_none=True)
        with pytest.raises(ValueError, match="Both latitude and longitude must be provided"):
            validate_coordinates(None, None, allow_none=False)

    def test_partial_none_rejected(self) -> None:
        """Reject providing one coordinate without the other."""
        with pytest.raises(ValueError, match="Both latitude and longitude must be provided together"):
            validate_coordinates(30.0, None)
        with pytest.raises(ValueError, match="Both latitude and longitude must be provided together"):
            validate_coordinates(None, 75.0)

    def test_latitude_out_of_bounds(self) -> None:
        """Latitude must strictly be within [-90, 90]."""
        with pytest.raises(ValueError, match="Latitude 90.001 is out of bounds"):
            validate_coordinates(90.001, 75.0)
        with pytest.raises(ValueError, match="Latitude -90.001 is out of bounds"):
            validate_coordinates(-90.001, 75.0)

    def test_longitude_out_of_bounds(self) -> None:
        """Longitude must strictly be within [-180, 180]."""
        with pytest.raises(ValueError, match="Longitude 180.001 is out of bounds"):
            validate_coordinates(30.0, 180.001)
        with pytest.raises(ValueError, match="Longitude -180.001 is out of bounds"):
            validate_coordinates(30.0, -180.001)

    def test_nan_and_inf_rejected(self) -> None:
        """NaN and Infinite values must be rejected."""
        with pytest.raises(ValueError, match="finite real number"):
            validate_coordinates(float("nan"), 75.0)
        with pytest.raises(ValueError, match="finite real number"):
            validate_coordinates(30.0, float("inf"))
        with pytest.raises(ValueError, match="finite real number"):
            validate_coordinates(float("-inf"), 75.0)

    def test_non_numeric_rejected(self) -> None:
        """Non-numeric inputs must be rejected."""
        with pytest.raises(ValueError, match="numeric values"):
            validate_coordinates("30.0", 75.0)  # type: ignore


# ======================================================================
# 2. Haversine Calculation Benchmark Tests
# ======================================================================


class TestHaversineAccuracy:
    def test_same_point_zero_distance(self) -> None:
        """Distance from a point to itself must be exactly 0.0."""
        d = haversine_distance_km(30.9010, 75.8573, 30.9010, 75.8573)
        assert d == 0.0

    def test_ludhiana_to_delhi_benchmark(self) -> None:
        """
        Ludhiana (30.9010, 75.8573) to New Delhi (28.6139, 77.2090).
        Great-circle distance is approx 285.8 km.
        """
        d = haversine_distance_km(30.9010, 75.8573, 28.6139, 77.2090)
        assert 284.0 <= d <= 288.0

    def test_london_to_paris_benchmark(self) -> None:
        """London (51.5074, -0.1278) to Paris (48.8566, 2.3522) ~ 343 km."""
        d = haversine_distance_km(51.5074, -0.1278, 48.8566, 2.3522)
        assert 340.0 <= d <= 346.0

    def test_equator_one_degree_distance(self) -> None:
        """1 degree along equator is approx 111.19 km."""
        d = haversine_distance_km(0.0, 0.0, 0.0, 1.0)
        assert 111.0 <= d <= 111.5

    def test_quarter_meridian_distance(self) -> None:
        """Equator to North Pole is approx 10,007 km (1/4 of Earth circumference)."""
        d = haversine_distance_km(0.0, 0.0, 90.0, 0.0)
        assert 10000.0 <= d <= 10015.0

    def test_anti_meridian_boundary(self) -> None:
        """Distance across the 180th meridian (e.g. 179° to -179°)."""
        d = haversine_distance_km(0.0, 179.0, 0.0, -179.0)
        assert 220.0 <= d <= 225.0


# ======================================================================
# 3. Bounding Box Pre-Filtering Tests
# ======================================================================


class TestBoundingBox:
    def test_standard_bounding_box(self) -> None:
        lat, lon = 30.9010, 75.8573
        min_lat, max_lat, min_lon, max_lon = bounding_box(lat, lon, 50.0)

        # Center point must be inside bounding box
        assert min_lat < lat < max_lat
        assert min_lon < lon < max_lon

        # Distance to bounding box edges should encompass radius
        d_north = haversine_distance_km(lat, lon, max_lat, lon)
        d_south = haversine_distance_km(lat, lon, min_lat, lon)
        assert d_north >= 49.0
        assert d_south >= 49.0

    def test_bounding_box_polar_clamping(self) -> None:
        """Bounding box near north pole must clamp at 90.0."""
        min_lat, max_lat, min_lon, max_lon = bounding_box(89.5, 0.0, 100.0)
        assert max_lat == 90.0
        assert -180.0 <= min_lon <= 180.0

    def test_non_positive_radius_rejected(self) -> None:
        with pytest.raises(ValueError, match="strictly positive"):
            bounding_box(30.0, 75.0, 0.0)
        with pytest.raises(ValueError, match="strictly positive"):
            bounding_box(30.0, 75.0, -10.0)


# ======================================================================
# 4. Pydantic Schema Coordinate Validation
# ======================================================================


class TestSchemaValidation:
    def test_farm_create_valid_coords(self) -> None:
        f = FarmCreate(name="Green Farm", latitude=30.9010, longitude=75.8573)
        assert f.latitude == 30.9010
        assert f.longitude == 75.8573

    def test_farm_create_none_coords(self) -> None:
        f = FarmCreate(name="No Geo Farm")
        assert f.latitude is None
        assert f.longitude is None

    def test_farm_create_partial_coords_rejected(self) -> None:
        with pytest.raises(ValueError, match="both be provided together"):
            FarmCreate(name="Bad Farm", latitude=30.0, longitude=None)
        with pytest.raises(ValueError, match="both be provided together"):
            FarmCreate(name="Bad Farm", latitude=None, longitude=75.0)

    def test_farm_create_out_of_bounds_rejected(self) -> None:
        with pytest.raises(ValueError):
            FarmCreate(name="Bad Farm", latitude=95.0, longitude=75.0)
        with pytest.raises(ValueError):
            FarmCreate(name="Bad Farm", latitude=30.0, longitude=185.0)

    def test_field_create_valid_coords(self) -> None:
        f = FieldCreate(name="Plot A", latitude=30.9020, longitude=75.8580)
        assert f.latitude == 30.9020
        assert f.longitude == 75.8580

    def test_field_create_partial_coords_rejected(self) -> None:
        with pytest.raises(ValueError, match="both be provided together"):
            FieldCreate(name="Bad Plot", latitude=30.0)


# ======================================================================
# 5. Database SQL Haversine & Radius Filter Integration Tests
# ======================================================================


@pytest.mark.asyncio
class TestDatabaseGeospatialQueries:
    async def test_nearby_farms_filtering_and_sorting(self) -> None:
        """
        Verify database-level bounding-box filtering and SQL Haversine sorting.
        Creates 3 farms:
          - Ludhiana Farm (Origin, ~0 km)
          - Jalandhar Farm (~54 km away)
          - Delhi Farm (~285 km away)
        """
        async with get_isolated_test_session() as session:
            unique_suffix = uuid.uuid4().hex[:8]
            user_in = UserCreate(
                email=f"geo_test_{unique_suffix}@agrinova.dev",
                name="Geo Test Farmer",
                password="Password@123",
                role="farmer",
            )
            user = await crud_user.create_with_password(session, obj_in=user_in)
            profile = await crud_farmer_profile.create_for_user(
                session, user_id=user.id, obj_in=FarmerProfileCreate()
            )

            # Farm 1: Ludhiana
            farm_ludhiana = await crud_farm.create_for_farmer(
                session,
                farmer_id=profile.id,
                obj_in=FarmCreate(
                    name=f"Ludhiana Farm {unique_suffix}",
                    latitude=30.9010,
                    longitude=75.8573,
                ),
            )

            # Farm 2: Jalandhar (~54 km north-west of Ludhiana)
            farm_jalandhar = await crud_farm.create_for_farmer(
                session,
                farmer_id=profile.id,
                obj_in=FarmCreate(
                    name=f"Jalandhar Farm {unique_suffix}",
                    latitude=31.3260,
                    longitude=75.5762,
                ),
            )

            # Farm 3: Delhi (~285 km south-east of Ludhiana)
            farm_delhi = await crud_farm.create_for_farmer(
                session,
                farmer_id=profile.id,
                obj_in=FarmCreate(
                    name=f"Delhi Farm {unique_suffix}",
                    latitude=28.6139,
                    longitude=77.2090,
                ),
            )
            await session.commit()

            # Query from Ludhiana center point (30.9010, 75.8573)
            # Test Radius 10 km -> Only Ludhiana Farm
            res_10km = await crud_farm.get_nearby(
                session,
                latitude=30.9010,
                longitude=75.8573,
                radius_km=10.0,
                farmer_id=profile.id,
            )
            assert len(res_10km) == 1
            assert res_10km[0][0].id == farm_ludhiana.id
            assert res_10km[0][1] < 1.0  # distance approx 0 km

            # Test Radius 70 km -> Ludhiana Farm AND Jalandhar Farm, but NOT Delhi
            res_70km = await crud_farm.get_nearby(
                session,
                latitude=30.9010,
                longitude=75.8573,
                radius_km=70.0,
                farmer_id=profile.id,
            )
            assert len(res_70km) == 2
            # Verify ascending sort order: Ludhiana (0 km) < Jalandhar (~54 km)
            assert res_70km[0][0].id == farm_ludhiana.id
            assert res_70km[1][0].id == farm_jalandhar.id
            assert res_70km[0][1] < res_70km[1][1]
            assert 50.0 <= res_70km[1][1] <= 60.0

            # Test Radius 350 km -> All 3 farms, sorted ascending
            res_350km = await crud_farm.get_nearby(
                session,
                latitude=30.9010,
                longitude=75.8573,
                radius_km=350.0,
                farmer_id=profile.id,
            )
            assert len(res_350km) == 3
            assert res_350km[0][0].id == farm_ludhiana.id
            assert res_350km[1][0].id == farm_jalandhar.id
            assert res_350km[2][0].id == farm_delhi.id
            assert res_350km[0][1] < res_350km[1][1] < res_350km[2][1]
            assert 280.0 <= res_350km[2][1] <= 290.0

    async def test_field_coordinates_and_nearby(self) -> None:
        """Verify field coordinates and proximity search."""
        async with get_isolated_test_session() as session:
            unique_suffix = uuid.uuid4().hex[:8]
            user_in = UserCreate(
                email=f"field_geo_{unique_suffix}@agrinova.dev",
                name="Field Geo Farmer",
                password="Password@123",
                role="farmer",
            )
            user = await crud_user.create_with_password(session, obj_in=user_in)
            profile = await crud_farmer_profile.create_for_user(
                session, user_id=user.id, obj_in=FarmerProfileCreate()
            )

            farm = await crud_farm.create_for_farmer(
                session,
                farmer_id=profile.id,
                obj_in=FarmCreate(
                    name=f"Field Farm {unique_suffix}",
                    latitude=30.9010,
                    longitude=75.8573,
                ),
            )

            # Field 1: Near farm center (~100m away)
            field1 = await crud_field.create_for_farm(
                session,
                farm_id=farm.id,
                obj_in=FieldCreate(
                    name=f"North Field {unique_suffix}",
                    latitude=30.9020,
                    longitude=75.8580,
                ),
            )

            # Field 2: Far field (~25 km away)
            field2 = await crud_field.create_for_farm(
                session,
                farm_id=farm.id,
                obj_in=FieldCreate(
                    name=f"Remote Field {unique_suffix}",
                    latitude=31.1000,
                    longitude=75.8580,
                ),
            )
            await session.commit()

            # Query nearby fields within 5 km
            nearby_fields = await crud_field.get_nearby(
                session,
                latitude=30.9010,
                longitude=75.8573,
                radius_km=5.0,
                farm_id=farm.id,
            )
            assert len(nearby_fields) == 1
            assert nearby_fields[0][0].id == field1.id
            assert nearby_fields[0][1] < 1.0


# ======================================================================
# 6. Authorization & API Error Handling Tests
# ======================================================================


class TestFarmApiAuth:
    def test_unauthenticated_requests_rejected(self, client) -> None:
        """All farm routes must reject unauthenticated requests with 401."""
        assert client.get("/api/v1/farms").status_code == 401
        assert client.get("/api/v1/farms/nearby?latitude=30.0&longitude=75.0").status_code == 401
        assert client.post("/api/v1/farms", json={"name": "No Auth"}).status_code == 401
        random_id = str(uuid.uuid4())
        assert client.get(f"/api/v1/farms/{random_id}").status_code == 401
        assert client.put(f"/api/v1/farms/{random_id}", json={"name": "New"}).status_code == 401
        assert client.delete(f"/api/v1/farms/{random_id}").status_code == 401
        assert client.get(f"/api/v1/farms/{random_id}/fields").status_code == 401
        assert client.post(f"/api/v1/farms/{random_id}/fields", json={"name": "Plot"}).status_code == 401
