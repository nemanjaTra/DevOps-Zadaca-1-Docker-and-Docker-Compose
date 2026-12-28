"""Мала веб апликација што брои посети и го чува бројот во PostgreSQL."""
import os
import socket

import psycopg
from flask import Flask, render_template

app = Flask(__name__)


def connect():
    # Адресата и лозинката доаѓаат од околината (compose.yaml), не се во кодот.
    return psycopg.connect(
        host=os.environ["DB_HOST"],
        dbname=os.environ["DB_NAME"],
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"],
        connect_timeout=2,
    )


@app.get("/")
def index():
    # Зголемување и читање во една наредба: две истовремени посети не се губат.
    with connect() as conn:
        row = conn.execute(
            "UPDATE visits SET total = total + 1 RETURNING total"
        ).fetchone()
    return render_template("index.html", visits=row[0], host=socket.gethostname())


@app.get("/health")
def health():
    """Ја користи HEALTHCHECK. Не ја зголемува бројката."""
    with connect() as conn:
        conn.execute("SELECT 1")
    return {"status": "ok"}


@app.errorhandler(psycopg.OperationalError)
def database_error(error):
    app.logger.error("PostgreSQL: %s", error)
    return {"status": "error", "message": "Базата не е достапна"}, 503
