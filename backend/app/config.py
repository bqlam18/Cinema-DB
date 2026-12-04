import os
from dataclasses import dataclass
from pathlib import Path

from dotenv import dotenv_values


BACKEND = Path(__file__).resolve().parents[1]
FRONTEND = BACKEND.parent / "frontend" / "dist-api"
LOCAL_ORIGINS = (
    "http://127.0.0.1:8000", "http://127.0.0.1:5173",
    "http://localhost:8000", "http://localhost:5173",
)


@dataclass(frozen=True)
class Settings:
    database_url: str
    admin_password: str
    origins: tuple[str, ...] = LOCAL_ORIGINS
    secure_cookie: bool = False

    @classmethod
    def load(cls) -> "Settings":
        env = {**dotenv_values(BACKEND / ".env"), **os.environ}
        db = env.get("DATABASE_URL")
        password = env.get("CINEMA_ADMIN_PASSWORD")
        if not db or not password:
            raise RuntimeError("Cấu hình DATABASE_URL và CINEMA_ADMIN_PASSWORD trong backend/.env.")
        origins = env.get("CINEMA_ORIGINS") or ",".join(LOCAL_ORIGINS)
        return cls(db, password, tuple(o.strip() for o in origins.split(",") if o.strip()),
                   env.get("CINEMA_SECURE_COOKIE", "false").lower() == "true")
