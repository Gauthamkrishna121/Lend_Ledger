from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.api import auth, local_ledger, sync
from app.core.database import init_db

app = FastAPI(
    title="LendLedger API",
    version="0.1.0",
    description="Backend API for LendLedger money lending management.",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

init_db()

app.include_router(auth.router, prefix="/api/auth", tags=["auth"])
app.include_router(sync.router, prefix="/api/sync", tags=["sync"])
app.include_router(local_ledger.router, prefix="/api", tags=["local-ledger"])


@app.get("/health", tags=["system"])
def health_check() -> dict[str, str]:
    """Basic health check endpoint."""
    return {"status": "ok"}
