"""
llm_service.py — Standalone LLM chain builder.
This module provides utility functions to construct LLM instances
independently of the RAG pipeline, useful for testing or alternative flows.
"""
import os
from langchain_groq import ChatGroq


def get_llm(temperature: float = 0.3, max_tokens: int = 300) -> ChatGroq:
    """
    Retourne une instance configurée de ChatGroq.
    """
    return ChatGroq(
        model="llama-3.3-70b-versatile",  # Modèle gratuit ultra-performant et rapide
        temperature=temperature,
        max_tokens=max_tokens,
        groq_api_key=os.getenv("GROQ_API_KEY"),
    )
