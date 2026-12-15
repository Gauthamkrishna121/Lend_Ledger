from fastapi import FastAPI

app = FastAPI(
    title="LendLedger API",
    version="0.1.0",
    description="Backend API for LendLedger money lending management.",
)


@app.get("/health", tags=["system"])
def health_check() -> dict[str, str]:
    """Basic health check endpoint."""
    return {"status": "ok"}
