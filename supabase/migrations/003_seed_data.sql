-- Seed data for vendors
INSERT INTO vendors (id, business_name, description, address, phone, email, is_active, is_approved, opening_time, closing_time, rating, total_orders) VALUES
  ('11111111-1111-1111-1111-111111111111', 'Pizza Palace', 'Authentic Italian pizza made with fresh ingredients', '123 Main Street, Downtown', '5551234567', 'contact@pizzapalace.com', true, true, '10:00', '22:00', 4.5, 1250),
  ('22222222-2222-2222-2222-222222222222', 'Burger Barn', 'Juicy burgers and crispy fries', '456 Oak Avenue', '5559876543', 'hello@burgerbarn.com', true, true, '11:00', '23:00', 4.2, 800),
  ('33333333-3333-3333-3333-333333333333', 'Sushi Supreme', 'Fresh sushi and Japanese cuisine', '789 Cherry Lane', '5554567890', 'info@sushisupreme.com', true, true, '12:00', '22:00', 4.8, 500),
  ('44444444-4444-4444-4444-444444444444', 'Vietnamese Kitchen', 'Traditional Vietnamese dishes', '321 Pine Road', '5553214567', 'order@vietkitchen.com', true, true, '09:00', '21:00', 4.6, 350);

-- Seed data for restaurants
INSERT INTO restaurants (id, vendor_id, name, description, address, image_url, rating, delivery_time, is_active, category, distance) VALUES
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '11111111-1111-1111-1111-111111111111', 'Pizza Palace', 'Authentic Italian pizza made with fresh ingredients and traditional recipes', '123 Main Street, Downtown', 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800', 4.5, '25-35 min', true, 'Pizza', 1.2),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '22222222-2222-2222-2222-222222222222', 'Burger Barn', 'Juicy burgers, crispy fries, and refreshing shakes', '456 Oak Avenue', 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800', 4.2, '20-30 min', true, 'Burgers', 2.5),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', '33333333-3333-3333-3333-333333333333', 'Sushi Supreme', 'Fresh sushi, sashimi, and Japanese delicacies', '789 Cherry Lane', 'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=800', 4.8, '30-40 min', true, 'Sushi', 3.0),
  ('dddddddd-dddd-dddd-dddd-dddddddddddd', '44444444-4444-4444-4444-444444444444', 'Vietnamese Kitchen', 'Traditional Vietnamese pho, banh mi, and spring rolls', '321 Pine Road', 'https://images.unsplash.com/photo-1583224964978-2257b960c3f3?w=800', 4.6, '15-25 min', true, 'Vietnamese', 0.8);

