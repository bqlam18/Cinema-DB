from contextlib import asynccontextmanager
from pathlib import Path

from fastapi import FastAPI, Request
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles

from . import admin, auth, catalog, orders
from .config import FRONTEND, Settings
from .db import database, make_pool
from .errors import ApiError, add_error_handlers


def create_app(settings: Settings | None = None, frontend: Path = FRONTEND) -> FastAPI:
    @asynccontextmanager
    async def lifespan(app: FastAPI):
        app.state.settings = settings or Settings.load()
        pool = make_pool(app.state.settings.database_url)
        app.state.pool = pool
        try:
            pool.open(wait=True, timeout=10)
            yield
        finally:
            pool.close()

    app = FastAPI(title="CineL09 API", version="1.0.0", lifespan=lifespan,
                  docs_url="/api/docs", redoc_url=None, openapi_url="/api/openapi.json")
    add_error_handlers(app)

    @app.middleware("http")
    async def protect_sessions(request: Request, call_next):
        api = request.url.path.startswith("/api/v1/")
        origin = request.headers.get("origin")
        if api and request.method not in {"GET", "HEAD", "OPTIONS"} and origin and origin not in request.app.state.settings.origins:
            return ApiError(403, "ORIGIN_NOT_ALLOWED", "Nguồn gửi yêu cầu không được phép.").response()
        response = await call_next(request)
        if api:
            response.headers["Cache-Control"] = "no-store"
        return response

    @app.get("/api/v1/health", tags=["Kết nối"])
    def health(request: Request):
        with database(request).connection() as conn:
            state = conn.execute("""
                SELECT to_regclass('cinema.phim') IS NOT NULL AND to_regclass('cinema_web.phien') IS NOT NULL AS ready,
                       current_setting('server_version') AS version
            """).fetchone()
            if not state["ready"]:
                raise ApiError(503, "DB_SETUP_REQUIRED", "Database chưa được cài đầy đủ.")
            return {"status": "ok", "postgres": state["version"]}

    for router in (auth.router, catalog.router, admin.router, orders.router):
        app.include_router(router, prefix="/api/v1")

    if (frontend / "index.html").is_file():
        app.mount("/assets", StaticFiles(directory=frontend / "assets"), name="assets")
        app.mount("/images", StaticFiles(directory=frontend / "images"), name="images")

        @app.get("/favicon.png", include_in_schema=False)
        def favicon():
            return FileResponse(frontend / "favicon.png")

        @app.get("/{path:path}", include_in_schema=False)
        def frontend_route(path: str):
            if path == "api" or path.startswith("api/"):
                raise ApiError(404, "HTTP_404", "Không tìm thấy đường dẫn API.")
            return FileResponse(frontend / "index.html", headers={"Cache-Control": "no-cache"})

    return app


app = create_app()
