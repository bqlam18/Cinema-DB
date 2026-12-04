import argparse
import secrets
import sys
from pathlib import Path


BACKEND = Path(__file__).resolve().parents[1]
DATABASE = BACKEND.parent / "database"


def create_env() -> None:
    password = secrets.token_urlsafe(24)
    admin = secrets.token_urlsafe(15)
    try:
        with (BACKEND / ".env").open("x", encoding="utf-8") as settings:
            settings.write(
                f"DATABASE_URL=postgresql://cinel09:{password}@127.0.0.1:55432/cinel09_demo\n"
                f"CINEMA_DB_PASSWORD={password}\n"
                f"CINEMA_ADMIN_PASSWORD={admin}\n"
                "CINEMA_ORIGINS=http://127.0.0.1:8000,http://127.0.0.1:5173,"
                "http://localhost:8000,http://localhost:5173\n"
                "CINEMA_SECURE_COOKIE=false\n"
            )
    except FileExistsError:
        print("Đã có cấu hình cục bộ trong backend/.env.")
    else:
        print("Đã tạo cấu hình cục bộ trong backend/.env.")


def main() -> None:
    if sys.stdout.encoding != "utf-8" and hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description="Cài và kiểm tra database CineL09")
    parser.add_argument("command", choices=["env", "install", "refresh", "verify"])
    command = parser.parse_args().command
    if command == "env":
        create_env()
    else:
        from .setup_db import run_database_command

        run_database_command(command)


if __name__ == "__main__":
    main()
