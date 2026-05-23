import os
import firebase_admin
from firebase_admin import credentials, firestore

# ── Firebase Admin SDK Initialization ─────────────────────────────────────
# Initializes the Admin SDK once (idempotent across module reloads).
if not firebase_admin._apps:
    service_account_path = os.getenv("FIREBASE_SERVICE_ACCOUNT_PATH", "./firebase-service-account.json")
    cred = credentials.Certificate(service_account_path)
    firebase_admin.initialize_app(cred)

# Firestore client — reused across all requests
db = firestore.client()


def get_user_expenses(user_id: str) -> list[dict]:
    """
    Fetch all expense documents for a given user from Firestore.

    Args:
        user_id: The Firebase Auth UID of the user.

    Returns:
        A list of expense dicts, each with Firestore field values
        plus an 'id' key containing the document ID.

    Raises:
        Exception: If the Firestore query fails.
    """
    try:
        docs = (
            db.collection("users")
            .document(user_id)
            .collection("expenses")
            .stream()
        )
        return [doc.to_dict() | {"id": doc.id} for doc in docs]
    except Exception as e:
        raise Exception(f"Failed to fetch expenses for user {user_id}: {e}") from e
