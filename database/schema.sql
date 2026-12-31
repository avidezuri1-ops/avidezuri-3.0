PRAGMA foreign_keys = ON;
CREATE TABLE IF NOT EXISTS products (
 id TEXT PRIMARY KEY, title TEXT NOT NULL, slug TEXT NOT NULL UNIQUE, description TEXT NOT NULL DEFAULT '',
 status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','active','archived')),
 product_type TEXT NOT NULL DEFAULT 'Fragrance', vendor TEXT NOT NULL DEFAULT 'AVIDEZURI',
 price_paisa INTEGER NOT NULL DEFAULT 0 CHECK(price_paisa >= 0), compare_at_paisa INTEGER,
 sku TEXT UNIQUE, inventory_quantity INTEGER NOT NULL DEFAULT 0, track_inventory INTEGER NOT NULL DEFAULT 1,
 image_url TEXT, tags_json TEXT NOT NULL DEFAULT '[]', created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS collections (
 id TEXT PRIMARY KEY, title TEXT NOT NULL, slug TEXT NOT NULL UNIQUE, description TEXT NOT NULL DEFAULT '',
 image_url TEXT, status TEXT NOT NULL DEFAULT 'active', created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS collection_products (
 collection_id TEXT NOT NULL REFERENCES collections(id) ON DELETE CASCADE,
 product_id TEXT NOT NULL REFERENCES products(id) ON DELETE CASCADE, position INTEGER NOT NULL DEFAULT 0,
 PRIMARY KEY(collection_id,product_id)
);
CREATE TABLE IF NOT EXISTS customers (
 id TEXT PRIMARY KEY, name TEXT NOT NULL, email TEXT, phone TEXT NOT NULL, address TEXT NOT NULL DEFAULT '',
 city TEXT NOT NULL DEFAULT '', orders_count INTEGER NOT NULL DEFAULT 0, total_spent_paisa INTEGER NOT NULL DEFAULT 0,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, UNIQUE(phone)
);
CREATE TABLE IF NOT EXISTS orders (
 id TEXT PRIMARY KEY, order_number INTEGER NOT NULL UNIQUE, customer_id TEXT REFERENCES customers(id),
 customer_name TEXT NOT NULL, email TEXT, phone TEXT NOT NULL, address TEXT NOT NULL, city TEXT NOT NULL,
 subtotal_paisa INTEGER NOT NULL, discount_paisa INTEGER NOT NULL DEFAULT 0, shipping_paisa INTEGER NOT NULL DEFAULT 0, tax_paisa INTEGER NOT NULL DEFAULT 0,
 total_paisa INTEGER NOT NULL, discount_code TEXT, payment_method TEXT NOT NULL DEFAULT 'cod',
 payment_status TEXT NOT NULL DEFAULT 'pending', fulfillment_status TEXT NOT NULL DEFAULT 'unfulfilled',
 order_status TEXT NOT NULL DEFAULT 'pending', customer_note TEXT NOT NULL DEFAULT '',
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS order_items (
 id TEXT PRIMARY KEY, order_id TEXT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
 product_id TEXT REFERENCES products(id) ON DELETE SET NULL, title TEXT NOT NULL, sku TEXT,
 quantity INTEGER NOT NULL, unit_price_paisa INTEGER NOT NULL, line_total_paisa INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS discounts (
 id TEXT PRIMARY KEY, code TEXT NOT NULL UNIQUE, kind TEXT NOT NULL CHECK(kind IN ('percentage','fixed')),
 value INTEGER NOT NULL, minimum_order_paisa INTEGER NOT NULL DEFAULT 0, usage_limit INTEGER,
 usage_count INTEGER NOT NULL DEFAULT 0, starts_at TEXT, ends_at TEXT, active INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE IF NOT EXISTS store_settings (key TEXT PRIMARY KEY, value TEXT NOT NULL, updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE TABLE IF NOT EXISTS admin_audit (id TEXT PRIMARY KEY, actor TEXT NOT NULL, action TEXT NOT NULL, subject TEXT, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE INDEX IF NOT EXISTS idx_products_status ON products(status);
CREATE INDEX IF NOT EXISTS idx_orders_created ON orders(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(order_status);
CREATE INDEX IF NOT EXISTS idx_customers_phone ON customers(phone);

CREATE TABLE IF NOT EXISTS shipping_zones (
 id TEXT PRIMARY KEY, name TEXT NOT NULL, cities_json TEXT NOT NULL DEFAULT '[]',
 active INTEGER NOT NULL DEFAULT 1, position INTEGER NOT NULL DEFAULT 0,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS shipping_rates (
 id TEXT PRIMARY KEY, zone_id TEXT NOT NULL REFERENCES shipping_zones(id) ON DELETE CASCADE,
 name TEXT NOT NULL, rate_paisa INTEGER NOT NULL DEFAULT 0 CHECK(rate_paisa >= 0),
 free_over_paisa INTEGER, active INTEGER NOT NULL DEFAULT 1, position INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_shipping_zones_active ON shipping_zones(active,position);
CREATE INDEX IF NOT EXISTS idx_shipping_rates_zone ON shipping_rates(zone_id,active);
CREATE INDEX IF NOT EXISTS idx_audit_created ON admin_audit(created_at DESC);

CREATE TABLE IF NOT EXISTS order_events (
 id TEXT PRIMARY KEY, order_id TEXT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
 actor TEXT NOT NULL, event TEXT NOT NULL, note TEXT NOT NULL DEFAULT '',
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS refunds (
 id TEXT PRIMARY KEY, order_id TEXT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
 amount_paisa INTEGER NOT NULL CHECK(amount_paisa > 0), reason TEXT NOT NULL,
 status TEXT NOT NULL DEFAULT 'recorded', created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS returns (
 id TEXT PRIMARY KEY, order_id TEXT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
 reason TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'requested',
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS customer_notes (
 id TEXT PRIMARY KEY, customer_id TEXT NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
 actor TEXT NOT NULL, note TEXT NOT NULL, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_order_events_order ON order_events(order_id,created_at DESC);
CREATE INDEX IF NOT EXISTS idx_refunds_order ON refunds(order_id,created_at DESC);
CREATE INDEX IF NOT EXISTS idx_returns_status ON returns(status,created_at DESC);
CREATE INDEX IF NOT EXISTS idx_customer_notes_customer ON customer_notes(customer_id,created_at DESC);
CREATE TABLE IF NOT EXISTS admin_login_attempts (
 id TEXT PRIMARY KEY, ip TEXT NOT NULL, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_login_attempts_ip_created ON admin_login_attempts(ip,created_at);

CREATE TABLE IF NOT EXISTS inventory_movements (
 id TEXT PRIMARY KEY, product_id TEXT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
 actor TEXT NOT NULL, movement_type TEXT NOT NULL CHECK(movement_type IN ('adjustment','sale','restock','correction')),
 quantity_delta INTEGER NOT NULL, quantity_after INTEGER NOT NULL, reason TEXT NOT NULL DEFAULT '',
 order_id TEXT REFERENCES orders(id) ON DELETE SET NULL,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_inventory_product_created ON inventory_movements(product_id,created_at DESC);
CREATE INDEX IF NOT EXISTS idx_inventory_movements_created ON inventory_movements(created_at DESC);


-- Fulfillment tracking and provider-neutral notification outbox.
ALTER TABLE orders ADD COLUMN tracking_company TEXT;
ALTER TABLE orders ADD COLUMN tracking_number TEXT;
ALTER TABLE orders ADD COLUMN tracking_url TEXT;
ALTER TABLE orders ADD COLUMN shipped_at TEXT;
ALTER TABLE orders ADD COLUMN delivered_at TEXT;
CREATE INDEX IF NOT EXISTS idx_orders_tracking ON orders(order_number,phone);
CREATE TABLE IF NOT EXISTS notification_outbox (
 id TEXT PRIMARY KEY, order_id TEXT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
 channel TEXT NOT NULL CHECK(channel IN ('email','sms','whatsapp')),
 recipient TEXT NOT NULL, template TEXT NOT NULL, payload_json TEXT NOT NULL DEFAULT '{}',
 status TEXT NOT NULL DEFAULT 'queued' CHECK(status IN ('queued','sent','failed','cancelled')),
 attempts INTEGER NOT NULL DEFAULT 0, last_error TEXT,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_notification_outbox_status ON notification_outbox(status,created_at DESC);
CREATE INDEX IF NOT EXISTS idx_notification_outbox_order ON notification_outbox(order_id,created_at DESC);
