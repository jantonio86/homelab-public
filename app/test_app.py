from app import app

client = app.test_client()


def test_home_says_hello():
    response = client.get("/")
    assert response.status_code == 200
    assert "Hello from the home lab" in response.text


def test_health_is_ok():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json["status"] == "ok"


def test_metrics_count_visits():
    client.get("/")
    assert "homelab_visits_total" in client.get("/metrics").text
