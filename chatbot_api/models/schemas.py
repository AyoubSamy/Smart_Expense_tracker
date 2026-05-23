from pydantic import BaseModel
from typing import Optional


class ChatMessage(BaseModel):
    """A single message in the conversation history."""
    role: str   # "user" or "assistant"
    content: str


class ChatRequest(BaseModel):
    """Request body for the /chat endpoint."""
    user_id: str
    message: str
    conversation_history: list[ChatMessage] = []


class ChatResponse(BaseModel):
    """Response body returned by the /chat endpoint."""
    answer: str
    session_id: Optional[str] = None
