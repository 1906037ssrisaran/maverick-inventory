-- ════════════════════════════════════════════════════════════
--  MAVERICK INVENTORY — DATABASE SCHEMA
--  Centralized inventory management with maker-checker workflow
-- ════════════════════════════════════════════════════════════

DROP TABLE IF EXISTS audit_logs CASCADE;
DROP TABLE IF EXISTS distributions CASCADE;
DROP TABLE IF EXISTS inventory_items CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- ── Users ─────────────────────────────────────────────────
CREATE TABLE users (
  id            SERIAL PRIMARY KEY,
  username      VARCHAR(50) UNIQUE NOT NULL,
  full_name     VARCHAR(100),
  email         VARCHAR(100),
  password_hash VARCHAR(255) NOT NULL,
  role          VARCHAR(20) CHECK (role IN ('maker','checker','admin')) NOT NULL,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ── Stock Master ──────────────────────────────────────────
CREATE TABLE inventory_items (
  id              SERIAL PRIMARY KEY,
  sku             VARCHAR(50) UNIQUE NOT NULL,
  name            VARCHAR(100) NOT NULL,
  category        VARCHAR(50),
  unit            VARCHAR(20)  DEFAULT 'pcs',
  quantity        INTEGER      NOT NULL CHECK (quantity >= 0),
  reorder_level   INTEGER      DEFAULT 10,
  price           DECIMAL(10,2) NOT NULL CHECK (price >= 0),
  location        VARCHAR(100),
  status          VARCHAR(20) CHECK (status IN ('pending_approval','approved','rejected')) NOT NULL,
  proposed_by     INTEGER REFERENCES users(id),
  approved_by     INTEGER REFERENCES users(id),
  remarks         TEXT,
  created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ── Distributions (stock movement transactions) ──────────
CREATE TABLE distributions (
  id              SERIAL PRIMARY KEY,
  item_id         INTEGER REFERENCES inventory_items(id) ON DELETE CASCADE,
  quantity        INTEGER NOT NULL CHECK (quantity > 0),
  recipient       VARCHAR(100) NOT NULL,
  purpose         TEXT,
  status          VARCHAR(20) CHECK (status IN ('pending_approval','approved','rejected')) NOT NULL DEFAULT 'pending_approval',
  submitted_by    INTEGER REFERENCES users(id),
  reviewed_by     INTEGER REFERENCES users(id),
  review_remarks  TEXT,
  submitted_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  reviewed_at     TIMESTAMP
);

-- ── Audit Trail ───────────────────────────────────────────
CREATE TABLE audit_logs (
  id          SERIAL PRIMARY KEY,
  action      VARCHAR(50) NOT NULL,
  entity      VARCHAR(50) NOT NULL,
  entity_id   INTEGER,
  user_id     INTEGER REFERENCES users(id),
  timestamp   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  details     JSONB
);

-- Indexes for performance
CREATE INDEX idx_items_status   ON inventory_items(status);
CREATE INDEX idx_dist_status    ON distributions(status);
CREATE INDEX idx_audit_ts       ON audit_logs(timestamp DESC);
CREATE INDEX idx_audit_user     ON audit_logs(user_id);

-- ── Seed Users (password for all: "password") ─────────────
-- bcrypt hash of "password" with cost 10 (verified)
INSERT INTO users (username, full_name, email, password_hash, role) VALUES
('maker_user',   'Aarav Mehta',    'aarav@hexaware.com',   '$2b$10$lHW/SZIGnqFPhGl4yuSk3OFao9TXJwcA6PkC.siqko4meyVUKrXBm', 'maker'),
('checker_user', 'Priya Sharma',   'priya@hexaware.com',   '$2b$10$lHW/SZIGnqFPhGl4yuSk3OFao9TXJwcA6PkC.siqko4meyVUKrXBm', 'checker'),
('admin_user',   'Rohan Iyer',     'rohan@hexaware.com',   '$2b$10$lHW/SZIGnqFPhGl4yuSk3OFao9TXJwcA6PkC.siqko4meyVUKrXBm', 'admin');

-- ── Seed Inventory Items (already approved for demo) ─────
INSERT INTO inventory_items (sku, name, category, unit, quantity, reorder_level, price, location, status, proposed_by, approved_by) VALUES
('SKU-1001', 'Dell Latitude 5440 Laptop',     'Electronics', 'pcs', 42,  15, 78500.00, 'Warehouse A', 'approved', 1, 2),
('SKU-1002', 'Logitech MX Master 3 Mouse',    'Peripherals', 'pcs', 8,   20,  8200.00, 'Warehouse A', 'approved', 1, 2),
('SKU-1003', 'HP LaserJet Pro M404 Printer',  'Electronics', 'pcs', 12,  5,  29900.00, 'Warehouse B', 'approved', 1, 2),
('SKU-1004', 'Steel Office Chair — Ergonomic','Furniture',   'pcs', 56,  10, 12500.00, 'Warehouse C', 'approved', 1, 2),
('SKU-1005', 'A4 Copier Paper — 500 sheets',  'Stationery',  'rim', 320, 50,   320.00, 'Warehouse A', 'approved', 1, 2),
('SKU-1006', 'USB-C 65W Charger',             'Peripherals', 'pcs', 4,   25,  2400.00, 'Warehouse B', 'approved', 1, 2),
('SKU-1007', 'Standing Desk — Adjustable',    'Furniture',   'pcs', 18,  5,  35000.00, 'Warehouse C', 'approved', 1, 2),
('SKU-1008', 'Network Switch 24-Port',        'Networking',  'pcs', 6,   3,  18900.00, 'Warehouse B', 'approved', 1, 2),
('SKU-1009', 'Whiteboard Marker (Black)',     'Stationery',  'pcs', 145, 50,    45.00, 'Warehouse A', 'approved', 1, 2),
('SKU-1010', 'Server Rack — 42U',             'Networking',  'pcs', 2,   2, 125000.00, 'Warehouse C', 'approved', 1, 2);

-- ── A few pending items so checker has something to review ─
INSERT INTO inventory_items (sku, name, category, unit, quantity, reorder_level, price, location, status, proposed_by) VALUES
('SKU-1011', 'Wireless Keyboard — Compact',   'Peripherals', 'pcs', 35, 15,  3200.00, 'Warehouse A', 'pending_approval', 1),
('SKU-1012', 'HDMI Cable 2m',                 'Peripherals', 'pcs', 80, 30,   450.00, 'Warehouse B', 'pending_approval', 1);

-- ── Seed Distributions ───────────────────────────────────
INSERT INTO distributions (item_id, quantity, recipient, purpose, status, submitted_by, reviewed_by, reviewed_at, review_remarks) VALUES
(1, 3,  'Engineering Team — Floor 4', 'New hire allocation',          'approved',         1, 2, CURRENT_TIMESTAMP - INTERVAL '2 days', 'Approved'),
(5, 25, 'Reception Desk',             'Quarterly stationery refill',  'approved',         1, 2, CURRENT_TIMESTAMP - INTERVAL '1 day',  'Approved'),
(2, 2,  'Design Team',                'Replacement for damaged units','pending_approval', 1, NULL, NULL, NULL),
(4, 6,  'New Office — Bangalore',     'Office setup',                 'pending_approval', 1, NULL, NULL, NULL);

-- ── Seed initial audit entries ───────────────────────────
INSERT INTO audit_logs (action, entity, entity_id, user_id, details) VALUES
('seed_data', 'system', 0, 3, '{"note":"Initial database seed loaded"}'::jsonb);
