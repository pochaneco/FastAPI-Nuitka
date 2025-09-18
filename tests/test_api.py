import pytest
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)


def test_root():
    r = client.get("/")
    assert r.status_code == 200
    assert r.json()["message"].startswith("Hello")


def test_healthz():
    r = client.get("/healthz")
    assert r.status_code == 200
    assert r.json() == {"status": "ok"}


def test_create_and_get_item():
    payload = {"id": 1, "name": "Sample"}
    r = client.post("/items", json=payload)
    assert r.status_code == 201
    r2 = client.get("/items/1")
    assert r2.status_code == 200
    assert r2.json()["name"] == "Sample"
