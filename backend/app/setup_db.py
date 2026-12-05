from pathlib import Path

import psycopg
from psycopg.rows import dict_row

from .config import Settings
from .manage import DATABASE


PART_ONE = DATABASE / "phan-1"
PART_TWO = DATABASE / "phan-2"
SUPPORT = DATABASE / "ho-tro"


def run_sql(conn, file: Path) -> list[list[dict]]:
    source = file.read_text(encoding="utf-8-sig")
    rows = []
    try:
        with conn.cursor() as cursor:
            cursor.execute(source)
            while True:
                if cursor.description:
                    rows.append(cursor.fetchall())
                if not cursor.nextset():
                    break
    except psycopg.Error as exc:
        raise SystemExit(f"{file.name} [{exc.sqlstate}] {exc.diag.message_primary}") from None
    print(f"OK {file.name}")
    return rows


def install(conn) -> None:
    with conn.transaction():
        layout = conn.execute("""
            SELECT to_regnamespace('cinema') IS NOT NULL AS has_schema,
                   to_regclass('cinema.v_luot_khuyen_mai') IS NOT NULL AS has_constraints,
                   to_regclass('cinema.phim_dinh_dang') IS NOT NULL AS needs_eerd_rename
        """).fetchone()
        if not layout["has_schema"]:
            run_sql(conn, PART_ONE / "1.1.a.Create_table.sql")
        if layout["needs_eerd_rename"]:
            run_sql(conn, PART_ONE / "1.1.a.Nang_cap_ten_EERD.sql")
        if not layout["has_constraints"]:
            run_sql(conn, PART_ONE / "1.1.b.Rang_buoc.sql")
        run_sql(conn, PART_ONE / "1.1.b.08.Check_soat_ve.sql")
        if layout["needs_eerd_rename"]:
            install_part_two(conn)
    state = conn.execute("""
        SELECT (SELECT count(*) FROM cinema.phim) AS films,
               (SELECT count(*) FROM cinema.chi_nhanh) AS branches,
               (SELECT count(*) FROM cinema.tai_khoan) AS accounts
    """).fetchone()
    if not any(state.values()):
        run_sql(conn, PART_ONE / "1.1.Du_lieu_mau.sql")
    elif not all(state.values()):
        raise SystemExit("Database đang nạp dở dữ liệu mẫu. Kiểm tra schema cinema trước khi chạy lại.")

    run_sql(conn, PART_ONE / "1.2.Chi_muc.sql")
    if not layout["needs_eerd_rename"]:
        install_part_two(conn)
    conn.execute("CREATE SCHEMA IF NOT EXISTS cinema_web")
    conn.execute("CREATE TABLE IF NOT EXISTS cinema_web.migrations (file text PRIMARY KEY)")
    for migration in sorted((DATABASE / "migrations").glob("*.sql")):
        if not conn.execute("SELECT 1 FROM cinema_web.migrations WHERE file = %s", (migration.name,)).fetchone():
            run_sql(conn, migration)
            conn.execute("INSERT INTO cinema_web.migrations (file) VALUES (%s)", (migration.name,))


def install_part_two(conn) -> None:
    with conn.transaction():
        run_sql(conn, SUPPORT / "kiem_tra_khuyen_mai.sql")
        run_sql(conn, SUPPORT / "kiem_tra_phien_ban.sql")
        for filename in ("2.1.Thu_tuc_CRUD_phim.sql", "2.2.Trigger.sql", "2.3.Thu_tuc_thong_ke.sql", "2.4.Ham.sql"):
            run_sql(conn, PART_TWO / filename)


def verify(conn) -> None:
    results = run_sql(conn, PART_ONE / "demo" / "1.1.Demo_Rang_buoc_va_du_lieu.sql")
    if results[0][0]["so_bang"] != 35 or not all(row["dat"] for row in results[5]):
        raise SystemExit("Kiểm tra schema hoặc khuyến mãi v8 chưa đạt.")
    for file in sorted(PART_ONE.glob("1.3.Truy_van*.sql")):
        run_sql(conn, file)
    for file in sorted((PART_TWO / "demo").glob("*.sql")):
        run_sql(conn, file)
    report = conn.execute("""
        CALL cinema.sp_thong_ke_doanh_thu_chi_nhanh('2026-11-01', '2026-11-30',
            0, 'HOAT_DONG', NULL, NULL, NULL, NULL)
    """).fetchone()["ket_qua"]
    print(f"Tháng 11/2026: {report['tongThu']} VND, {report['soGiaoDich']} giao dịch.")


def run_database_command(command: str) -> None:
    settings = Settings.load()
    with psycopg.connect(settings.database_url, autocommit=True, row_factory=dict_row) as conn:
        about = conn.execute("SELECT current_database() AS db, current_setting('server_version') AS version").fetchone()
        print(f"PostgreSQL {about['version']} | {about['db']}")
        conn.execute("SELECT pg_advisory_lock(hashtext('cinel09.install'))")
        if command == "install":
            install(conn)
        if command in {"install", "refresh"}:
            run_sql(conn, DATABASE / "demo" / "20_lich_ban_web.sql")
        if command == "verify":
            verify(conn)
