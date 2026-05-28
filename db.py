"""Database connection pool + audit helper for Maverick Inventory."""
import json
import os
import psycopg2
from psycopg2 import pool
from psycopg2.extras import RealDictCursor
from dotenv import load_dotenv

load_dotenv()


def _build_dsn():
    """Build a connection dict that works for both local Postgres and Supabase."""
    cfg = {
        "host":     os.getenv("DB_HOST", "localhost"),
        "port":     int(os.getenv("DB_PORT", "5432")),
        "user":     os.getenv("DB_USER", "maverick"),
        "password": os.getenv("DB_PASSWORD", "password"),
        "dbname":   os.getenv("DB_NAME", "maverick_inventory"),
    }
    sslmode = os.getenv("DB_SSLMODE")
    if sslmode:
        cfg["sslmode"] = sslmode
    return cfg


# Connection pool — 1 to 10 connections
_pool = None


def init_pool():
    """Initialise the connection pool. Safe to call multiple times."""
    global _pool
    if _pool is None:
        _pool = psycopg2.pool.SimpleConnectionPool(1, 10, **_build_dsn())
    return _pool


def get_conn():
    """Acquire a connection from the pool."""
    if _pool is None:
        init_pool()
    return _pool.getconn()


def put_conn(conn):
    """Return a connection to the pool."""
    if _pool is not None:
        _pool.putconn(conn)


def query(sql, params=None, fetch=True, commit=True):
    """
    Execute a query and return rows as a list of dicts.

    fetch=False → run without returning rows (use for INSERT/UPDATE/DELETE
    without RETURNING). With RETURNING, keep fetch=True.
    """
    conn = get_conn()
    try:
        with conn.cursor(cursor_factory=RealDictCursor) as cur:
            cur.execute(sql, params or ())
            rows = []
            if fetch and cur.description is not None:
                rows = [dict(r) for r in cur.fetchall()]
        if commit:
            conn.commit()
        return rows
    except Exception:
        conn.rollback()
        raise
    finally:
        put_conn(conn)


def log_audit(action, entity, entity_id, user_id, details=None):
    """Best-effort audit log write. Never raises."""
    try:
        query(
            """INSERT INTO audit_logs (action, entity, entity_id, user_id, details)
               VALUES (%s, %s, %s, %s, %s)""",
            (action, entity, entity_id, user_id, json.dumps(details or {})),
            fetch=False,
        )
    except Exception as e:
        print(f"[audit-log error] {e}")


def healthcheck():
    """Quick connectivity test — returns (ok, message)."""
    try:
        rows = query("SELECT version() AS v")
        return True, rows[0]["v"] if rows else "ok"
    except Exception as e:
        return False, str(e)
