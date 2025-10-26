# app/lambda_function.py
# Fusion de app.py + handler en un seul module pour la Lambda.
# Handler Lambda : app.lambda_function.lambda_handler
#
# Assure-toi que function.zip contient ce fichier (le workflow zippe tout le dossier app/).
# Requirements (app/requirements.txt) doit contenir Flask et awsgi.

import logging
from typing import Any, Dict

import awsgi
from flask import Flask, jsonify, request

# --- Flask application ---
app = Flask(__name__)

@app.route("/")
def index():
    return jsonify(message="Hello from Flask on Lambda!"), 200

@app.route("/ping")
def ping():
    return jsonify(ping="pong"), 200

@app.route("/echo", methods=["POST"])
def echo():
    data = request.get_json(silent=True) or {}
    return jsonify(echo=data), 200

# --- Lambda handler ---
logger = logging.getLogger(__name__)
logger.setLevel(logging.INFO)


def lambda_handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    """
    Entry point for AWS Lambda. Uses awsgi to convert the event to a Flask response.

    Keep this file inside the package zipped and deployed as the Lambda function code.
    """
    try:
        logger.info("Lambda invoked. Event keys: %s", list(event.keys()) if isinstance(event, dict) else str(event))
    except Exception:
        logger.exception("Unable to log event details")

    # Optional warmup convention handling (if you use a warmup ping)
    if isinstance(event, dict):
        if event.get("source") == "serverless-plugin-warmup":
            logger.info("Warmup event received")
            return {"statusCode": 200, "body": "warmup"}

        # Quick health check shortcut (optional)
        path = event.get("path") or event.get("rawPath")
        method = event.get("httpMethod") or (event.get("requestContext", {}) or {}).get("http", {}).get("method")
        if path in ("/health", "/ping") and (method == "GET" or method is None):
            logger.info("Health check shortcut")
            return {"statusCode": 200, "body": "ok"}

    # Delegate request handling to Flask via awsgi
    return awsgi.response(app, event, context)