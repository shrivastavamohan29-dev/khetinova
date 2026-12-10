"""
AgriNova — Phase 1 Tests
Covers:
    GET /
    GET /api/v1/system/health
    GET /api/v1/system/info

Database connectivity is tested via the /health endpoint.
If the DB is not configured in the test environment, the health
endpoint will return 503 and the test validates that degraded path.
"""

from fastapi.testclient import TestClient


# ======================================================================
# GET /
# ======================================================================


class TestRoot:
    def test_root_returns_200(self, client: TestClient) -> None:
        response = client.get("/")
        assert response.status_code == 200

    def test_root_success_flag(self, client: TestClient) -> None:
        response = client.get("/")
        body = response.json()
        assert body["success"] is True

    def test_root_contains_app_name(self, client: TestClient) -> None:
        body = client.get("/").json()
        assert "AgriNova" in body["message"]

    def test_root_data_has_docs_key(self, client: TestClient) -> None:
        body = client.get("/").json()
        assert "docs" in body["data"]
        assert body["data"]["docs"] == "/docs"

    def test_root_data_has_health_key(self, client: TestClient) -> None:
        body = client.get("/").json()
        assert "health" in body["data"]

    def test_root_data_has_version(self, client: TestClient) -> None:
        body = client.get("/").json()
        assert "version" in body["data"]


# ======================================================================
# GET /api/v1/system/health
# ======================================================================


class TestHealth:
    def test_health_returns_valid_status_code(self, client: TestClient) -> None:
        """Health must return 200 (healthy) or 503 (DB unreachable)."""
        response = client.get("/api/v1/system/health")
        assert response.status_code in (200, 503)

    def test_health_body_has_success_key(self, client: TestClient) -> None:
        response = client.get("/api/v1/system/health")
        body = response.json()
        assert "success" in body

    def test_health_body_has_message(self, client: TestClient) -> None:
        response = client.get("/api/v1/system/health")
        body = response.json()
        assert "message" in body

    def test_health_200_contains_database_status(self, client: TestClient) -> None:
        """If the DB is up, the response data must include database.status."""
        response = client.get("/api/v1/system/health")
        if response.status_code == 200:
            body = response.json()
            assert body["success"] is True
            assert body["data"]["database"]["status"] == "connected"

    def test_health_503_contains_error_code(self, client: TestClient) -> None:
        """If DB is down, a proper AgriNova error shape must be returned."""
        response = client.get("/api/v1/system/health")
        if response.status_code == 503:
            body = response.json()
            assert body["success"] is False
            assert "error_code" in body

    def test_health_data_has_uptime(self, client: TestClient) -> None:
        response = client.get("/api/v1/system/health")
        if response.status_code == 200:
            body = response.json()
            assert "uptime_seconds" in body["data"]
            assert body["data"]["uptime_seconds"] >= 0

    def test_health_data_has_environment(self, client: TestClient) -> None:
        response = client.get("/api/v1/system/health")
        if response.status_code == 200:
            body = response.json()
            assert "environment" in body["data"]


# ======================================================================
# GET /api/v1/system/info
# ======================================================================


class TestSystemInfo:
    def test_info_returns_200(self, client: TestClient) -> None:
        response = client.get("/api/v1/system/info")
        assert response.status_code == 200

    def test_info_success_flag(self, client: TestClient) -> None:
        body = client.get("/api/v1/system/info").json()
        assert body["success"] is True

    def test_info_has_app_name(self, client: TestClient) -> None:
        body = client.get("/api/v1/system/info").json()
        assert body["data"]["app"] == "AgriNova"

    def test_info_has_version(self, client: TestClient) -> None:
        body = client.get("/api/v1/system/info").json()
        assert "version" in body["data"]

    def test_info_has_phases(self, client: TestClient) -> None:
        body = client.get("/api/v1/system/info").json()
        assert "phases" in body["data"]
        assert "current" in body["data"]["phases"]
        assert "upcoming" in body["data"]["phases"]

    def test_info_has_docs_url(self, client: TestClient) -> None:
        body = client.get("/api/v1/system/info").json()
        assert body["data"]["docs_url"] == "/docs"

    def test_info_api_version_is_v1(self, client: TestClient) -> None:
        body = client.get("/api/v1/system/info").json()
        assert body["data"]["api_version"] == "v1"


# ======================================================================
# Error handling — unknown route
# ======================================================================


class TestErrorHandling:
    def test_unknown_route_returns_404(self, client: TestClient) -> None:
        response = client.get("/this-route-does-not-exist")
        assert response.status_code == 404

    def test_unknown_route_has_error_shape(self, client: TestClient) -> None:
        body = client.get("/this-route-does-not-exist").json()
        assert body["success"] is False
        assert "error_code" in body
        assert "message" in body