-- Seed data for menu_items (Pizza Palace)
INSERT INTO menu_items (id, restaurant_id, name, description, price, image_url, category, is_available, customizations, discount_price) VALUES
  ('e0000e01-e000-0e00-0000-0e0000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Margherita Pizza', 'Classic tomato sauce, mozzarella, and fresh basil', 14.99, 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=800', 'Pizza', true, ARRAY['Extra Cheese', 'Mushrooms', 'Pepperoni'], 12.99),
  ('e0000e02-e000-0e00-0000-0e0000000002', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Pepperoni Pizza', 'Tomato sauce, mozzarella, and generous pepperoni slices', 16.99, 'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=800', 'Pizza', true, ARRAY['Extra Cheese', 'Jalapenos', 'Olives'], NULL),
  ('e0000e03-e000-0e00-0000-0e0000000003', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Garlic Bread', 'Crispy bread with garlic butter and herbs', 5.99, 'https://images.unsplash.com/photo-1619535860434-ba1d8fa12536?w=800', 'Sides', true, NULL, NULL),
  ('e0000e04-e000-0e00-0000-0e0000000004', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Caesar Salad', 'Fresh romaine lettuce, parmesan, croutons, and caesar dressing', 8.99, 'https://images.unsplash.com/photo-1546793665-c74683f339c1?w=800', 'Salads', true, NULL, NULL);

-- Seed data for menu_items (Burger Barn)
INSERT INTO menu_items (id, restaurant_id, name, description, price, image_url, category, is_available, customizations, discount_price) VALUES
  ('f0000f01-f000-0f00-0000-0f0000000001', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Classic Burger', 'Beef patty, lettuce, tomato, onion, and special sauce', 12.99, 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800', 'Burgers', true, ARRAY['Extra Patty', 'Bacon', 'Cheese'], NULL),
  ('f0000f02-f000-0f00-0000-0f0000000002', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Bacon Cheeseburger', 'Beef patty, crispy bacon, melted cheese, and pickles', 14.99, 'https://images.unsplash.com/photo-1553979459-d2229ba7433b?w=800', 'Burgers', true, ARRAY['Extra Bacon', 'Jalapenos'], 13.49),
  ('f0000f03-f000-0f00-0000-0f0000000003', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'French Fries', 'Golden crispy fries with sea salt', 4.99, 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=800', 'Sides', true, NULL, NULL),
  ('f0000f04-f000-0f00-0000-0f0000000004', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Chocolate Milkshake', 'Creamy chocolate milkshake topped with whipped cream', 5.99, 'https://images.unsplash.com/photo-1572490122747-3968b75cc699?w=800', 'Drinks', true, NULL, NULL);

-- Seed data for menu_items (Sushi Supreme)
INSERT INTO menu_items (id, restaurant_id, name, description, price, image_url, category, is_available, customizations, discount_price) VALUES
  ('a0000a01-a000-0a00-0000-0a0000000001', 'cccccccc-cccc-cccc-cccc-cccccccccccc', 'Salmon Sashimi', 'Fresh sliced salmon (8 pieces)', 18.99, 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=800', 'Sashimi', true, NULL, NULL),
  ('a0000a02-a000-0a00-0000-0a0000000002', 'cccccccc-cccc-cccc-cccc-cccccccccccc', 'Dragon Roll', 'Shrimp tempura, cucumber, topped with avocado and eel sauce', 15.99, 'https://images.unsplash.com/photo-1617196034796-73dfa7b1fd56?w=800', 'Rolls', true, ARRAY['Extra Avocado', 'Spicy Mayo'], NULL),
  ('a0000a03-a000-0a00-0000-0a0000000003', 'cccccccc-cccc-cccc-cccc-cccccccccccc', 'Edamame', 'Steamed soybeans with sea salt', 5.99, 'https://images.unsplash.com/photo-1564093497595-593b96d80180?w=800', 'Appetizers', true, NULL, NULL),
  ('a0000a04-a000-0a00-0000-0a0000000004', 'cccccccc-cccc-cccc-cccc-cccccccccccc', 'Miso Soup', 'Traditional Japanese soup with tofu and seaweed', 3.99, 'https://images.unsplash.com/photo-1547928576-b822bc410e09?w=800', 'Soup', true, NULL, NULL);

-- Seed data for menu_items (Vietnamese Kitchen)
INSERT INTO menu_items (id, restaurant_id, name, description, price, image_url, category, is_available, customizations, discount_price) VALUES
  ('b0000b01-b000-0b00-0000-0b0000000001', 'dddddddd-dddd-dddd-dddd-dddddddddddd', 'Pho Bo', 'Traditional beef noodle soup with rice noodles and herbs', 13.99, 'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=800', 'Noodle Soup', true, ARRAY['Rare Beef', 'Well Done Beef', 'Meatballs'], NULL),
  ('b0000b02-b000-0b00-0000-0b0000000002', 'dddddddd-dddd-dddd-dddd-dddddddddddd', 'Banh Mi', 'Vietnamese sandwich with grilled pork, pickled vegetables, and cilantro', 9.99, 'https://images.unsplash.com/photo-1600688640154-9619e002df30?w=800', 'Sandwiches', true, NULL, NULL),
  ('b0000b03-b000-0b00-0000-0b0000000003', 'dddddddd-dddd-dddd-dddd-dddddddddddd', 'Spring Rolls', 'Fresh rice paper rolls with shrimp and vegetables', 7.99, 'https://images.unsplash.com/photo-1509721434272-b79147e0e708?w=800', 'Appetizers', true, NULL, NULL),
  ('b0000b04-b000-0b00-0000-0b0000000004', 'dddddddd-dddd-dddd-dddd-dddddddddddd', 'Vietnamese Coffee', 'Strong drip coffee with condensed milk', 4.99, 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=800', 'Drinks', true, NULL, NULL);
