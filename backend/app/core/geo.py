"""
AgriNova — Geospatial Utilities & Haversine Mathematics
WGS-84 Decimal Degrees Coordinate Architecture (No PostGIS Required)

Provides:
  - WGS-84 coordinate validation (-90 <= lat <= 90, -180 <= lon <= 180)
  - Pure-Python high-precision Haversine formula
  - Bounding-box pre-filtering calculator for database index acceleration
  - PostgreSQL-compatible SQLAlchemy Haversine SQL expression generator
"""

import math
from typing import Optional, Tuple
from sqlalchemy import Float, cast, func
from sqlalchemy.sql.elements import ColumnElement

# Mean Earth radius in kilometers (WGS-84 / IUGG recommendation)
EARTH_RADIUS_KM = 6371.0088


def validate_coordinates(
    latitude: Optional[float],
    longitude: Optional[float],
    allow_none: bool = False,
) -> None:
    """
    Validate that latitude and longitude comply with WGS-84 bounds.

    - Latitude must be between -90.0 and 90.0 inclusive.
    - Longitude must be between -180.0 and 180.0 inclusive.
    - Values must be finite real numbers (no NaN, no Infinity).

    Raises:
        ValueError: If any coordinate is invalid.
    """
    if latitude is None and longitude is None:
        if allow_none:
            return
        raise ValueError("Both latitude and longitude must be provided.")

    if (latitude is None) != (longitude is None):
        raise ValueError("Both latitude and longitude must be provided together.")

    if not isinstance(latitude, (int, float)) or not isinstance(longitude, (int, float)):
        raise ValueError("Latitude and longitude must be numeric values.")

    if math.isnan(latitude) or math.isinf(latitude):
        raise ValueError("Latitude must be a finite real number.")

    if math.isnan(longitude) or math.isinf(longitude):
        raise ValueError("Longitude must be a finite real number.")

    if not (-90.0 <= latitude <= 90.0):
        raise ValueError(
            f"Latitude {latitude} is out of bounds. Must be between -90.0 and 90.0 degrees."
        )

    if not (-180.0 <= longitude <= 180.0):
        raise ValueError(
            f"Longitude {longitude} is out of bounds. Must be between -180.0 and 180.0 degrees."
        )


def haversine_distance_km(
    lat1: float,
    lon1: float,
    lat2: float,
    lon2: float,
) -> float:
    """
    Calculate the great-circle distance between two points on the Earth
    using the Haversine formula.

    All arguments in decimal degrees (WGS-84).
    Returns distance in kilometers.
    """
    validate_coordinates(lat1, lon1)
    validate_coordinates(lat2, lon2)

    # Convert decimal degrees to radians
    phi1 = math.radians(lat1)
    phi2 = math.radians(lat2)
    delta_phi = math.radians(lat2 - lat1)
    delta_lambda = math.radians(lon2 - lon1)

    # Haversine formula
    a = (
        math.sin(delta_phi / 2.0) ** 2
        + math.cos(phi1) * math.cos(phi2) * math.sin(delta_lambda / 2.0) ** 2
    )

    # Clamp 'a' between 0.0 and 1.0 to prevent domain errors with float inaccuracies
    a = min(1.0, max(0.0, a))
    c = 2.0 * math.atan2(math.sqrt(a), math.sqrt(1.0 - a))

    return round(EARTH_RADIUS_KM * c, 4)


def bounding_box(
    latitude: float,
    longitude: float,
    radius_km: float,
) -> Tuple[float, float, float, float]:
    """
    Calculate an approximate bounding box around a center point for a given radius in km.

    This bounding box is used as a fast, index-accelerated pre-filter in SQL
    (B-tree index on latitude/longitude) before applying the exact Haversine calculation.

    Returns:
        (min_latitude, max_latitude, min_longitude, max_longitude)
    """
    validate_coordinates(latitude, longitude)
    if radius_km <= 0:
        raise ValueError(f"radius_km must be strictly positive, got {radius_km}")

    # 1 degree of latitude is approximately 111.045 km everywhere
    delta_lat = radius_km / 111.045
    min_lat = max(-90.0, latitude - delta_lat)
    max_lat = min(90.0, latitude + delta_lat)

    # 1 degree of longitude varies by cosine of latitude
    # Near poles, longitude spans full range [-180, 180]
    cos_lat = math.cos(math.radians(latitude))
    if cos_lat > 0.00001:
        delta_lon = radius_km / (111.045 * cos_lat)
        min_lon = max(-180.0, longitude - delta_lon)
        max_lon = min(180.0, longitude + delta_lon)
    else:
        min_lon = -180.0
        max_lon = 180.0

    return (round(min_lat, 6), round(max_lat, 6), round(min_lon, 6), round(max_lon, 6))


def haversine_sql_expression(
    lat_column,
    lon_column,
    target_lat: float,
    target_lon: float,
) -> ColumnElement:
    """
    Build a PostgreSQL-compatible SQLAlchemy expression that computes the Haversine
    distance in kilometers entirely inside the database engine.

    Uses PostgreSQL native trig functions: radians(), sin(), cos(), sqrt(), asin(), power().
    Safe for parameterized queries.
    """
    validate_coordinates(target_lat, target_lon)

    # Cast inputs to float if needed
    col_lat = cast(lat_column, Float)
    col_lon = cast(lon_column, Float)

    # Pre-compute radians for static target point
    target_lat_rad = math.radians(target_lat)
    target_lon_rad = math.radians(target_lon)

    # Difference in radians
    dlat = func.radians(col_lat) - target_lat_rad
    dlon = func.radians(col_lon) - target_lon_rad

    # Col lat in radians
    col_lat_rad = func.radians(col_lat)

    # a = sin^2(dlat/2) + cos(lat1) * cos(lat2) * sin^2(dlon/2)
    a = (
        func.power(func.sin(dlat / 2.0), 2)
        + math.cos(target_lat_rad) * func.cos(col_lat_rad) * func.power(func.sin(dlon / 2.0), 2)
    )

    # Clamp a in [0.0, 1.0] for numerical stability
    clamped_a = func.least(1.0, func.greatest(0.0, a))
    c = 2.0 * func.asin(func.sqrt(clamped_a))

    return cast(EARTH_RADIUS_KM * c, Float).label("distance_km")
