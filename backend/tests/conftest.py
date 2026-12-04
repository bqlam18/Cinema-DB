import secrets
from dataclasses import replace

import psycopg
import pytest
from fastapi.testclient import TestClient
from psycopg import sql
from psycopg.conninfo import make_conninfo
from psycopg.rows import dict_row

from app.config import Settings
from app.main import create_app
from app.manage import DATABASE
from app.setup_db import install, run_sql


@pytest.fixture(scope="session")
def settings():
    local = Settings.load()
    name = "cinel09_test_" + secrets.token_hex(6)
    test = replace(local, database_url=make_conninfo(local.database_url, dbname=name),
                   admin_password=secrets.token_urlsafe(20))
    with psycopg.connect(local.database_url, autocommit=True) as maintenance:
        maintenance.execute(sql.SQL("CREATE DATABASE {}").format(sql.Identifier(name)))
        try:
            with psycopg.connect(test.database_url, autocommit=True, row_factory=dict_row) as conn:
                install(conn)
                run_sql(conn, DATABASE / "demo" / "20_lich_ban_web.sql")
            yield test
        finally:
            maintenance.execute(sql.SQL("DROP DATABASE {} WITH (FORCE)").format(sql.Identifier(name)))


@pytest.fixture
def client(settings, tmp_path):
    with TestClient(create_app(settings, frontend=tmp_path), base_url="http://127.0.0.1:8000") as api:
        yield api


@pytest.fixture
def admin_client(client, settings):
    assert client.post("/api/v1/auth/admin/login", json={"password": settings.admin_password}).status_code == 200
    return client
