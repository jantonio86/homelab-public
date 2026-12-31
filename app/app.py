import os

from flask import Flask, Response, jsonify
from prometheus_client import CONTENT_TYPE_LATEST, Counter, generate_latest

app = Flask(__name__)
VERSION = os.environ.get("APP_VERSION", "dev")
VISITS = Counter("homelab_visits_total", "Visits to the home page")


@app.get("/")
def home():
    VISITS.inc()
    return f"Hello from the home lab! Version: {VERSION}\n"


@app.get("/health")
def health():
    return jsonify(status="ok", version=VERSION)


@app.get("/metrics")
def metrics():
    return Response(generate_latest(), content_type=CONTENT_TYPE_LATEST)
