from flask import Flask, jsonify, request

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