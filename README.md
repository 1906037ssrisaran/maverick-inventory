# Maverick Inventory

> **Stock Intelligence Platform** — a centralised inventory management application with a maker-checker approval workflow, bulk Excel uploads, real-time dashboards, full audit trail, and a built-in Gen-AI assistant.

Built for the **Mavericks Designathon 2026** by **Cloud Crew**:
- Sri Saran (2000108495)
- Mohammed Samiullah (2000108499)
- Satyam Rai (2000108496)

---

## ✨ Features

| Pillar | What it does |
|---|---|
| **Smart Stock Master** | CRUD + bulk Excel/CSV upload, real-time visibility, low-stock badges |
| **Maker-Checker Workflow** | Every stock item and distribution requires checker approval; reject reasons are mandatory |
| **Stock Distributions** | Request stock movements with recipient & purpose; quantities are deducted atomically on approval |
| **Audit Trail** | Every action is logged with user, timestamp, entity, and JSON details |
| **Dashboards** | Live tiles, charts (top items by value, category mix), AI-generated insights |
| **AI Assistant** | Floating chat panel — natural-language queries over your live data |
| **RBAC** | Three roles: `maker`, `checker`, `admin` (admin can do both) |

---

## 🏗️ Architecture

```
┌─────────────┐     ┌──────────────┐     ┌──────────────────┐
│  React/Vite │────▶│  Flask API   │────▶│  Supabase        │
│  (port 3000)│     │  (port 5000) │     │  (cloud Postgres)│
└─────────────┘     └──────┬───────┘     └──────────────────┘
                           │
                           ▼
                   ┌───────────────┐
                   │  Gen AI       │
                   │  (Gemini /    │
                   │   OpenAI /    │
                   │   Anthropic / │
                   │   Rule-based) │
                   └───────────────┘
```

**Tech stack**
- **Database** PostgreSQL (hosted free on Supabase)
- **Backend** Python 3 + Flask + psycopg2 (raw SQL, no ORM), PyJWT auth, openpyxl for bulk upload
- **Frontend** React 18 + Vite + react-router-dom + recharts
- **AI** Pluggable provider (Gemini / OpenAI / Anthropic) with a deterministic rule-based fallback so the demo works without any API key.

---

## 🚀 Quick Start

### Prerequisites (no admin rights needed)
- **Python 3.10+** — https://www.python.org/downloads/ (the installer's default user-mode install works fine)
- **Node.js 18+** — https://nodejs.org (LTS)
- A **Supabase** account (free) — https://supabase.com

### 1. Set up the database

Follow the step-by-step in **[SUPABASE_SETUP.md](./SUPABASE_SETUP.md)** to:
- Find your transaction pooler connection details
- Paste `database/init.sql` into the Supabase SQL Editor and run it
- Configure `backend/.env` with your Supabase host/user/password

### 2. Start the backend

```powershell
cd backend
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
python app.py
```

You should see:
```
✓ Database connected: PostgreSQL 17...
🚀  Maverick Inventory API listening on http://localhost:5000
```

### 3. Start the frontend

In a **separate terminal**:

```powershell
cd frontend
npm install
npm run dev
```

UI runs on **http://localhost:3000**.

### 4. Sign in

| Username | Role | Password |
|---|---|---|
| `maker_user`   | maker   | `password` |
| `checker_user` | checker | `password` |
| `admin_user`   | admin   | `password` |

The Login page has quick-pick cards — just click one and Sign In.

---

## 🤖 Gen AI Setup (optional)

The AI assistant works out of the box using rule-based responses. To upgrade to a real LLM, set **one** of the following in `backend/.env`:

```env
GEMINI_API_KEY=your_gemini_key
# or
OPENAI_API_KEY=sk-...
# or
ANTHROPIC_API_KEY=sk-ant-...
```

Get a free Gemini key from https://aistudio.google.com/apikey — it's the easiest and free tier is generous.

The backend picks the first one available (Gemini > OpenAI > Anthropic > rules) and gracefully falls back to rules if the provider call fails.

---

## 📂 Project structure

