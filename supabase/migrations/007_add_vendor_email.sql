-- Add email to vendors and ensure test vendor emails exist
ALTER TABLE vendors
  ADD COLUMN IF NOT EXISTS email TEXT;

-- Ensure seed vendor emails are present
UPDATE vendors
SET email = 'vendor@pizzapalace.com'
WHERE business_name = 'Pizza Palace' AND email IS NULL;

UPDATE vendors
SET email = 'vendor@burgerbarn.com'
WHERE business_name = 'Burger Barn' AND email IS NULL;

UPDATE vendors
SET email = 'vendor@sushisupreme.com'
WHERE business_name = 'Sushi Supreme' AND email IS NULL;

UPDATE vendors
SET email = 'vendor@vietkitchen.com'
WHERE business_name = 'Vietnamese Kitchen' AND email IS NULL;
