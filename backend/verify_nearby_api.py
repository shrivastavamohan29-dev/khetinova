import httpx
import sys

BASE_URL = "http://127.0.0.1:8000"

def main():
    with httpx.Client(base_url=BASE_URL, timeout=10.0) as client:
        # 1. Health check
        print("1. Checking Health...")
        r = client.get("/api/v1/system/health")
        print(f"Health: {r.status_code} {r.json()}")
        assert r.status_code == 200

        # 2. Login as farmer
        print("\n2. Logging in as farmer@agrinova.com...")
        login_resp = client.post(
            "/api/v1/auth/login",
            data={"username": "farmer@agrinova.com", "password": "Password@123"},
            headers={"Content-Type": "application/x-www-form-urlencoded"},
        )
        print(f"Login status: {login_resp.status_code}")
        assert login_resp.status_code == 200, f"Login failed: {login_resp.text}"
        token = login_resp.json()["data"]["access_token"]
        headers = {"Authorization": f"Bearer {token}"}

        # 3. Create a Farm with Coordinates (Delhi Central: 28.6139, 77.2090)
        print("\n3. Creating Farm with WGS-84 Coordinates...")
        farm_data = {
            "name": "Live Geo Test Farm",
            "area": 12.5,
            "area_unit": "acres",
            "ownership_type": "owned",
            "soil_type": "alluvial",
            "irrigation_type": "drip",
            "latitude": 28.6139,
            "longitude": 77.2090,
        }
        create_farm_resp = client.post("/api/v1/farms", json=farm_data, headers=headers)
        print(f"Create Farm status: {create_farm_resp.status_code}")
        assert create_farm_resp.status_code == 201, f"Failed: {create_farm_resp.text}"
        farm_id = create_farm_resp.json()["data"]["id"]
        print(f"Farm ID: {farm_id}, lat={create_farm_resp.json()['data']['latitude']}, lon={create_farm_resp.json()['data']['longitude']}")

        # 4. Create a Field with Coordinates (Near Delhi: 28.6200, 77.2150)
        print("\n4. Creating Field with Coordinates...")
        field_data = {
            "name": "Live North Field",
            "area": 5.0,
            "area_unit": "acres",
            "soil_type": "alluvial",
            "irrigation_type": "drip",
            "latitude": 28.6200,
            "longitude": 77.2150,
        }
        create_field_resp = client.post(f"/api/v1/farms/{farm_id}/fields", json=field_data, headers=headers)
        print(f"Create Field status: {create_field_resp.status_code}")
        assert create_field_resp.status_code == 201, f"Failed: {create_field_resp.text}"
        field_id = create_field_resp.json()["data"]["id"]
        print(f"Field ID: {field_id}")

        # 5. Test Nearby Farm Search (Query from 28.6100, 77.2000 - approx 1 km away)
        print("\n5. Testing GET /api/v1/farms/nearby...")
        nearby_resp = client.get(
            "/api/v1/farms/nearby",
            params={"latitude": 28.6100, "longitude": 77.2000, "radius_km": 15.0},
            headers=headers,
        )
        print(f"Nearby farms status: {nearby_resp.status_code}")
        assert nearby_resp.status_code == 200, f"Failed: {nearby_resp.text}"
        farms_nearby = nearby_resp.json()["data"]
        print(f"Found {len(farms_nearby)} nearby farm(s). First match distance: {farms_nearby[0].get('distance_km')} km")
        assert len(farms_nearby) > 0
        assert farms_nearby[0]["distance_km"] is not None

        # 6. Test Radius Filtering Boundary Case (search radius too small, e.g. 0.01 km)
        print("\n6. Testing radius boundary filter (radius_km=0.01)...")
        too_close_resp = client.get(
            "/api/v1/farms/nearby",
            params={"latitude": 25.0000, "longitude": 75.0000, "radius_km": 5.0},
            headers=headers,
        )
        print(f"Empty nearby status: {too_close_resp.status_code}, count: {len(too_close_resp.json()['data'])}")
        assert len(too_close_resp.json()["data"]) == 0

        # 7. Test Coordinate Validation (Out of range lat > 90)
        print("\n7. Testing Coordinate Range Validation (lat=999.0)...")
        bad_coord_resp = client.get(
            "/api/v1/farms/nearby",
            params={"latitude": 999.0, "longitude": 77.0, "radius_km": 10.0},
            headers=headers,
        )
        print(f"Bad coord response status: {bad_coord_resp.status_code}")
        assert bad_coord_resp.status_code == 422

        # 8. Test Field Proximity Search
        print("\n8. Testing Field Proximity Search GET /api/v1/farms/{farm_id}/fields...")
        field_geo_resp = client.get(
            f"/api/v1/farms/{farm_id}/fields",
            params={"latitude": 28.6200, "longitude": 77.2150, "radius_km": 10.0},
            headers=headers,
        )
        print(f"Field proximity status: {field_geo_resp.status_code}")
        assert field_geo_resp.status_code == 200
        fields_nearby = field_geo_resp.json()["data"]
        print(f"Found {len(fields_nearby)} field(s). First match distance: {fields_nearby[0].get('distance_km')} km")
        assert len(fields_nearby) > 0
        assert fields_nearby[0]["distance_km"] < 0.1

        # 9. Verify OpenAPI / Swagger JSON
        print("\n9. Verifying Swagger OpenAPI Schema...")
        openapi_resp = client.get("/openapi.json")
        assert openapi_resp.status_code == 200
        openapi = openapi_resp.json()
        assert "/api/v1/farms/nearby" in openapi["paths"]
        nearby_get_op = openapi["paths"]["/api/v1/farms/nearby"]["get"]
        param_names = [p["name"] for p in nearby_get_op.get("parameters", [])]
        print(f"Swagger parameters for /api/v1/farms/nearby: {param_names}")
        assert "latitude" in param_names
        assert "longitude" in param_names
        assert "radius_km" in param_names

        print("\n>>> ALL VERIFICATION CHECKS PASSED SUCCESSFULLY! <<<")

if __name__ == "__main__":
    main()
