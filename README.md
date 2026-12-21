# Don't Be Lazy Baby 🎓 (CoCo Edition)

> **Personal AI Chinese Learning Companion**
>
> **AI Tutor:** CoCo (ကိုကို) - Adult Male Voice, Boyfriend-style Tutor
> **Target User:** Nge (ငယ်)
> **Motto:** "Don't be lazy, baby!"

---

## 🌟 Key Features (CoCo Edition)

- **CoCo Persona:** A sweet, encouraging, and sometimes strict boyfriend-style tutor.
- **Strict Mode:** Automatically switches to "Strict Tutor Mode" (calling user "အငယ်မ") if study is skipped for 2+ days.
- **HSK Curriculum:** Structured learning for HSK1, HSK2, and HSK3.
- **Trilingual UI:** Support for Myanmar, English, and Chinese.
- **Wish Box:** Special rewards for maintaining a 7-day study streak.
- **Theme:** Hello Kitty Pink & Dark themes.
- **AI-Powered:** Lesson generation, homework feedback, voice analysis, and handwriting OCR.

---

## 🛠 Tech Stack

| Layer | Technology |
|---|---|
| **Frontend** | React Native (Expo) + TypeScript + Zustand |
| **Backend** | Node.js + Express (Vercel ready) |
| **Database** | Supabase (PostgreSQL) |
| **AI API** | OpenRouter (Gemini/Claude) / Google Gemini |
| **Telegram Bot** | Telegraf (Node.js) |

---

## 📦 Project Structure

```
dont-be-lazy-baby/
├── frontend/                   # Expo React Native App
│   ├── src/
│   │   ├── utils/
│   │   │   ├── theme.ts        # Hello Kitty Pink Theme
│   │   │   └── i18n.ts         # MY/EN/ZH Translations
│   │   ├── screens/
│   │   │   └── HomeScreen.tsx  # CoCo Persona UI
│   │   └── services/           # Supabase & AI Clients
│
├── backend/                    # Node.js + Express API
│   ├── src/
│   │   ├── services/
│   │   │   ├── aiService.js    # CoCo Persona & HSK Logic
│   │   │   └── supabaseService.js
│   │   └── index.js            # All CoCo API Endpoints
│
├── telegram-bot/               # Telegram Bot (Telegraf)
│   ├── src/
│   │   └── index.js            # Wish Box & Reminder Logic
│
├── supabase/
│   └── migrations/
│       └── 001_initial_schema.sql # HSK & Profile Schema
│
└── scripts/                    # Setup & Test Utilities
```

---

## 🚀 Quick Start

### 1. Environment Setup
```bash
bash scripts/setup.sh
```

### 2. Configure .env
Fill in your API keys in the `.env` files (Root, Backend, Frontend, Bot).

### 3. Database Migration
Run the SQL in `supabase/migrations/001_initial_schema.sql` and `supabase/migrations/002_additional_features.sql` inside your Supabase SQL Editor (in that order).

### 4. Run Development
```bash
bash scripts/dev.sh
```

---

## 🤖 AI Tutor "CoCo" Logic

CoCo responds in a specific JSON format to control the UI and Tone:
```json
{
  "message": "...",
  "tone": "casual" | "strict",
  "suggested_action": "next_lesson" | "review" | "homework" | "practice",
  "greeting": "..."
}
```

---

## 🎁 Wish Box System
Triggered when `streak_count >= 7`. The Telegram bot and App will show a "Wish Box" where the user can request a reward from CoCo.

---

## 🎨 Theme Colors (Pink)
- Primary: `#FF69B4`
- Secondary: `#FFB6D9`
- Background: `#FFF0F5`
- Accent: `#FF1493`

---

## 🔧 API Endpoints
- `POST /api/v1/chat` - Talk to CoCo
- `POST /api/v1/lessons/generate` - New HSK content
- `POST /api/v1/homework/submit` - Feedback from CoCo
- `POST /api/v1/voice/analyze` - Pronunciation check
- `POST /api/v1/writing/analyze` - Handwriting OCR
