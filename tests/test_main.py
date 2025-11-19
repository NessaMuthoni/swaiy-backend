"""Test main application endpoints."""

from fastapi.testclient import TestClient


def test_health_check(client: TestClient):
    """Test health check endpoint."""
    response = client.get("/health")
    
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "healthy"
    assert "version" in data
    assert "environment" in data


def test_root_endpoint(client: TestClient):
    """Test root endpoint."""
    response = client.get("/")
    
    assert response.status_code == 200
    data = response.json()
    assert "message" in data
    assert "version" in data
    assert data["message"] == "Welcome to Swaiy API"


def test_cors_headers(client: TestClient):
    """Test CORS headers are present."""
    response = client.options(
        "/health",
        headers={
            "Origin": "http://localhost:3000",
            "Access-Control-Request-Method": "GET",
        }
    )
    
    assert response.status_code == 200
    assert "access-control-allow-origin" in response.headers


def test_request_id_header(client: TestClient):
    """Test that request ID is added to responses."""
    response = client.get("/health")
    
    assert "x-request-id" in response.headers
    assert len(response.headers["x-request-id"]) > 0


def test_process_time_header(client: TestClient):
    """Test that process time is added to responses."""
    response = client.get("/health")
    
    assert "x-process-time" in response.headers
    process_time = float(response.headers["x-process-time"])
    assert process_time > 0
