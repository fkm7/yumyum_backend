-- Offers: discounts shown to customers, each redeemed at checkout by typing
-- its promo code. Created by operators directly in SQL; there is no write
-- API. Retire an offer with is_active = false rather than deleting it:
-- orders that redeemed it keep a foreign key to its promo code.
CREATE TABLE IF NOT EXISTS offers (
  id INTEGER PRIMARY KEY,
  -- Stored upper-case; the API upper-cases what customers type.
  promo_code TEXT NOT NULL UNIQUE
    CHECK (promo_code = upper(promo_code) AND promo_code <> ''),
  title_en TEXT NOT NULL,
  title_ru TEXT NOT NULL,
  title_uz TEXT NOT NULL,
  description_en TEXT,
  description_ru TEXT,
  description_uz TEXT,
  -- Absolute URL or host-relative /assets/... path, like other image columns.
  image TEXT,
  discount_type TEXT NOT NULL CHECK (discount_type IN ('percent', 'fixed')),
  discount_value DOUBLE PRECISION NOT NULL CHECK (discount_value > 0),
  -- Smallest item subtotal the offer applies to.
  min_order_amount DOUBLE PRECISION CHECK (min_order_amount >= 0),
  -- Cap on what a percentage offer can take off.
  max_discount DOUBLE PRECISION CHECK (max_discount > 0),
  -- NULL: valid at every restaurant.
  restaurant_id INTEGER REFERENCES restaurants(id) ON DELETE CASCADE,
  starts_at TIMESTAMPTZ,
  expires_at TIMESTAMPTZ,
  -- Redemptions allowed in total / per user; NULL means unlimited. Counted
  -- from orders.promo_code, so there is no counter to drift.
  usage_limit INTEGER CHECK (usage_limit > 0),
  per_user_limit INTEGER DEFAULT 1 CHECK (per_user_limit > 0),
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (discount_type <> 'percent' OR discount_value <= 100),
  CHECK (starts_at IS NULL OR expires_at IS NULL OR starts_at < expires_at)
);

-- cost stays what the customer pays; subtotal is the item total before the
-- discount. Existing orders had no discount, so their subtotal is their cost.
ALTER TABLE orders ADD COLUMN IF NOT EXISTS subtotal DOUBLE PRECISION;
UPDATE orders SET subtotal = cost WHERE subtotal IS NULL;
ALTER TABLE orders ALTER COLUMN subtotal SET NOT NULL;

ALTER TABLE orders
  ADD COLUMN IF NOT EXISTS discount DOUBLE PRECISION NOT NULL DEFAULT 0;
ALTER TABLE orders
  ADD COLUMN IF NOT EXISTS promo_code TEXT REFERENCES offers(promo_code);

-- Redemption counts, total and per user, are read on every offer checkout.
CREATE INDEX IF NOT EXISTS orders_promo_code_user_id_idx
  ON orders (promo_code, user_id) WHERE promo_code IS NOT NULL;
