# Supabase Setup Guide — Maverick Inventory

This walks you through getting your Supabase database connected to the app and seeded with data.

---

## Step 1 — Get the right connection details

The connection string Supabase shows by default uses **IPv6**, which many networks (including most office Wi-Fi and college networks) cannot route. You need the **Transaction Pooler** connection, which uses IPv4 and works everywhere.

1. Open your Supabase dashboard at https://supabase.com/dashboard
2. Click on your project
3. Click the **Connect** button (top of the page, near "Project")
4. In the popup, look for the **Transaction pooler** tab (NOT "Direct connection")
5. You'll see connection details that look like this:

   ```
   Host:     aws-0-<region>.pooler.supabase.com
   Port:     6543
   Database: postgres
   User:     postgres.uasjxkpsjgmjmmeoxxjf
   Password: [your password]
   ```

   The `<region>` will be something like `ap-south-1`, `us-east-1`, etc. — whatever you picked when creating the project.

6. **Copy these five values.** You'll need them in Step 3.

---

## Step 2 — Seed the database (one time)

Open the Supabase SQL Editor:

1. In your Supabase dashboard, click **SQL Editor** in the left sidebar
2. Click **+ New query**
3. Open the file `database/init.sql` from your project
4. **Copy its entire contents** and paste into the SQL Editor
5. Click **Run** (or press Ctrl+Enter)

You should see "Success. No rows returned" along with the table creation messages. Verify by clicking **Table Editor** in the sidebar — you should see four tables: `users`, `inventory_items`, `distributions`, `audit_logs`.

---

## Step 3 — Point the backend at Supabase

In your project folder, open `backend/.env` and replace the database section. The file should end up looking like this:

```env
PORT=5000

# Comment out (or delete) the local Postgres block:
# DB_HOST=localhost
# DB_PORT=5432
# DB_USER=maverick
# DB_PASSWORD=password
# DB_NAME=maverick_inventory

# Use Supabase pooler details from Step 1:
DB_HOST=aws-0-ap-south-1.pooler.supabase.com
DB_PORT=6543
DB_USER=postgres.uasjxkpsjgmjmmeoxxjf
DB_PASSWORD=sarangowda4A#
DB_NAME=postgres
DB_SSLMODE=require

JWT_SECRET=any_long_random_string_at_least_32_chars

# AI keys are optional - the app uses a smart fallback without them:
GEMINI_API_KEY=
OPENAI_API_KEY=
ANTHROPIC_API_KEY=
```

**Replace the `DB_HOST` region (`ap-south-1`) with whatever your project's region is** — you saw it in Step 1.

---

## Step 4 — Test the connection

From the `backend` folder, run:

```powershell
python -c "from db import healthcheck; ok, msg = healthcheck(); print('OK' if ok else 'FAIL', '-', msg[:100])"
```

If you see "OK - PostgreSQL 17.x" you're done. If you see "FAIL", check:

- Region in `DB_HOST` matches your project
- Password in `DB_PASSWORD` is correct (the special characters `4A#` are fine in `.env` because we're not in a shell)
- You used the **transaction pooler** values (port 6543, user has `.` prefix), not the direct connection

---

## Why the pooler?

| | Direct (port 5432) | Transaction pooler (port 6543) |
|---|---|---|
| Network | IPv6 only on free tier | IPv4 + IPv6 |
| Works on most college/office networks | ❌ Often blocked | ✅ Yes |
| Good for short-lived connections | Slow | Fast |
| Supabase recommends for apps | No | Yes |

For your Flask backend, the transaction pooler is the right choice.
