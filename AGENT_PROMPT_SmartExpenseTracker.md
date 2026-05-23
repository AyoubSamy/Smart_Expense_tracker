# 🤖 AGENT PROMPT — Smart Expense Tracker
> **Read this file entirely before writing a single line of code.**  
> This document is your contract. Every section is mandatory.

---

## 📋 TABLE OF CONTENTS

1. [Project Overview](#1-project-overview)
2. [Tech Stack](#2-tech-stack)
3. [Repository Structure](#3-repository-structure)
4. [Progress Tracking (MANDATORY)](#4-progress-tracking-mandatory)
5. [Module 1 — Flutter Mobile App](#5-module-1--flutter-mobile-app)
6. [Module 2 — Firebase Backend](#6-module-2--firebase-backend)
7. [Module 3 — Python RAG Chatbot API](#7-module-3--python-rag-chatbot-api)
8. [Module 4 — PDF Export](#8-module-4--pdf-export)
9. [Module 5 — Push Notifications](#9-module-5--push-notifications)
10. [Feature Checklist](#10-feature-checklist)
11. [Constraints & Rules](#11-constraints--rules)

---

## 1. PROJECT OVERVIEW

You are building **Smart Expense Tracker** — a mobile application for intelligent personal finance management.

### What it does
- Lets users log daily expenses with categories, amounts, dates, and notes.
- Visualizes spending patterns with interactive charts and statistics.
- Categorizes expenses automatically (and allows manual override).
- Exports a full expense report as a PDF.
- Includes a **RAG-powered AI chatbot** (wise financial advisor persona) that reads the user's real expense data and gives short, sharp, personalized insights.
- Supports **Google Sign-In**, **dark mode**, and **push notifications**.

### Intended audience
University students / young adults managing personal budgets.

### Tone of the app
Modern, clean, slightly premium. Think "Revolut meets a personal finance coach."

---

## 2. TECH STACK

| Layer | Technology | Notes |
|---|---|---|
| Mobile App | **Flutter** (Dart) | Min SDK Android 21 / iOS 13 |
| Backend / DB | **Firebase** | Auth, Firestore, Storage, FCM |
| Authentication | **Google Sign-In** via Firebase Auth | Also allow email/password as fallback |
| Chatbot API | **Python 3.11+**, FastAPI, LangChain | REST endpoint consumed by Flutter |
| Chatbot LLM | **OpenAI GPT-4o-mini** (or Gemini 1.5 Flash as free alternative) | Configurable via `.env` |
| Vector Store | **FAISS** (local, in-process) | Rebuilt on each chat session from user data |
| PDF Export | **pdf** Flutter package | Generated on-device |
| Charts | **fl_chart** Flutter package | |
| State Management | **Riverpod** | |
| HTTP Client (Flutter) | **dio** | |
| Notifications | **firebase_messaging** + **flutter_local_notifications** | |

---

## 3. REPOSITORY STRUCTURE

Create this exact folder structure at the root of the project:

```
smart_expense_tracker/
├── AVANCEMENT.md                  ← YOUR PROGRESS LOG (see Section 4)
├── README.md                      ← Project overview for humans
├── flutter_app/                   ← Flutter mobile application
│   ├── android/
│   ├── ios/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app.dart               ← MaterialApp, theme, router
│   │   ├── core/
│   │   │   ├── theme/
│   │   │   │   ├── app_theme.dart      ← Light + dark themes
│   │   │   │   └── app_colors.dart
│   │   │   ├── constants/
│   │   │   │   └── app_constants.dart
│   │   │   └── utils/
│   │   │       ├── currency_formatter.dart
│   │   │       └── date_helpers.dart
│   │   ├── models/
│   │   │   ├── expense.dart
│   │   │   ├── category.dart
│   │   │   └── user_profile.dart
│   │   ├── services/
│   │   │   ├── auth_service.dart
│   │   │   ├── expense_service.dart
│   │   │   ├── notification_service.dart
│   │   │   └── chatbot_service.dart   ← calls FastAPI
│   │   ├── providers/
│   │   │   ├── auth_provider.dart
│   │   │   ├── expense_provider.dart
│   │   │   ├── theme_provider.dart
│   │   │   └── chatbot_provider.dart
│   │   ├── screens/
│   │   │   ├── splash/
│   │   │   │   └── splash_screen.dart
│   │   │   ├── auth/
│   │   │   │   ├── login_screen.dart
│   │   │   │   └── register_screen.dart
│   │   │   ├── home/
│   │   │   │   └── home_screen.dart
│   │   │   ├── dashboard/
│   │   │   │   └── dashboard_screen.dart
│   │   │   ├── expenses/
│   │   │   │   ├── expense_list_screen.dart
│   │   │   │   ├── add_expense_screen.dart
│   │   │   │   └── expense_detail_screen.dart
│   │   │   ├── stats/
│   │   │   │   └── stats_screen.dart
│   │   │   ├── chatbot/
│   │   │   │   └── chatbot_screen.dart
│   │   │   ├── settings/
│   │   │   │   └── settings_screen.dart
│   │   │   └── pdf/
│   │   │       └── pdf_preview_screen.dart
│   │   └── widgets/
│   │       ├── expense_card.dart
│   │       ├── category_chip.dart
│   │       ├── budget_progress_bar.dart
│   │       ├── chat_bubble.dart
│   │       └── stat_card.dart
│   ├── pubspec.yaml
│   └── google-services.json       ← from Firebase console (gitignored)
│
├── chatbot_api/                   ← Python FastAPI + LangChain RAG
│   ├── main.py                    ← FastAPI app entry point
│   ├── routers/
│   │   └── chat.py                ← /chat endpoint
│   ├── services/
│   │   ├── rag_service.py         ← RAG pipeline: embed + retrieve + generate
│   │   ├── firebase_service.py    ← reads user expenses from Firestore
│   │   └── llm_service.py         ← LLM chain setup
│   ├── models/
│   │   └── schemas.py             ← Pydantic request/response models
│   ├── prompts/
│   │   └── system_prompt.txt      ← The chatbot's persona & instructions
│   ├── requirements.txt
│   ├── .env.example
│   └── Dockerfile
│
└── firebase/
    └── firestore.rules             ← Firestore security rules
```

---

## 4. PROGRESS TRACKING (MANDATORY)

**This is non-negotiable.**

At the root of the project, create a file called `AVANCEMENT.md`.  
Every time you complete a feature, a screen, a service, or any meaningful unit of work, **immediately append a line** to `AVANCEMENT.md` before moving on.

### Format of AVANCEMENT.md

```markdown
# 📊 AVANCEMENT — Smart Expense Tracker

## ✅ Completed Features

| # | Feature | Module | Date/Session | Notes |
|---|---------|--------|-------------|-------|
| 1 | Project scaffolding & folder structure | All | Session 1 | — |
| 2 | Firebase project setup + google-services.json | Firebase | Session 1 | — |
| ... | ... | ... | ... | ... |

## 🔄 In Progress
- [ ] Currently working on: [DESCRIBE WHAT YOU WERE DOING WHEN YOU STOPPED]

## ⏭️ Next Steps
- [ ] [Next feature to implement]
- [ ] [Feature after that]

## ⚠️ Known Issues / Blockers
- None yet
```

**If you stop mid-session due to token limits:**
- Update the "In Progress" section with EXACTLY what you were implementing.
- Update "Next Steps" so the next session can resume without losing context.

---

## 5. MODULE 1 — FLUTTER MOBILE APP

### 5.1 App Entry & Navigation

- `main.dart` initializes Firebase, sets up Riverpod `ProviderScope`, and runs `App`.
- `app.dart` defines `MaterialApp.router` with **GoRouter**.
- Routes:
  - `/splash` → `SplashScreen` (checks auth state, redirects)
  - `/login` → `LoginScreen`
  - `/register` → `RegisterScreen`
  - `/home` → `HomeScreen` (bottom nav shell)
    - `/home/dashboard` → `DashboardScreen` (default tab)
    - `/home/expenses` → `ExpenseListScreen`
    - `/home/stats` → `StatsScreen`
    - `/home/chat` → `ChatbotScreen`
    - `/home/settings` → `SettingsScreen`
  - `/add-expense` → `AddExpenseScreen` (modal/full screen)
  - `/expense/:id` → `ExpenseDetailScreen`

### 5.2 Theming — Light & Dark Mode

Define both themes in `app_theme.dart`.

**Light Theme seed color:** `#6C63FF` (purple — modern fintech feel)  
**Dark Theme:** True dark `#0F0F1A` background, not grey.

```dart
// In app_theme.dart
class AppTheme {
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF6C63FF),
      brightness: Brightness.light,
    ),
    // ... card theme, appbar theme, etc.
  );

  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF6C63FF),
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: const Color(0xFF0F0F1A),
    // ...
  );
}
```

Dark mode toggle is stored in **SharedPreferences** and exposed via `ThemeProvider` (Riverpod). The setting is also synced to Firestore under the user document so it persists across devices.

### 5.3 Expense Data Model

```dart
// models/expense.dart
class Expense {
  final String id;           // Firestore document ID
  final String userId;
  final double amount;
  final String currency;     // default: 'MAD' (Moroccan Dirham — adapt as needed)
  final String categoryId;
  final String title;
  final String? note;
  final DateTime date;
  final DateTime createdAt;
  final bool isRecurring;    // e.g. monthly rent
  final String? receiptUrl;  // Firebase Storage URL (optional photo)
}
```

### 5.4 Expense Categories

Predefined categories with icons and colors. Store in Firestore under a `categories` collection (seeded at first login).

| ID | Name (EN) | Icon | Color |
|---|---|---|---|
| food | Food & Drinks | 🍔 | `#FF6B6B` |
| transport | Transport | 🚗 | `#4ECDC4` |
| housing | Housing | 🏠 | `#45B7D1` |
| health | Health | 💊 | `#96CEB4` |
| entertainment | Entertainment | 🎬 | `#FFEAA7` |
| shopping | Shopping | 🛍️ | `#DDA0DD` |
| education | Education | 📚 | `#98D8C8` |
| savings | Savings | 💰 | `#F7DC6F` |
| other | Other | 📦 | `#BDC3C7` |

### 5.5 Dashboard Screen

The first screen after login. Contains:

1. **Header**: "Hello, [FirstName] 👋" + current date
2. **Monthly Budget Card**: Large card showing total spent this month vs. optional budget limit. Circular progress indicator showing % used. Color turns red if > 90%.
3. **Quick Stats Row**: 3 mini cards — "This Week", "This Month", "Top Category"
4. **Recent Expenses**: Last 5 expenses as `ExpenseCard` widgets. "See all" button.
5. **FAB** (Floating Action Button): `+` to add a new expense. Use a `SpeedDial` FAB that expands to "Add expense" and "Scan receipt" (receipt scan = upload photo to Firebase Storage, OCR is a stretch goal — for now just attach the photo).

### 5.6 Expense List Screen

- Grouped by date (today, yesterday, [date]).
- Search bar at the top (filters by title or category).
- Filter chips: All | Food | Transport | etc.
- Swipe left to delete (with undo snackbar).
- Pull to refresh.

### 5.7 Add Expense Screen

Form fields:
- **Amount** (numeric keyboard, large font)
- **Category** (horizontal scrollable chip selector)
- **Title** (text field, autocomplete from past titles)
- **Date** (date picker, defaults to today)
- **Note** (optional multiline)
- **Recurring toggle** (is this a monthly expense?)
- **Receipt photo** (optional — camera or gallery)

Validation: amount > 0, title not empty, category selected.

On save: write to Firestore, trigger a local notification "Expense logged: [title] — [amount]".

### 5.8 Stats Screen

Four chart sections using `fl_chart`:

1. **Bar Chart** — Daily spending for the current month (30 bars).
2. **Pie Chart** — Spending by category this month.
3. **Line Chart** — Monthly totals for the last 6 months.
4. **Top Expenses Table** — Top 5 biggest single expenses ever.

Add a **month selector** at the top so the user can browse historical months.

All charts must be animated and respect the current theme colors.

### 5.9 Chatbot Screen

See [Section 7](#7-module-3--python-rag-chatbot-api) for the API.

Flutter UI:
- Chat bubble list (scrollable, auto-scrolls to bottom on new message).
- Text input at the bottom + send button.
- A greeting message on first open: *"Hi! I'm FinBot 🤖 — your personal finance advisor. Ask me anything about your spending."*
- Show a typing indicator (animated dots) while waiting for the API response.
- Suggested quick prompts as chips above the input: "Where do I spend most?", "Am I saving enough?", "Tips to reduce food costs"
- API URL is configurable in `app_constants.dart` (e.g. `http://10.0.2.2:8000` for Android emulator).

### 5.10 Settings Screen

- **Account section**: Avatar, display name, email, "Sign Out" button.
- **Preferences section**:
  - Dark mode toggle
  - Currency selector (MAD / EUR / USD)
  - Monthly budget limit (numeric input)
  - Notification toggle
- **Data section**:
  - "Export PDF Report" button → navigates to PDF preview
  - "Clear all expenses" (with confirmation dialog)
- **About section**: App version, "Powered by Claude" note.

---

## 6. MODULE 2 — FIREBASE BACKEND

### 6.1 Firebase Services to Enable

- **Authentication** — Google Sign-In + Email/Password
- **Cloud Firestore** — main database
- **Firebase Storage** — receipt photos
- **Firebase Cloud Messaging (FCM)** — push notifications
- **Firebase Analytics** — basic usage tracking (add but don't over-engineer)

### 6.2 Firestore Data Schema

```
users/
  {userId}/
    displayName: string
    email: string
    photoUrl: string
    currency: string          // 'MAD'
    monthlyBudget: number     // 0 = no limit
    darkMode: boolean
    createdAt: timestamp
    fcmToken: string          // updated on login

users/{userId}/expenses/
  {expenseId}/
    amount: number
    currency: string
    categoryId: string
    title: string
    note: string | null
    date: timestamp
    createdAt: timestamp
    isRecurring: boolean
    receiptUrl: string | null

categories/
  {categoryId}/
    name: string
    icon: string
    color: string             // hex
    isDefault: boolean
```

### 6.3 Firestore Security Rules

Write rules in `firebase/firestore.rules`:
- Users can only read/write their own documents.
- `categories` collection is read-only for authenticated users.
- No unauthenticated access.

### 6.4 Google Sign-In Flow

```dart
// In auth_service.dart
Future<UserCredential?> signInWithGoogle() async {
  final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
  if (googleUser == null) return null;
  final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
  final credential = GoogleAuthProvider.credential(
    accessToken: googleAuth.accessToken,
    idToken: googleAuth.idToken,
  );
  return await FirebaseAuth.instance.signInWithCredential(credential);
}
```

After sign-in, create or update the user document in Firestore. Seed default categories if this is a first login.

---

## 7. MODULE 3 — PYTHON RAG CHATBOT API

### 7.1 Architecture Overview

```
Flutter App
    │
    │  POST /chat  { user_id, message, conversation_history }
    ▼
FastAPI (main.py)
    │
    ▼
RAGService
    ├── 1. Fetch user expenses from Firestore  (firebase_service.py)
    ├── 2. Convert expenses to text documents
    ├── 3. Embed with OpenAI Embeddings (or HuggingFace sentence-transformers)
    ├── 4. Store in FAISS vector store (in-memory, per request)
    ├── 5. Retrieve top-k relevant expense chunks for the user's question
    └── 6. Build prompt → call LLM → return answer
    │
    ▼
Response: { answer: string, sources: list }
```

### 7.2 FastAPI App (`main.py`)

```python
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from routers import chat

app = FastAPI(title="FinBot RAG API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # restrict in production
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(chat.router, prefix="/chat", tags=["chat"])

@app.get("/health")
def health_check():
    return {"status": "ok"}
```

### 7.3 Pydantic Schemas (`models/schemas.py`)

```python
from pydantic import BaseModel
from typing import Optional

class ChatMessage(BaseModel):
    role: str   # "user" or "assistant"
    content: str

class ChatRequest(BaseModel):
    user_id: str
    message: str
    conversation_history: list[ChatMessage] = []

class ChatResponse(BaseModel):
    answer: str
    session_id: Optional[str] = None
```

### 7.4 Firebase Service (`services/firebase_service.py`)

This service uses the **Firebase Admin SDK** (service account credentials) to read the user's expenses from Firestore.

```python
import firebase_admin
from firebase_admin import credentials, firestore
import os

# Initialize once
if not firebase_admin._apps:
    cred = credentials.Certificate(os.getenv("FIREBASE_SERVICE_ACCOUNT_PATH"))
    firebase_admin.initialize_app(cred)

db = firestore.client()

def get_user_expenses(user_id: str) -> list[dict]:
    """Fetch all expenses for a user from Firestore."""
    docs = db.collection("users").document(user_id)\
             .collection("expenses").stream()
    return [doc.to_dict() | {"id": doc.id} for doc in docs]
```

### 7.5 RAG Service (`services/rag_service.py`)

This is the core of the chatbot. Implement it step by step:

**Step 1 — Convert expenses to text documents**

```python
from langchain.docstore.document import Document

def expenses_to_documents(expenses: list[dict]) -> list[Document]:
    """
    Convert raw Firestore expense dicts into LangChain Documents.
    Each document = one expense, as a human-readable sentence.
    """
    docs = []
    for e in expenses:
        date_str = e["date"].strftime("%B %d, %Y") if hasattr(e["date"], "strftime") else str(e["date"])
        text = (
            f"On {date_str}, the user spent {e['amount']} {e.get('currency','MAD')} "
            f"on {e['categoryId']} — titled '{e['title']}'. "
            f"Note: {e.get('note', 'none')}. "
            f"Recurring: {e.get('isRecurring', False)}."
        )
        docs.append(Document(page_content=text, metadata={
            "category": e["categoryId"],
            "amount": e["amount"],
            "date": date_str,
        }))
    return docs
```

**Step 2 — Build FAISS vector store**

```python
from langchain_community.vectorstores import FAISS
from langchain_openai import OpenAIEmbeddings

def build_vectorstore(documents: list[Document]) -> FAISS:
    embeddings = OpenAIEmbeddings(model="text-embedding-3-small")
    return FAISS.from_documents(documents, embeddings)
```

**Step 3 — Build the RAG chain**

```python
from langchain_openai import ChatOpenAI
from langchain.chains import ConversationalRetrievalChain
from langchain.memory import ConversationBufferWindowMemory

def build_rag_chain(vectorstore: FAISS, conversation_history: list):
    llm = ChatOpenAI(model="gpt-4o-mini", temperature=0.3, max_tokens=300)
    retriever = vectorstore.as_retriever(search_kwargs={"k": 5})

    memory = ConversationBufferWindowMemory(
        memory_key="chat_history",
        return_messages=True,
        k=5
    )
    # Inject existing history into memory
    for msg in conversation_history:
        if msg.role == "user":
            memory.chat_memory.add_user_message(msg.content)
        else:
            memory.chat_memory.add_ai_message(msg.content)

    chain = ConversationalRetrievalChain.from_llm(
        llm=llm,
        retriever=retriever,
        memory=memory,
        verbose=False,
    )
    return chain
```

### 7.6 System Prompt (`prompts/system_prompt.txt`)

Write this file with the chatbot's persona. The LLM must embody this:

```
You are FinBot, a wise and concise personal finance advisor embedded in a mobile expense tracking app.

Your personality:
- Calm, honest, and slightly witty — like a trusted friend who happens to be a CFA.
- You speak in short, punchy sentences. Maximum 3-4 sentences per answer.
- You never lecture. You give ONE clear insight or ONE actionable tip per response.
- You use the user's actual data (retrieved context) to make answers personal and specific.
- You name categories and amounts when you have them.

Your rules:
- NEVER make up data. Only reference information present in the context.
- If you don't have enough data to answer, say so briefly.
- Do not repeat yourself across messages.
- Respond in the SAME LANGUAGE the user wrote in (French or English).
- Do not use bullet points. Use short prose.

Example good answer:
"Your biggest drain this month is food — 42% of your spending. Cutting dinner delivery 2x/week could save you ~300 MAD."

Example bad answer:
"Based on your expense data, I can see several categories of spending including food, transport, and entertainment. Here are some tips to consider: ..."
```

Inject this prompt as the `system` message in your LangChain chain.

### 7.7 Chat Router (`routers/chat.py`)

```python
from fastapi import APIRouter, HTTPException
from models.schemas import ChatRequest, ChatResponse
from services.firebase_service import get_user_expenses
from services.rag_service import expenses_to_documents, build_vectorstore, build_rag_chain

router = APIRouter()

@router.post("/", response_model=ChatResponse)
async def chat(request: ChatRequest):
    try:
        # 1. Get expenses
        expenses = get_user_expenses(request.user_id)
        if not expenses:
            return ChatResponse(answer="I don't see any expenses yet. Start logging your spending and I'll give you real insights! 📊")

        # 2. Build RAG pipeline
        documents = expenses_to_documents(expenses)
        vectorstore = build_vectorstore(documents)
        chain = build_rag_chain(vectorstore, request.conversation_history)

        # 3. Run chain
        result = chain.invoke({"question": request.message})
        return ChatResponse(answer=result["answer"])

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
```

### 7.8 Environment Variables (`.env.example`)

```
OPENAI_API_KEY=sk-...
FIREBASE_SERVICE_ACCOUNT_PATH=./firebase-service-account.json
API_HOST=0.0.0.0
API_PORT=8000
```

### 7.9 Requirements (`requirements.txt`)

```
fastapi==0.111.0
uvicorn[standard]==0.29.0
langchain==0.2.0
langchain-openai==0.1.8
langchain-community==0.2.0
faiss-cpu==1.8.0
firebase-admin==6.5.0
pydantic==2.7.1
python-dotenv==1.0.1
```

### 7.10 Run Instructions (add to README)

```bash
cd chatbot_api
pip install -r requirements.txt
cp .env.example .env   # fill in your keys
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

---

## 8. MODULE 4 — PDF EXPORT

### 8.1 Flutter PDF Generation

Use the `pdf` package (`pub.dev/packages/pdf`) and `printing` package for preview/share.

**What the PDF must contain:**

1. **Header**: App logo placeholder + "Smart Expense Tracker Report"
2. **User info**: Name, email, report period
3. **Summary section**: Total spent, # of expenses, top category, avg per day
4. **Category breakdown table**: Category | Total Amount | % of Spending | # Transactions
5. **Monthly chart** (embed a rendered chart image — use `fl_chart`'s `toImage()` or pre-render to bytes)
6. **Full expense list**: Date | Title | Category | Amount (sorted by date desc)
7. **Footer**: "Generated on [date]" + page numbers

### 8.2 PDF Preview Screen

Show a `PdfPreview` widget (from the `printing` package) which gives:
- Zoom, scroll
- Print button
- Share/download button

---

## 9. MODULE 5 — PUSH NOTIFICATIONS

### 9.1 Notification Types to Implement

| Trigger | Notification Title | Body |
|---|---|---|
| Expense saved | "Expense Logged ✅" | "[title] — [amount] [currency]" |
| Budget 80% reached | "⚠️ Budget Alert" | "You've used 80% of your monthly budget." |
| Budget 100% reached | "🚨 Budget Exceeded" | "You've gone over your monthly limit!" |
| Daily reminder (optional) | "💸 Daily Check-in" | "Don't forget to log today's expenses." |

### 9.2 Implementation

- Use `firebase_messaging` for FCM token management.
- Use `flutter_local_notifications` to show foreground notifications.
- Store the FCM token in the user's Firestore document on every login.
- Budget alerts are triggered **locally** (no server needed) — check in `expense_service.dart` after each expense is saved.

```dart
// In expense_service.dart, after saving an expense:
Future<void> checkBudgetAlert(String userId) async {
  final profile = await getUserProfile(userId);
  if (profile.monthlyBudget <= 0) return;
  final total = await getMonthlyTotal(userId);
  final ratio = total / profile.monthlyBudget;
  if (ratio >= 1.0) {
    notificationService.showLocalNotification(
      title: "🚨 Budget Exceeded",
      body: "You've gone over your monthly limit!",
    );
  } else if (ratio >= 0.8) {
    notificationService.showLocalNotification(
      title: "⚠️ Budget Alert",
      body: "You've used ${(ratio * 100).toStringAsFixed(0)}% of your monthly budget.",
    );
  }
}
```

---

## 10. FEATURE CHECKLIST

Use this to track what has been implemented. When a feature is done, mark it in `AVANCEMENT.md`.

### Flutter App
- [ ] Project scaffolded with correct folder structure
- [ ] Firebase initialized (google-services.json + firebase_options.dart)
- [ ] GoRouter navigation setup
- [ ] Light theme implemented
- [ ] Dark theme implemented
- [ ] Dark mode toggle (Riverpod + SharedPreferences)
- [ ] Google Sign-In authentication
- [ ] Email/Password authentication (fallback)
- [ ] Splash screen with auth redirect
- [ ] Login screen (Google button + email form)
- [ ] Home screen with bottom navigation (4 tabs)
- [ ] Dashboard screen (budget card + recent expenses)
- [ ] Add Expense screen (form + validation)
- [ ] Expense List screen (grouped, search, filter)
- [ ] Expense Detail screen
- [ ] Swipe to delete with undo
- [ ] Stats screen — bar chart (daily)
- [ ] Stats screen — pie chart (by category)
- [ ] Stats screen — line chart (monthly trend)
- [ ] Stats screen — top expenses table
- [ ] Chatbot screen UI (bubbles + input)
- [ ] Chatbot screen — API integration
- [ ] Settings screen (all fields functional)
- [ ] PDF generation
- [ ] PDF preview + share screen
- [ ] Push notifications (local — on save)
- [ ] Budget alerts (80% and 100%)
- [ ] FCM token saved to Firestore
- [ ] Receipt photo upload (Firebase Storage)
- [ ] Categories seeded at first login
- [ ] Currency selector working

### Firebase
- [ ] Firebase project created
- [ ] Firestore schema set up
- [ ] Firestore security rules written
- [ ] Firebase Storage rules written
- [ ] FCM configured

### Chatbot API
- [ ] FastAPI project scaffolded
- [ ] Pydantic schemas defined
- [ ] Firebase Admin SDK connected
- [ ] `get_user_expenses()` tested
- [ ] `expenses_to_documents()` implemented
- [ ] FAISS vector store building
- [ ] LangChain RAG chain working end-to-end
- [ ] `/chat` endpoint tested with Postman/curl
- [ ] System prompt persona applied
- [ ] Conversation history passed correctly
- [ ] Dockerfile written
- [ ] `.env.example` provided

---

## 11. CONSTRAINTS & RULES

### Things you MUST do
1. **Comment your code.** Every class, every method, every non-obvious line. Comments in English.
2. **Never hardcode API keys.** Use `.env` files and `flutter_dotenv` for Flutter, `python-dotenv` for Python. Provide `.env.example` files.
3. **Update `AVANCEMENT.md`** after every completed feature, no exceptions.
4. **Handle errors gracefully.** Every network call must have try/catch. Show user-friendly error messages (SnackBar or dialog), never raw exception messages.
5. **Keep it real.** All data shown in the app comes from Firestore. No hardcoded mock data in production code. Use clearly labeled `// TODO: replace with real data` comments if needed temporarily.
6. **Respect the folder structure** defined in Section 3.
7. **Write `README.md`** at the root with: project description, setup steps, how to run the Flutter app, how to run the Python API, environment variables reference.

### Things you MUST NOT do
1. Do NOT use `GetX` for state management — use Riverpod.
2. Do NOT use `http` package directly — use `dio`.
3. Do NOT store the OpenAI API key in the Flutter app. The Flutter app only calls your FastAPI server.
4. Do NOT skip the RAG step — the chatbot MUST retrieve from the user's real Firestore expenses, not just answer from general knowledge.
5. Do NOT use deprecated Firebase APIs.
6. Do NOT use `setState` in screens — use Riverpod providers.

### Code Quality Standards
- Max function length: 40 lines. Extract to helpers if longer.
- Dart: follow `dart format` standards.
- Python: follow PEP 8. Use type hints everywhere.
- No dead code or unused imports.

---

## 🚀 START ORDER

Implement in this order to avoid blockers:

1. **Firebase project setup** (get `google-services.json` first — everything depends on this)
2. **Flutter scaffolding** — folder structure, pubspec.yaml, `main.dart`, themes
3. **Auth flow** — Google Sign-In, login screen, splash redirect
4. **Firestore models & services** — `Expense`, `Category`, CRUD operations
5. **Add Expense + Expense List** — core functionality
6. **Dashboard screen** — uses expense data
7. **Stats screen** — uses expense data
8. **Push notifications** — budget alerts
9. **PDF export**
10. **Python chatbot API** — Firebase Admin, RAG pipeline, FastAPI endpoint
11. **Chatbot Flutter screen** — integrates with API
12. **Settings screen** — polish
13. **Final QA pass** — dark mode on every screen, error states, empty states

---

*This document was generated for Claude Sonnet 4.6. Good luck — build something great. 🚀*
