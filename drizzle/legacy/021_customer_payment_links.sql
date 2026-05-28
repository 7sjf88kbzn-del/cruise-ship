-- Customer payment links to order confirmations

CREATE TABLE IF NOT EXISTS customer_payment_link (
  id BIGSERIAL PRIMARY KEY,
  payment_id BIGINT NOT NULL REFERENCES customer_payment(id) ON DELETE CASCADE,
  order_confirmation_id BIGINT NOT NULL REFERENCES order_confirmation(id) ON DELETE CASCADE,
  amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (payment_id, order_confirmation_id)
);

CREATE INDEX IF NOT EXISTS idx_customer_payment_link_payment_id
  ON customer_payment_link(payment_id);

CREATE INDEX IF NOT EXISTS idx_customer_payment_link_order_id
  ON customer_payment_link(order_confirmation_id);
