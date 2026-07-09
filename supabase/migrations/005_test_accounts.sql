-- Test accounts for FoodHub app
-- Run this in Supabase Dashboard > SQL Editor

-- Note: In Supabase, auth.users cannot be directly inserted via SQL
-- Use one of these methods instead:

-- METHOD 1: Via Supabase Dashboard
-- Go to Authentication > Users > Add User

-- METHOD 2: Via API (run in Supabase Edge Function or Dashboard SQL with anon key)

-- ============================================
-- TEST ACCOUNTS
-- ============================================

-- 1. ADMIN ACCOUNT
-- Email: admin@foodhub.com
-- Password: Admin123!
-- Role: Admin (manages all orders, vendors)

-- 2. VENDOR ACCOUNT (Pizza Palace)
-- Email: vendor@pizzapalace.com
-- Password: Vendor123!
-- Role: Vendor (manages orders for Pizza Palace)
-- Linked to vendor_id: 11111111-1111-1111-1111-111111111111

-- 3. CUSTOMER ACCOUNT
-- Email: customer@test.com
-- Password: Customer123!
-- Role: Customer (places orders)
-- Linked to profile

-- ============================================
-- To create users programmatically, use this approach:
-- ============================================

-- First, check if we need to create profiles for existing auth users
-- Then link them to the appropriate roles

-- Example SQL to update profile roles (after creating auth users via Dashboard):
/*
UPDATE profiles 
SET role = 'vendor' 
WHERE user_id = (SELECT id FROM auth.users WHERE email = 'vendor@pizzapalace.com');

UPDATE profiles 
SET role = 'customer' 
WHERE user_id = (SELECT id FROM auth.users WHERE email = 'customer@test.com');

UPDATE profiles 
SET role = 'admin' 
WHERE user_id = (SELECT id FROM auth.users WHERE email = 'admin@foodhub.com');
*/

-- ============================================
-- QUICK SIGNUP TEST (run in Supabase Dashboard SQL)
-- ============================================
-- This creates users in auth.users - execute via Dashboard with service_role key

-- Note: Direct SQL insert to auth.users is disabled by default for security
-- Use Authentication > Users UI or supabase.auth.admin.createUser() API
