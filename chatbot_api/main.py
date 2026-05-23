from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from dotenv import load_dotenv
load_dotenv()

from routers import chat

# ── App Initialization ─────────────────────────────────────────────────────

app = FastAPI(
    title="FinBot RAG API",
    description="AI-powered personal finance advisor using RAG over Firestore expense data.",
    version="1.0.0",
)

# ── CORS Middleware ────────────────────────────────────────────────────────
# Allow all origins in development. Restrict to your Flutter app's domain in production.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Routers ────────────────────────────────────────────────────────────────
app.include_router(chat.router, prefix="/chat", tags=["chat"])


# ── Health Check ───────────────────────────────────────────────────────────
@app.get("/health", tags=["health"])
def health_check() -> dict:
    """Returns API health status. Used by the Flutter app to check connectivity."""
    return {"status": "ok", "service": "FinBot RAG API"}
