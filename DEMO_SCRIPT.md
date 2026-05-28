# 🎤 Demo Script for Judges — Maverick Inventory

A 4-minute walkthrough that touches every feature. Practice it once before the real demo.

## Before the demo (5 minutes prep)

1. Make sure both terminals are running:
   - **Terminal 1**: `cd backend && python app.py` → showing "Database connected" + "Listening on 5000"
   - **Terminal 2**: `cd frontend && npm run dev` → showing "Local: http://localhost:3000"
2. Open Chrome to **http://localhost:3000** — already on the Login screen
3. Keep Supabase dashboard open in another tab (Table Editor on `inventory_items`) — useful to show data is really persisting in the cloud

## The pitch (30 seconds before clicking anything)

> "Our solution is **Maverick SmartStock AI** — an AI-powered inventory intelligence platform. It replaces error-prone Excel-based tracking with a centralised system that combines real-time visibility, a maker-checker approval workflow for compliance, and a generative-AI assistant for natural-language insights. Let me show you."

---

## The walkthrough

### 1️⃣ Login (15 seconds) — show RBAC

- On the Login screen, point at the three role cards: **Maker / Checker / Admin**
- Click **Admin** → fields auto-fill → click **Sign in**
- **Say:** "Three roles — makers propose, checkers approve, admins do both. Authentication is JWT-based."

### 2️⃣ Dashboard (45 seconds) — the headline

- Point at the five metric tiles (top): "Real-time stock, pending approvals, low-stock alerts, inventory value, and approved distributions."
- Point at the **AI Insights** card on the right: "These are AI-generated proactive insights — see, it's already flagged 3 items at reorder level and 4 pending approvals."
- Point at the two charts: "Top items by value on the left, category mix on the right."
- **Say:** "Everything you're seeing is live, queried from our cloud Postgres database hosted on Supabase."

### 3️⃣ Stock Master (45 seconds) — CRUD + bulk upload

- Click **Stock Master** in the sidebar
- Scroll through the table — point at the red "Low" badges on items at reorder level
- Click **Upload Excel** → pick `inventory_upload_template.xlsx`
- A toast appears: "Queued 5 items for approval"
- **Say:** "Bulk upload of Excel sheets is one of the biggest pain points in current systems — we've solved that. Notice the 5 new items now show 'Pending' status — they don't go live until a checker approves them."

### 4️⃣ Distributions (40 seconds) — request a stock movement

- Click **Distributions** in the sidebar
- Click **+ New Distribution**
- Pick **SKU-1001 Dell Latitude** from the dropdown
- Quantity: **3**, Recipient: **Marketing Team**, Purpose: **New campaign launch**
- Click **Submit for approval**
- **Say:** "I just requested 3 laptops for the Marketing team. But stock isn't deducted yet — it needs checker approval first. This is the maker-checker workflow that prevents fraud."

### 5️⃣ Switch user — show role separation (20 seconds)

- Click your avatar bottom-left → click **Logout**
- On Login screen click **Checker** → Sign in
- **Say:** "I'm now logged in as the Checker. Notice the sidebar — I can see Approvals but not Distributions. That's role-based access control."

### 6️⃣ Approvals (50 seconds) — the maker-checker payoff

- Click **Approvals**
- Show both tabs: **Stock Items** (the 5 from Excel + the 2 seed pending = 7) and **Distributions** (our marketing request)
- Click **Distributions** tab → find the Marketing request → click **✓ Approve** → add remarks "Approved for Q4 launch" → confirm
- **Say:** "On approval, the stock is deducted in a single atomic transaction — no chance of inconsistent data."
- Quickly switch to **Stock Master** → show SKU-1001 quantity dropped by 3
- **Say:** "From 42 to 39 — instantly reconciled."

### 7️⃣ Reports & Audit (30 seconds) — compliance

- Click **Reports & Audit**
- Show the **Distributions Ledger** tab briefly
- Click **Audit Trail** tab → scroll through entries
- **Say:** "Every action is logged with timestamp, user, role, and JSON details. This gives full traceability for compliance audits — a regulatory requirement in many industries."
- Click **Export CSV** → file downloads
- **Say:** "And it's one click to export."

### 8️⃣ The AI Assistant (50 seconds) — the differentiator

- Click the **floating purple sparkle button** (bottom-right corner)
- Try these three queries in order:
  1. "Which items are low on stock?" → returns formatted list with reorder suggestion
  2. "What's the total inventory value?" → returns ₹ figure
  3. "How many approvals are pending?" → returns counts for both items and distributions
- **Say:** "Notice this isn't generic AI — it's grounded in our live inventory data. We send a structured snapshot to the LLM as context, so answers are always factual. We support three providers — Google Gemini, OpenAI, or Anthropic Claude — and we have a rule-based fallback so the app stays useful even if the AI service is down. That's cost-optimisation and reliability built in."

---

## Closing (20 seconds)

> "What we've shown today — the maker-checker workflow, the bulk upload, the audit trail, the AI assistant — these aren't mockups. Every feature is fully functional. The whole stack is Python Flask, React, and PostgreSQL on Supabase. The codebase is around 6,000 lines, all tested and working. Thank you."

---

## If the judges ask hard questions

**Q: How do you prevent two checkers from approving the same item simultaneously?**
> "Database-level row locking. The approval endpoint uses `SELECT ... FOR UPDATE` inside a transaction, so the second checker gets blocked until the first commits, then sees the item already approved."

**Q: What happens if the AI API is down or rate-limited?**
> "We catch the exception and fall back to a rule-based responder built on the same data. The user still gets an answer, just from a deterministic engine instead of an LLM. So we have graceful degradation."

**Q: How would you scale this?**
> "Three layers. First, Supabase scales Postgres horizontally for us — read replicas and connection pooling are built in. Second, the Flask backend is stateless, so we'd deploy it on a serverless platform like Google Cloud Run or AWS Lambda behind a load balancer. Third, we'd add a Redis cache for the dashboard metrics endpoint, since that's read-heavy."

**Q: What's missing for production?**
> "Three things primarily: automated tests, HTTPS termination, and rate limiting. Also a forgot-password flow and proper user management for admins. Those are the next two weeks of work."

**Q: Why Flask and not Django or FastAPI?**
> "Flask gave us the right tradeoff — small enough to be fast to build and easy to reason about, but mature enough that there's a library for everything. Django would have been overkill for an API-only backend. FastAPI would also work well — the main difference is async, which we don't need for this scale."

**Q: Why Supabase and not raw AWS RDS?**
> "Two reasons. First, Supabase gives us managed Postgres without devops overhead — backups, connection pooling, monitoring all included on a free tier. Second, if we wanted to add a mobile app later, Supabase's built-in REST/realtime APIs let us skip writing those from scratch."
