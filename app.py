"""Maverick Inventory — Flask API entry point."""
import os
from datetime import datetime

from dotenv import load_dotenv
from flask import Flask, jsonify, request
from flask_cors import CORS

load_dotenv()

import db
from routes.auth_routes import bp as auth_bp
from routes.inventory_routes import bp as inventory_bp
from routes.distribution_routes import bp as distribution_bp
from routes.audit_routes import bp as audit_bp
from routes.ai_routes import bp as ai_bp


def create_app():
    app = Flask(__name__)
    CORS(app)
    app.config["MAX_CONTENT_LENGTH"] = 10 * 1024 * 1024  # 10 MB max upload

    # Initialise the DB pool eagerly so we fail fast on misconfig
    try:
        db.init_pool()
        ok, msg = db.healthcheck()
        if ok:
            print(f"✓ Database connected: {msg[:80]}")
        else:
            print(f"✗ Database connection failed: {msg}")
    except Exception as e:
        print(f"✗ Could not initialise DB pool: {e}")

    @app.before_request
    def log_request():
        print(f"{datetime.utcnow().isoformat()}  {request.method} {request.path}")

    @app.get("/")
    def root():
        return jsonify({
            "name": "Maverick Inventory API",
            "version": "1.0.0",
            "framework": "Flask (Python)",
            "status": "running",
            "endpoints": [
                "/api/auth",
                "/api/inventory",
                "/api/distributions",
                "/api/audit",
                "/api/ai",
            ],
        })

    @app.get("/api/health")
    def health():
        ok, msg = db.healthcheck()
        return jsonify({"db_ok": ok, "info": msg}), (200 if ok else 503)

    app.register_blueprint(auth_bp)
    app.register_blueprint(inventory_bp)
    app.register_blueprint(distribution_bp)
    app.register_blueprint(audit_bp)
    app.register_blueprint(ai_bp)

    @app.errorhandler(404)
    def not_found(_):
        return jsonify({"error": f"Route {request.path} not found"}), 404

    @app.errorhandler(500)
    def server_error(e):
        return jsonify({"error": "Internal server error"}), 500

    return app


app = create_app()


if __name__ == "__main__":
    port = int(os.getenv("PORT", "5000"))
    print(f"🚀  Maverick Inventory API listening on http://localhost:{port}")
    app.run(host="0.0.0.0", port=port, debug=True, use_reloader=False)
