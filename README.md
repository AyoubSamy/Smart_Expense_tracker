# 💰 Smart Expense Tracker

> A mobile application for intelligent personal finance management — built with Flutter, Firebase, and a Python RAG chatbot.

**Audience:** University students / young adults managing personal budgets.  
**Tone:** Modern, clean, slightly premium. *"Revolut meets a personal finance coach."*

---

## 📋 Features

- 📊 Log daily expenses with categories, amounts, dates, and notes
- 📈 Interactive charts: daily bars, category pie, monthly line chart
- 🤖 AI chatbot (FinBot) — RAG-powered, reads your real expense data
- 📄 PDF export with full expense report
- 🔔 Push notifications & budget alerts
- 🌙 Dark mode support
- 🔐 Google Sign-In + email/password authentication

---

## 🏗️ Tech Stack

| Layer | Technology |
|---|---|
| Mobile App | Flutter (Dart), Riverpod, GoRouter |
| Backend / DB | Firebase (Auth, Firestore, Storage, FCM) |
| Chatbot API | Python 3.11+, FastAPI, LangChain, FAISS |
| LLM | OpenAI GPT-4o-mini |
| Charts | fl_chart |
| PDF | pdf + printing packages |

---

## 🚀 Setup Instructions

### Prerequisites

- Flutter SDK ≥ 3.19.0 ([install guide](https://docs.flutter.dev/get-started/install))
- Python 3.11+ with pip
- A Firebase project ([console.firebase.google.com](https://console.firebase.google.com))
- An OpenAI API key ([platform.openai.com](https://platform.openai.com))

---

### Step 1 — Firebase Setup (Manual)

1. Go to [Firebase Console](https://console.firebase.google.com) and create a new project called `smart-expense-tracker`.
2. Enable the following services:
   - **Authentication** → Google Sign-In + Email/Password
   - **Cloud Firestore** → Start in production mode
   - **Firebase Storage**
   - **Firebase Cloud Messaging**
3. Register an **Android app** with package name: `com.example.smart_expense_tracker`
4. Download `google-services.json` and place it at:
   ```
   flutter_app/android/app/google-services.json
   ```
5. (Optional iOS) Register an iOS app, download `GoogleService-Info.plist`, place at:
   ```
   flutter_app/ios/Runner/GoogleService-Info.plist
   ```
6. Run FlutterFire CLI to generate `firebase_options.dart`:
   ```bash
   cd flutter_app
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
7. **Seed Firestore categories** — they are auto-seeded on first login via `auth_service.dart`.

---

### Step 2 — Flutter App

```bash
cd flutter_app

# Install dependencies
flutter pub get

# Run on connected device / emulator
flutter run

# Build APK (production)
flutter build apk --release
```

---

### Step 3 — Python Chatbot API

```bash
cd chatbot_api

# Install dependencies
pip install -r requirements.txt

# Configure environment
cp .env.example .env
# Edit .env and fill in your keys (see below)

# Run the API server
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

Access the API docs at: `http://localhost:8000/docs`

---

## 🔧 Environment Variables

### `chatbot_api/.env`

| Variable | Description | Example |
|---|---|---|
| `OPENAI_API_KEY` | Your OpenAI API key | `sk-...` |
| `FIREBASE_SERVICE_ACCOUNT_PATH` | Path to Firebase service account JSON | `./firebase-service-account.json` |
| `API_HOST` | Host to bind the API server | `0.0.0.0` |
| `API_PORT` | Port for the API server | `8000` |

### Flutter — `flutter_app/lib/core/constants/app_constants.dart`

Set `chatbotApiBaseUrl` to your API server's address:
- Android emulator: `http://10.0.2.2:8000`
- Physical device (local): `http://YOUR_LOCAL_IP:8000`
- Production: `https://your-deployed-api.com`

---

## 🐳 Docker (Chatbot API)

```bash
cd chatbot_api
docker build -t finbot-api .
docker run -p 8000:8000 --env-file .env finbot-api
```

---

## 📁 Repository Structure

```
smart_expense_tracker/
├── AVANCEMENT.md          ← Progress log
├── README.md              ← This file
├── flutter_app/           ← Flutter mobile application
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app.dart
│   │   ├── core/          ← Theme, constants, utilities
│   │   ├── models/        ← Expense, Category, UserProfile
│   │   ├── services/      ← Auth, expense, notifications, chatbot
│   │   ├── providers/     ← Riverpod state management
│   │   ├── screens/       ← All app screens
│   │   └── widgets/       ← Reusable UI components
│   └── pubspec.yaml
├── chatbot_api/           ← Python FastAPI + LangChain RAG
│   ├── main.py
│   ├── routers/
│   ├── services/
│   ├── models/
│   ├── prompts/
│   └── requirements.txt
└── firebase/
    └── firestore.rules
```

---

## 📝 License

MIT — built for educational purposes.
