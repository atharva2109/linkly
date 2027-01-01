import pytest
from fastapi.testclient import TestClient

from app.main import app


@pytest.fixture
def client():
    with TestClient(app) as c:
        yield c


def test_health_and_ready(client):
    assert client.get("/health").status_code == 200
    assert client.get("/ready").status_code == 200


def test_create_and_follow(client):
    created = client.post("/links", json={"url": "https://example.com/"})
    assert created.status_code == 201
    code = created.json()["code"]
    res = client.get(f"/r/{code}", follow_redirects=False)
    assert res.status_code == 307
    assert res.headers["location"] == "https://example.com/"


def test_bad_url_and_unknown_code(client):
    assert client.post("/links", json={"url": "nope"}).status_code == 422
    assert client.get("/r/missing").status_code == 404


def test_home_page(client):
    res = client.get("/")
    assert res.status_code == 200
    assert "Paste a long URL" in res.text
