"""
llm_service.py — Standalone LLM chain builder.
This module provides utility functions to construct LLM instances
independently of the RAG pipeline, useful for testing or alternative flows.
"""
import os
from langchain_openai import ChatOpenAI


def get_llm(temperature: float = 0.3, max_tokens: int = 300) -> ChatOpenAI:
    """
    Returns a configured ChatOpenAI instance.

    Args:
        temperature: Controls response creativity (0.0–1.0).
        max_tokens: Maximum tokens in the response.

    Returns:
        A ChatOpenAI LLM instance.
    """
    return ChatOpenAI(
        model="gpt-4o-mini",
        temperature=temperature,
        max_tokens=max_tokens,
        openai_api_key=os.getenv("OPENAI_API_KEY"),
    )
