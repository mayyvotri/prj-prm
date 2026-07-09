-- Add OTP and QR code columns to orders table for pickup verification
ALTER TABLE orders ADD COLUMN IF NOT EXISTS otp_code TEXT;
ALTER TABLE orders ADD COLUMN IF NOT EXISTS qr_code TEXT;

-- Create indexes for the new columns
CREATE INDEX IF NOT EXISTS orders_otp_code_idx ON orders(otp_code);
CREATE INDEX IF NOT EXISTS orders_qr_code_idx ON orders(qr_code);
