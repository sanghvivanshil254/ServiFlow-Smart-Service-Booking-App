from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.errors import register_exception_handlers
from app.db.indexes import ensure_indexes
from app.db.mongo import close_client, get_database
from app.routers import admin, auth, bookings, services


@asynccontextmanager
async def lifespan(_: FastAPI):
    db = get_database()
    await ensure_indexes(db)
    yield
    await close_client()


app = FastAPI(
    title="ServiFlow API",
    description="Smart Service Booking REST API built with FastAPI and MongoDB.",
    version="1.0.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

register_exception_handlers(app)

app.include_router(auth.router)
app.include_router(services.router)
app.include_router(bookings.router)
app.include_router(admin.router)


@app.get("/api/health", tags=["Health"])
async def health_check() -> dict[str, str]:
    db = get_database()
    await db.command("ping")
    return {"status": "ok"}
