# 📊 AVANCEMENT — Smart Expense Tracker

## ✅ Completed Features

| # | Feature | Module | Date/Session | Notes |
|---|---------|--------|-------------|-------|
| 1 | Root files (AVANCEMENT.md, README.md) | All | Session 1 | — |
| 2 | Flutter pubspec.yaml with all dependencies | Flutter | Session 1 | — |
| 3 | Core theme (AppTheme, AppColors) | Flutter | Session 1 | Light + dark |
| 4 | Core constants & utilities | Flutter | Session 1 | Currency, date helpers |
| 5 | Data models (Expense, Category, UserProfile) | Flutter | Session 1 | Firestore-ready |
| 6 | Auth service (Google Sign-In + email/password) | Flutter | Session 1 | — |
| 7 | Expense service (CRUD + budget check) | Flutter | Session 1 | — |
| 8 | Notification service (local notifications) | Flutter | Session 1 | — |
| 9 | Chatbot service (FastAPI calls via Dio) | Flutter | Session 1 | — |
| 10 | Riverpod providers (auth, expense, theme, chatbot) | Flutter | Session 1 | — |
| 11 | main.dart + app.dart + GoRouter navigation | Flutter | Session 1 | — |
| 12 | Splash screen | Flutter | Session 1 | Auth redirect |
| 13 | Login screen (Google + email/password) | Flutter | Session 1 | — |
| 14 | Register screen | Flutter | Session 1 | — |
| 15 | Home screen (bottom nav shell) | Flutter | Session 1 | 5 tabs |
| 16 | Dashboard screen | Flutter | Session 1 | Budget card, quick stats, recent expenses |
| 17 | Add Expense screen | Flutter | Session 1 | Full form + validation |
| 18 | Expense List screen | Flutter | Session 1 | Grouped, search, filter, swipe-to-delete |
| 19 | Expense Detail screen | Flutter | Session 1 | — |
| 20 | Stats screen (4 charts) | Flutter | Session 1 | Bar, pie, line, top expenses |
| 21 | Chatbot screen | Flutter | Session 1 | Bubbles + typing indicator |
| 22 | Settings screen | Flutter | Session 1 | All fields functional |
| 23 | PDF Preview screen | Flutter | Session 1 | — |
| 24 | Reusable widgets (5) | Flutter | Session 1 | expense_card, category_chip, budget_bar, chat_bubble, stat_card |
| 25 | Firestore security rules | Firebase | Session 1 | — |
| 26 | Python FastAPI chatbot API | Chatbot API | Session 1 | Full RAG pipeline |
| 27 | RAG service (FAISS + LangChain) | Chatbot API | Session 1 | — |
| 28 | Firebase Admin service | Chatbot API | Session 1 | — |
| 29 | Dockerfile + requirements.txt + .env.example | Chatbot API | Session 1 | — |

## 🔄 In Progress
- [ ] User review of Firebase setup (manual step required)

## ⏭️ Next Steps
- [ ] User creates Firebase project and adds google-services.json
- [ ] User adds OpenAI API key to chatbot_api/.env
- [ ] Run `flutter pub get` and test on device/emulator

## ⚠️ Known Issues / Blockers
- Firebase project creation is a manual step — see README for instructions
- google-services.json and GoogleService-Info.plist must be added by user
- OpenAI API key required for the chatbot RAG pipeline
