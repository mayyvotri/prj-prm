-- ============================================
-- FOODHUB DATABASE SCHEMA FOR SUPABASE
-- Run this in Supabase SQL Editor
-- ============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- USERS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  email TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,
  name TEXT,
  role TEXT DEFAULT 'customer' CHECK (role IN ('customer', 'vendor', 'admin')),
  avatar_url TEXT,
  phone TEXT,
  address TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- RESTAURANTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS restaurants (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  description TEXT,
  image_url TEXT,
  rating DECIMAL(2,1) DEFAULT 0,
  delivery_time TEXT,
  delivery_fee DECIMAL(10,2) DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  owner_id UUID REFERENCES users(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- CATEGORIES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  icon TEXT,
  restaurant_id UUID REFERENCES restaurants(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- PRODUCTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS products (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL,
  image_url TEXT,
  category_id UUID REFERENCES categories(id) ON DELETE CASCADE,
  is_available BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- ORDERS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id),
  restaurant_id UUID REFERENCES restaurants(id),
  total_amount DECIMAL(10,2) NOT NULL,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'preparing', 'delivering', 'delivered', 'cancelled')),
  delivery_address TEXT,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- ORDER ITEMS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS order_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
  product_id UUID REFERENCES products(id),
  product_name TEXT,
  quantity INT NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- CART ITEMS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS cart_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  product_id UUID REFERENCES products(id) ON DELETE CASCADE,
  quantity INT DEFAULT 1,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, product_id)
);

-- ============================================
-- NOTIFICATIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  message TEXT,
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- REVIEWS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS reviews (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id),
  restaurant_id UUID REFERENCES restaurants(id),
  order_id UUID REFERENCES orders(id),
  rating INT CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- INDEXES FOR PERFORMANCE
