-- Apply once to an existing AVIDEZURI 3.0 database created before fulfillment tracking.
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
