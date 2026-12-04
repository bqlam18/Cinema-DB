import secrets
from decimal import Decimal

from fastapi import Request
from psycopg import Connection
from psycopg.rows import dict_row
from psycopg_pool import ConnectionPool


def make_pool(database_url: str) -> ConnectionPool:
    return ConnectionPool(database_url, min_size=1, max_size=8, timeout=5, open=False,
                          kwargs={"row_factory": dict_row, "connect_timeout": 5})


def database(request: Request) -> ConnectionPool:
    return request.app.state.pool


def db_time(conn: Connection):
    return conn.execute("SELECT clock_timestamp() AS now").fetchone()["now"]


def new_id(prefix: str) -> str:
    return prefix + secrets.token_hex(8).upper()


def money(amount: Decimal | int) -> str:
    return f"{amount:.2f}"


def page(items: list, total: int | None = None) -> dict:
    return {"items": items, "total": len(items) if total is None else total}