-- ============================================
CREATE INDEX IF NOT EXISTS idx_restaurants_owner ON restaurants(owner_id);
CREATE INDEX IF NOT EXISTS idx_categories_restaurant ON categories(restaurant_id);
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category_id);
CREATE INDEX IF NOT EXISTS idx_orders_user ON orders(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_restaurant ON orders(restaurant_id);
CREATE INDEX IF NOT EXISTS idx_cart_items_user ON cart_items(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_reviews_restaurant ON reviews(restaurant_id);

-- ============================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE restaurants ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE cart_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;

-- RLS Policies for Users
CREATE POLICY "Users can view all users" ON users FOR SELECT USING (true);
CREATE POLICY "Users can update own profile" ON users FOR UPDATE USING (auth.uid() = id);

-- RLS Policies for Restaurants
CREATE POLICY "Anyone can view active restaurants" ON restaurants FOR SELECT USING (is_active = true);
CREATE POLICY "Vendors can manage own restaurants" ON restaurants FOR ALL USING (auth.uid() = owner_id);

-- RLS Policies for Categories & Products
CREATE POLICY "Anyone can view categories" ON categories FOR SELECT USING (true);
CREATE POLICY "Restaurants can manage categories" ON categories FOR ALL USING (
  owner_id IN (SELECT id FROM users WHERE id = auth.uid() AND role = 'vendor')
);

CREATE POLICY "Anyone can view products" ON products FOR SELECT USING (is_available = true);
CREATE POLICY "Restaurants can manage products" ON products FOR ALL USING (
  category_id IN (
    SELECT c.id FROM categories c 
    JOIN restaurants r ON c.restaurant_id = r.id 
    WHERE r.owner_id = auth.uid()
  )
);

-- RLS Policies for Cart
CREATE POLICY "Users can manage own cart" ON cart_items FOR ALL USING (auth.uid() = user_id);

-- RLS Policies for Orders
CREATE POLICY "Users can view own orders" ON orders FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can create orders" ON orders FOR INSERT WITH CHECK (auth.uid() = user_id);

-- RLS Policies for Notifications
CREATE POLICY "Users can view own notifications" ON notifications FOR SELECT USING (auth.uid() = user_id);

-- RLS Policies for Reviews
CREATE POLICY "Anyone can view reviews" ON reviews FOR SELECT USING (true);
CREATE POLICY "Users can create reviews" ON reviews FOR INSERT WITH CHECK (auth.uid() = user_id);

-- ============================================
-- SAMPLE DATA
-- ============================================

-- Insert demo users (password: password123 - in real app, use hashed passwords)
INSERT INTO users (id, email, password, name, role) VALUES
('11111111-1111-1111-1111-111111111111', 'john@example.com', 'password123', 'John Doe', 'customer'),
('22222222-2222-2222-2222-222222222222', 'vendor1@example.com', 'password123', 'Pizza Shop', 'vendor'),
('33333333-3333-3333-3333-333333333333', 'admin@foodhub.com', 'password123', 'Admin User', 'admin')
ON CONFLICT (email) DO NOTHING;

-- Insert demo restaurants
INSERT INTO restaurants (id, name, description, image_url, rating, delivery_time, delivery_fee, owner_id) VALUES
('aaaa1111-1111-1111-1111-111111111111', 'Pizza Hub', 'Best pizza in town with fresh ingredients', 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400', 4.5, '30-45 min', 2.99, '22222222-2222-2222-2222-222222222222'),
('aaaa2222-2222-2222-2222-222222222222', 'Burger Palace', 'Juicy burgers and crispy fries', 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400', 4.3, '25-35 min', 1.99, '22222222-2222-2222-2222-222222222222'),
('aaaa3333-3333-3333-3333-333333333333', 'Sushi Master', 'Authentic Japanese sushi and sashimi', 'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=400', 4.8, '40-50 min', 4.99, '22222222-2222-2222-2222-222222222222')
ON CONFLICT (id) DO NOTHING;

-- Insert demo categories
INSERT INTO categories (id, name, icon, restaurant_id) VALUES
('bbbb1111-1111-1111-1111-111111111111', 'Pizza', '🍕', 'aaaa1111-1111-1111-1111-111111111111'),
('bbbb1112-1111-1111-1111-111111111111', 'Pasta', '🍝', 'aaaa1111-1111-1111-1111-111111111111'),
('bbbb1113-1111-1111-1111-111111111111', 'Drinks', '🥤', 'aaaa1111-1111-1111-1111-111111111111'),
('bbbb2221-2222-2222-2222-222222222222', 'Burgers', '🍔', 'aaaa2222-2222-2222-2222-222222222222'),
('bbbb2222-2222-2222-2222-222222222222', 'Sides', '🍟', 'aaaa2222-2222-2222-2222-222222222222'),
('bbbb3331-3333-3333-3333-333333333333', 'Sushi', '🍣', 'aaaa3333-3333-3333-3333-333333333333'),
('bbbb3332-3333-3333-3333-333333333333', 'Sashimi', '🐟', 'aaaa3333-3333-3333-3333-333333333333')
ON CONFLICT (id) DO NOTHING;

-- Insert demo products
INSERT INTO products (id, name, description, price, image_url, category_id) VALUES
-- Pizza Hub - Pizza
('cccc1111-1111-1111-1111-111111111111', 'Margherita Pizza', 'Classic tomato sauce, mozzarella, fresh basil', 12.99, 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=400', 'bbbb1111-1111-1111-1111-111111111111'),
('cccc1112-1111-1111-1111-111111111111', 'Pepperoni Pizza', 'Tomato sauce, mozzarella, pepperoni', 14.99, 'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=400', 'bbbb1111-1111-1111-1111-111111111111'),
('cccc1113-1111-1111-1111-111111111111', 'Hawaiian Pizza', 'Ham, pineapple, mozzarella cheese', 15.99, 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400', 'bbbb1111-1111-1111-1111-111111111111'),
-- Pizza Hub - Pasta
('cccc1121-1111-1111-1111-111111111111', 'Spaghetti Carbonara', 'Creamy egg sauce with bacon', 11.99, 'https://images.unsplash.com/photo-1612874742237-6526221588e3?w=400', 'bbbb1112-1111-1111-1111-111111111111'),
('cccc1122-1111-1111-1111-111111111111', 'Penne Arrabbiata', 'Spicy tomato sauce with garlic', 10.99, 'https://images.unsplash.com/photo-1563379926898-05f4575a45d8?w=400', 'bbbb1112-1111-1111-1111-111111111111'),
-- Pizza Hub - Drinks
('cccc1131-1111-1111-1111-111111111111', 'Coca Cola', '330ml bottle', 2.99, 'https://images.unsplash.com/photo-1554866585-cd94860890b7?w=400', 'bbbb1113-1111-1111-1111-111111111111'),
('cccc1132-1111-1111-1111-111111111111', 'Orange Juice', 'Fresh squeezed, 500ml', 4.99, 'https://images.unsplash.com/photo-1621506289937-a8e4df240d0b?w=400', 'bbbb1113-1111-1111-1111-111111111111'),
-- Burger Palace - Burgers
('cccc2211-2222-2222-2222-222222222222', 'Classic Burger', 'Beef patty, lettuce, tomato, cheese', 8.99, 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400', 'bbbb2221-2222-2222-2222-222222222222'),
('cccc2212-2222-2222-2222-222222222222', 'Cheese Burger', 'Double cheese, special sauce', 10.99, 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=400', 'bbbb2221-2222-2222-2222-222222222222'),
('cccc2213-2222-2222-2222-222222222222', 'Bacon Burger', 'Crispy bacon, BBQ sauce', 12.99, 'https://images.unsplash.com/photo-1594212699903-ec8a3eca50f5?w=400', 'bbbb2221-2222-2222-2222-222222222222'),
-- Burger Palace - Sides
('cccc2221-2222-2222-2222-222222222222', 'French Fries', 'Crispy golden fries', 3.99, 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=400', 'bbbb2222-2222-2222-2222-222222222222'),
('cccc2222-2222-2222-2222-222222222222', 'Onion Rings', 'Crispy battered onion rings', 4.99, 'https://images.unsplash.com/photo-1639024471283-03518883512d?w=400', 'bbbb2222-2222-2222-2222-222222222222'),
-- Sushi Master - Sushi
('cccc3311-3333-3333-3333-333333333333', 'Salmon Roll', 'Fresh salmon with avocado', 12.99, 'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=400', 'bbbb3331-3333-3333-3333-333333333333'),
('cccc3312-3333-3333-3333-333333333333', 'Tuna Roll', 'Premium tuna, cucumber', 14.99, 'https://images.unsplash.com/photo-1617196034796-73dfa7b1fd56?w=400', 'bbbb3331-3333-3333-3333-333333333333'),
('cccc3313-3333-3333-3333-333333333333', 'Dragon Roll', 'Eel, cucumber, avocado on top', 18.99, 'https://images.unsplash.com/photo-1611143669185-af224c5e3252?w=400', 'bbbb3331-3333-3333-3333-333333333333'),
-- Sushi Master - Sashimi
('cccc3321-3333-3333-3333-333333333333', 'Salmon Sashimi', '5 pieces of fresh salmon', 15.99, 'https://images.unsplash.com/photo-1534482421-64566f976cfa?w=400', 'bbbb3332-3333-3333-3333-333333333333'),
('cccc3322-3333-3333-3333-333333333333', 'Tuna Sashimi', '5 pieces of premium tuna', 17.99, 'https://images.unsplash.com/photo-1615361200141-f45040f367be?w=400', 'bbbb3332-3333-3333-3333-333333333333')
ON CONFLICT (id) DO NOTHING;

-- ============================================
-- FUNCTION: Update timestamp
-- ============================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Add trigger for users table
DROP TRIGGER IF EXISTS update_users_updated_at ON users;
CREATE TRIGGER update_users_updated_at
  BEFORE UPDATE ON users
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- ENABLED REALTIME (Optional - for live updates)
-- ============================================
ALTER PUBLICATION supabase_realtime ADD TABLE orders;
ALTER PUBLICATION supabase_realtime ADD TABLE notifications;
ALTER PUBLICATION supabase_realtime ADD TABLE cart_items;
