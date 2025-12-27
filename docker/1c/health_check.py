# docker/1c/health_check.py
from flask import Flask, Response
import socket
import os

app = Flask(__name__)

PORT = int(os.getenv("SRV1CV8_PORT", "1540"))

def port_open(host, port):
    try:
        with socket.create_connection((host, port), timeout=2):
            return True
    except Exception:
        return False

@app.route("/ping")
def ping():
    ok = port_open("127.0.0.1", PORT)
    return Response("OK\n", status=200) if ok else Response("NOT OK\n", status=500)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)

