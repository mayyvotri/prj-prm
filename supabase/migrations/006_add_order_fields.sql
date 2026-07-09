-- Add missing order fields for vendor routing and pickup info
ALTER TABLE orders
  ADD COLUMN IF NOT EXISTS vendor_id UUID REFERENCES vendors(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS restaurant_name TEXT,
  ADD COLUMN IF NOT EXISTS pickup_date TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS pickup_time TIMESTAMPTZ;

CREATE INDEX IF NOT EXISTS idx_orders_vendor_id ON orders(vendor_id);
CREATE INDEX IF NOT EXISTS idx_orders_restaurant_id ON orders(restaurant_id);
