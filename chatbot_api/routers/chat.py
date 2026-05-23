from fastapi import APIRouter, HTTPException
from models.schemas import ChatRequest, ChatResponse
from services.firebase_service import get_user_expenses
from services.rag_service import expenses_to_documents, build_vectorstore, build_rag_chain

router = APIRouter()


@router.post("/", response_model=ChatResponse)
async def chat(request: ChatRequest) -> ChatResponse:
    """
    Main chat endpoint. Accepts a user message plus conversation history,
    fetches the user's Firestore expenses, builds a FAISS RAG pipeline,
    and returns a personalized FinBot response.

    Args:
        request: ChatRequest with user_id, message, and conversation_history.

    Returns:
        ChatResponse with the assistant's answer.

    Raises:
        HTTPException 500: If any step in the pipeline fails.
    """
    try:
        # Step 1: Fetch user's expenses from Firestore
        expenses = get_user_expenses(request.user_id)

        # Handle the case where the user has no expenses yet
        if not expenses:
            return ChatResponse(
                answer=(
                    "I don't see any expenses yet. Start logging your spending "
                    "and I'll give you real insights! 📊"
                )
            )

        # Step 2: Convert expenses to LangChain Documents
        documents = expenses_to_documents(expenses)

        # Step 3: Build FAISS vector store (in-memory, per request)
        vectorstore = build_vectorstore(documents)

        # Step 4: Build the RAG chain with conversation history
        chain = build_rag_chain(vectorstore, request.conversation_history)

        # Step 5: Run the chain with the user's question
        result = chain.invoke({"question": request.message})
        answer = result.get("answer", "I couldn't generate a response. Please try again.")

        return ChatResponse(answer=answer)

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e)) from e