```
maverick-inventory/
├── database/
│   └── init.sql                  # schema + seed data
├── backend/
│   ├── app.py                    # Flask entry point
│   ├── db.py                     # connection pool + audit helper
│   ├── auth_utils.py             # JWT + role decorators
│   ├── routes/
│   │   ├── auth_routes.py        # /api/auth/*
│   │   ├── inventory_routes.py   # /api/inventory/*
│   │   ├── distribution_routes.py# /api/distributions/*
│   │   ├── audit_routes.py       # /api/audit
│   │   └── ai_routes.py          # /api/ai/{chat,insights}
│   ├── requirements.txt
│   └── .env.example
├── frontend/
│   ├── index.html
│   ├── vite.config.js
│   ├── src/
│   │   ├── main.jsx
│   │   ├── App.jsx
│   │   ├── context/AppContext.jsx
│   │   ├── components/
│   │   │   ├── Layout.jsx
│   │   │   ├── AIAssistant.jsx
│   │   │   ├── ToastHost.jsx
│   │   │   └── icons.jsx
│   │   ├── pages/
│   │   │   ├── Login.jsx
│   │   │   ├── Dashboard.jsx
│   │   │   ├── StockMaster.jsx
│   │   │   ├── Distributions.jsx
│   │   │   ├── Approvals.jsx
│   │   │   └── Reports.jsx
│   │   └── styles/global.css
│   └── package.json
├── inventory_upload_template.xlsx  # bulk upload sample
├── SUPABASE_SETUP.md               # detailed cloud DB setup
└── README.md
```

---

## 🔌 REST API

All `/api/*` endpoints require a JWT bearer token except `/api/auth/login`.

### Auth
| Method | Path | Body / Note |
|---|---|---|
| POST | `/api/auth/login` | `{ username, password }` → `{ token, user }` |
| GET  | `/api/auth/me`   | returns current user |

### Inventory
| Method | Path | Role |
|---|---|---|
| GET  | `/api/inventory`              | any |
| GET  | `/api/inventory/pending`      | checker / admin |
| GET  | `/api/inventory/metrics`      | any (dashboard tiles) |
| POST | `/api/inventory`              | maker / admin |
| POST | `/api/inventory/upload`       | maker / admin (`multipart/form-data`, field `file`) |
| POST | `/api/inventory/:id/approve`  | checker / admin |
| POST | `/api/inventory/:id/reject`   | checker / admin (remarks required) |

### Distributions
| Method | Path | Role |
|---|---|---|
| GET  | `/api/distributions`              | any (filters: `?status=`, `?mine=true`) |
| POST | `/api/distributions`              | maker / admin |
| POST | `/api/distributions/:id/approve`  | checker / admin (deducts stock transactionally) |
| POST | `/api/distributions/:id/reject`   | checker / admin (remarks required) |

### Audit
| Method | Path | Note |
|---|---|---|
| GET | `/api/audit?limit=200&entity=…` | any |

### AI
| Method | Path | Body |
|---|---|---|
| POST | `/api/ai/chat`     | `{ message }` → `{ reply, provider }` |
| GET  | `/api/ai/insights` | dashboard insights bundle |

---

## 📊 Bulk Excel Upload

Use the included `inventory_upload_template.xlsx` (or any sheet with these headers):

| Column | Required | Notes |
|---|---|---|
| `sku`           | ✅ | Must be unique |
| `name`          | ✅ | |
| `quantity`      | ✅ | integer ≥ 0 |
| `price`         | ✅ | numeric ≥ 0 |
| `category`      | optional | |
| `unit`          | optional | default `pcs` |
| `reorder_level` | optional | default 10 |
| `location`      | optional | |

All uploaded rows enter `pending_approval` and become visible only after a checker approves them.

---

## 🛡️ Security Notes

This is a hackathon prototype. Before any production use:
1. Rotate `JWT_SECRET` to a long random string.
2. Replace the seed passwords; the bcrypt hash in `init.sql` is intentionally public for demos.
3. Use a least-privilege Supabase service role, not the superuser.
4. Add HTTPS termination and rate limiting in front of the API.

---

## 📜 License

Built for the Mavericks Designathon 2026 — internal demonstration only.
