import os
from pathlib import Path
from langchain.docstore.document import Document
from langchain_community.vectorstores import FAISS
from langchain_groq import ChatGroq
from langchain_community.embeddings import HuggingFaceEmbeddings
from langchain.chains import ConversationalRetrievalChain
from langchain.memory import ConversationBufferWindowMemory
from langchain.prompts import SystemMessagePromptTemplate, ChatPromptTemplate, HumanMessagePromptTemplate

# ── System Prompt ──────────────────────────────────────────────────────────
_SYSTEM_PROMPT_PATH = Path(__file__).parent.parent / "prompts" / "system_prompt.txt"

def _load_system_prompt() -> str:
    """Loads the FinBot persona from the system_prompt.txt file."""
    try:
        return _SYSTEM_PROMPT_PATH.read_text(encoding="utf-8")
    except FileNotFoundError:
        # Fallback inline prompt if file is missing
        return (
            "You are FinBot, a concise and wise personal finance advisor. "
            "Use the provided expense context to give short, actionable insights."
        )


# ── Step 1: Convert expenses to LangChain Documents ───────────────────────

def expenses_to_documents(expenses: list[dict]) -> list[Document]:
    """
    Convert raw Firestore expense dicts into LangChain Documents.
    Each document represents one expense as a human-readable sentence,
    making it embeddable and retrievable by the RAG pipeline.

    Args:
        expenses: List of expense dicts from Firestore.

    Returns:
        List of LangChain Document objects.
    """
    docs: list[Document] = []
    for e in expenses:
        # Handle Firestore Timestamp or plain datetime
        date_val = e.get("date")
        if hasattr(date_val, "strftime"):
            date_str = date_val.strftime("%B %d, %Y")
        else:
            date_str = str(date_val)

        text = (
            f"On {date_str}, the user spent {e.get('amount', 0)} "
            f"{e.get('currency', 'MAD')} on {e.get('categoryId', 'other')} "
            f"— titled '{e.get('title', 'Untitled')}'. "
            f"Note: {e.get('note', 'none')}. "
            f"Recurring: {e.get('isRecurring', False)}."
        )
        docs.append(Document(
            page_content=text,
            metadata={
                "category": e.get("categoryId", "other"),
                "amount": e.get("amount", 0),
                "date": date_str,
                "id": e.get("id", ""),
            },
        ))
    return docs


# ── Step 2: Build FAISS Vector Store ──────────────────────────────────────

def build_vectorstore(documents: list[Document]) -> FAISS:
    """
    Embed all expense documents and store them in an in-memory FAISS index.
    Uses Hugging Face's all-MiniLM-L6-v2 model for free, local embeddings.

    Args:
        documents: LangChain Documents to embed.

    Returns:
        An in-memory FAISS vector store.

    Raises:
        Exception: If embedding or indexing fails.
    """
    embeddings = HuggingFaceEmbeddings(
        model_name="all-MiniLM-L6-v2"
    )
    return FAISS.from_documents(documents, embeddings)


# ── Step 3: Build the RAG Chain ────────────────────────────────────────────

def build_rag_chain(
    vectorstore: FAISS,
    conversation_history: list,  # list of ChatMessage Pydantic models
) -> ConversationalRetrievalChain:
    """
    Assembles the full RAG pipeline:
    - LLM: llama-3.3-70b-specdec (concise, 300 token max)
    - Retriever: top-5 most relevant expense docs
    - Memory: last 5 turns of conversation
    - System prompt: FinBot persona

    Args:
        vectorstore: The FAISS index containing the user's expenses.
        conversation_history: Previous messages to inject into memory.

    Returns:
        A ConversationalRetrievalChain ready to invoke.
    """
    # LLM — temperature 0.3 for factual + slightly witty responses
    llm = ChatGroq(
        model="llama-3.3-70b-versatile",
        temperature=0.3,
        max_tokens=300,
        groq_api_key=os.getenv("GROQ_API_KEY"),
    )

    # Retriever — fetch top 5 most relevant expense documents
    retriever = vectorstore.as_retriever(search_kwargs={"k": 5})

    # Sliding window memory (last 5 turns)
    memory = ConversationBufferWindowMemory(
        memory_key="chat_history",
        return_messages=True,
        k=5,
    )

    # Inject existing conversation history into memory
    for msg in conversation_history:
        if msg.role == "user":
            memory.chat_memory.add_user_message(msg.content)
        else:
            memory.chat_memory.add_ai_message(msg.content)

    # Load system prompt
    system_prompt_text = _load_system_prompt()

    # Build chain with custom system prompt injected as a condense question prompt
    chain = ConversationalRetrievalChain.from_llm(
        llm=llm,
        retriever=retriever,
        memory=memory,
        verbose=False,
        combine_docs_chain_kwargs={
            "prompt": _build_qa_prompt(system_prompt_text),
        },
    )

    return chain


def _build_qa_prompt(system_prompt: str) -> ChatPromptTemplate:
    """
    Creates the ChatPromptTemplate that injects the system prompt and
    the retrieved expense context before the user's question.
    """
    messages = [
        SystemMessagePromptTemplate.from_template(system_prompt),
        HumanMessagePromptTemplate.from_template(
            "Context (user's expense data):\n{context}\n\nQuestion: {question}"
        ),
    ]
    return ChatPromptTemplate.from_messages(messages)
