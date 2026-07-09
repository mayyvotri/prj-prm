import 'package:uuid/uuid.dart';
import '../../models/user_model.dart';
import '../../models/vendor_model.dart';
import '../../models/restaurant_model.dart';
import '../../models/menu_item_model.dart';
import '../../models/order_model.dart';
import '../../models/review_model.dart';
import '../../models/notification_model.dart';
import '../../models/support_ticket_model.dart';
import '../../../domain/entities/user.dart';

class MockDataSource {
  static final MockDataSource instance = MockDataSource._();
  MockDataSource._();

  final _uuid = const Uuid();

  // Mock Users
  final List<UserModel> _users = [
    UserModel(
      id: 'user_1',
      email: 'john@example.com',
      fullName: 'John Doe',
      phone: '1234567890',
      role: UserRole.customer,
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
      updatedAt: DateTime.now(),
      isActive: true,
    ),
    UserModel(
      id: 'admin_1',
      email: 'admin@foodhub.com',
      fullName: 'Admin User',
      phone: '0987654321',
      role: UserRole.admin,
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
      updatedAt: DateTime.now(),
      isActive: true,
    ),
    UserModel(
      id: 'vendor_user_1',
      email: 'vendor1@example.com',
      fullName: 'Pizza Palace Owner',
      phone: '5551234567',
      role: UserRole.vendor,
      createdAt: DateTime.now().subtract(const Duration(days: 180)),
      updatedAt: DateTime.now(),
      isActive: true,
    ),
  ];

  // Mock Vendors
  final List<VendorModel> _vendors = [
    VendorModel(
      id: 'vendor_1',
      userId: 'vendor_user_1',
      businessName: 'Pizza Palace',
      description: 'Authentic Italian pizza made with fresh ingredients',
      address: '123 Main Street, Downtown',
      phone: '5551234567',
      email: 'contact@pizzapalace.com',
      isActive: true,
      isApproved: true,
      openingTime: '10:00',
      closingTime: '22:00',
      createdAt: DateTime.now().subtract(const Duration(days: 180)),
      rating: 4.5,
      totalOrders: 1250,
    ),
    VendorModel(
      id: 'vendor_2',
      userId: 'vendor_user_2',
      businessName: 'Burger Barn',
      description: 'Juicy burgers and crispy fries',
      address: '456 Oak Avenue',
      phone: '5559876543',
      email: 'hello@burgerbarn.com',
      isActive: true,
      isApproved: true,
      openingTime: '11:00',
      closingTime: '23:00',
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
      rating: 4.2,
      totalOrders: 800,
    ),
    VendorModel(
      id: 'vendor_3',
      userId: 'vendor_user_3',
      businessName: 'Sushi Supreme',
      description: 'Fresh sushi and Japanese cuisine',
      address: '789 Cherry Lane',
      phone: '5554567890',
      email: 'info@sushisupreme.com',
      isActive: true,
      isApproved: true,
      openingTime: '12:00',
      closingTime: '22:00',
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
      rating: 4.8,
      totalOrders: 500,
    ),
    VendorModel(
      id: 'vendor_4',
      userId: 'vendor_user_4',
      businessName: 'Vietnamese Kitchen',
      description: 'Traditional Vietnamese dishes',
      address: '321 Pine Road',
      phone: '5553214567',
      email: 'order@vietkitchen.com',
      isActive: true,
      isApproved: true,
      openingTime: '09:00',
      closingTime: '21:00',
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
      rating: 4.6,
      totalOrders: 350,
    ),
  ];

  // Mock Restaurants
  List<RestaurantModel> get restaurants => [
        RestaurantModel(
          id: 'rest_1',
          vendorId: 'vendor_1',
          name: 'Pizza Palace',
          description: 'Authentic Italian pizza made with fresh ingredients and traditional recipes',
          address: '123 Main Street, Downtown',
          imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
          rating: 4.5,
          deliveryTime: '25-35 min',
          isActive: true,
          createdAt: DateTime.now().subtract(const Duration(days: 180)),
          category: 'Pizza',
          distance: 1.2,
        ),
        RestaurantModel(
          id: 'rest_2',
          vendorId: 'vendor_2',
          name: 'Burger Barn',
          description: 'Juicy burgers, crispy fries, and refreshing shakes',
          address: '456 Oak Avenue',
          imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800',
          rating: 4.2,
          deliveryTime: '20-30 min',
          isActive: true,
          createdAt: DateTime.now().subtract(const Duration(days: 90)),
          category: 'Burgers',
          distance: 2.5,
        ),
        RestaurantModel(
          id: 'rest_3',
          vendorId: 'vendor_3',
          name: 'Sushi Supreme',
          description: 'Fresh sushi, sashimi, and Japanese delicacies',
          address: '789 Cherry Lane',
          imageUrl: 'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=800',
          rating: 4.8,
          deliveryTime: '30-40 min',
          isActive: true,
          createdAt: DateTime.now().subtract(const Duration(days: 60)),
          category: 'Sushi',
          distance: 3.0,
        ),
        RestaurantModel(
          id: 'rest_4',
          vendorId: 'vendor_4',
          name: 'Vietnamese Kitchen',
          description: 'Traditional Vietnamese pho, banh mi, and spring rolls',
          address: '321 Pine Road',
          imageUrl: 'https://images.unsplash.com/photo-1583224964978-2257b960c3f3?w=800',
          rating: 4.6,
          deliveryTime: '15-25 min',
          isActive: true,
          createdAt: DateTime.now().subtract(const Duration(days: 45)),
          category: 'Vietnamese',
          distance: 0.8,
        ),
      ];

  // Mock Menu Items
  List<MenuItemModel> get menuItems => [
        // Pizza Palace Menu
        MenuItemModel(
          id: 'item_1',
          restaurantId: 'rest_1',
          name: 'Margherita Pizza',
          description: 'Classic tomato sauce, mozzarella, and fresh basil',
          price: 14.99,
          imageUrl: 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=800',
          category: 'Pizza',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 100)),
          customizations: ['Extra Cheese', 'Mushrooms', 'Pepperoni'],
          discountPrice: 12.99,
        ),
        MenuItemModel(
          id: 'item_2',
          restaurantId: 'rest_1',
          name: 'Pepperoni Pizza',
          description: 'Tomato sauce, mozzarella, and generous pepperoni slices',
          price: 16.99,
          imageUrl: 'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=800',
          category: 'Pizza',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 100)),
          customizations: ['Extra Cheese', 'Jalapeños', 'Olives'],
        ),
        MenuItemModel(
          id: 'item_3',
          restaurantId: 'rest_1',
          name: 'Garlic Bread',
          description: 'Crispy bread with garlic butter and herbs',
          price: 5.99,
          imageUrl: 'https://images.unsplash.com/photo-1619535860434-ba1d8fa12536?w=800',
          category: 'Sides',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 100)),
        ),
        MenuItemModel(
          id: 'item_4',
          restaurantId: 'rest_1',
          name: 'Caesar Salad',
          description: 'Fresh romaine lettuce, parmesan, croutons, and caesar dressing',
          price: 8.99,
          imageUrl: 'https://images.unsplash.com/photo-1546793665-c74683f339c1?w=800',
          category: 'Salads',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 100)),
        ),

        // Burger Barn Menu
        MenuItemModel(
          id: 'item_5',
          restaurantId: 'rest_2',
          name: 'Classic Burger',
          description: 'Beef patty, lettuce, tomato, onion, and special sauce',
          price: 12.99,
          imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800',
          category: 'Burgers',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 80)),
          customizations: ['Extra Patty', 'Bacon', 'Cheese'],
        ),
        MenuItemModel(
          id: 'item_6',
          restaurantId: 'rest_2',
          name: 'Bacon Cheeseburger',
          description: 'Beef patty, crispy bacon, melted cheese, and pickles',
          price: 14.99,
          imageUrl: 'https://images.unsplash.com/photo-1553979459-d2229ba7433b?w=800',
          category: 'Burgers',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 80)),
          customizations: ['Extra Bacon', 'Jalapeños'],
          discountPrice: 13.49,
        ),
        MenuItemModel(
          id: 'item_7',
          restaurantId: 'rest_2',
          name: 'French Fries',
          description: 'Golden crispy fries with sea salt',
          price: 4.99,
          imageUrl: 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=800',
          category: 'Sides',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 80)),
        ),
        MenuItemModel(
          id: 'item_8',
          restaurantId: 'rest_2',
          name: 'Chocolate Milkshake',
          description: 'Creamy chocolate milkshake topped with whipped cream',
          price: 5.99,
          imageUrl: 'https://images.unsplash.com/photo-1572490122747-3968b75cc699?w=800',
          category: 'Drinks',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 80)),
        ),

        // Sushi Supreme Menu
        MenuItemModel(
          id: 'item_9',
          restaurantId: 'rest_3',
          name: 'Salmon Sashimi',
          description: 'Fresh sliced salmon (8 pieces)',
          price: 18.99,
          imageUrl: 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=800',
          category: 'Sashimi',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 50)),
        ),
        MenuItemModel(
          id: 'item_10',
          restaurantId: 'rest_3',
          name: 'Dragon Roll',
          description: 'Shrimp tempura, cucumber, topped with avocado and eel sauce',
          price: 15.99,
          imageUrl: 'https://images.unsplash.com/photo-1617196034796-73dfa7b1fd56?w=800',
          category: 'Rolls',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 50)),
          customizations: ['Extra Avocado', 'Spicy Mayo'],
        ),
        MenuItemModel(
          id: 'item_11',
          restaurantId: 'rest_3',
          name: 'Edamame',
          description: 'Steamed soybeans with sea salt',
          price: 5.99,
          imageUrl: 'https://images.unsplash.com/photo-1564093497595-593b96d80180?w=800',
          category: 'Appetizers',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 50)),
        ),
        MenuItemModel(
          id: 'item_12',
          restaurantId: 'rest_3',
          name: 'Miso Soup',
          description: 'Traditional Japanese soup with tofu and seaweed',
          price: 3.99,
          imageUrl: 'https://images.unsplash.com/photo-1547928576-b822bc410e09?w=800',
          category: 'Soup',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 50)),
        ),

        // Vietnamese Kitchen Menu
        MenuItemModel(
          id: 'item_13',
          restaurantId: 'rest_4',
          name: 'Pho Bo',
          description: 'Traditional beef noodle soup with rice noodles and herbs',
          price: 13.99,
          imageUrl: 'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=800',
          category: 'Noodle Soup',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 40)),
          customizations: ['Rare Beef', 'Well Done Beef', 'Meatballs'],
        ),
        MenuItemModel(
          id: 'item_14',
          restaurantId: 'rest_4',
          name: 'Banh Mi',
          description: 'Vietnamese sandwich with grilled pork, pickled vegetables, and cilantro',
          price: 9.99,
          imageUrl: 'https://images.unsplash.com/photo-1600688640154-9619e002df30?w=800',
          category: 'Sandwiches',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 40)),
        ),
        MenuItemModel(
          id: 'item_15',
          restaurantId: 'rest_4',
          name: 'Spring Rolls',
          description: 'Fresh rice paper rolls with shrimp and vegetables',
          price: 7.99,
          imageUrl: 'https://images.unsplash.com/photo-1509721434272-b79147e0e708?w=800',
          category: 'Appetizers',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 40)),
        ),
        MenuItemModel(
          id: 'item_16',
          restaurantId: 'rest_4',
          name: 'Vietnamese Coffee',
          description: 'Strong drip coffee with condensed milk',
          price: 4.99,
          imageUrl: 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=800',
          category: 'Drinks',
          isAvailable: true,
          createdAt: DateTime.now().subtract(const Duration(days: 40)),
        ),
      ];

  // Mock Orders
  final List<OrderModel> _orders = [];

  // Mock Reviews
  final List<ReviewModel> _reviews = [
    ReviewModel(
      id: 'review_1',
      orderId: 'order_1',
      userId: 'user_1',
      userName: 'John Doe',
      restaurantId: 'rest_1',
      foodRating: 5,
      serviceRating: 5,
      comment: 'Amazing pizza! The crust was perfectly crispy and the toppings were fresh.',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    ReviewModel(
      id: 'review_2',
      orderId: 'order_2',
      userId: 'user_2',
      userName: 'Jane Smith',
      restaurantId: 'rest_1',
      foodRating: 4,
      serviceRating: 4,
      comment: 'Great taste, but delivery took a bit longer than expected.',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    ReviewModel(
      id: 'review_3',
      orderId: 'order_3',
      userId: 'user_1',
      userName: 'John Doe',
      restaurantId: 'rest_2',
      foodRating: 5,
      serviceRating: 5,
      comment: 'Best burger in town! Will definitely order again.',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  // Mock Notifications
  final List<NotificationModel> _notifications = [];

  // Mock Support Tickets
  final List<SupportTicketModel> _supportTickets = [];

  // Categories
  List<String> get categories => [
        'All',
        'Pizza',
        'Burgers',
        'Sushi',
        'Vietnamese',
        'Chinese',
        'Mexican',
        'Indian',
        'Thai',
      ];

  // Time Slots
  List<String> get timeSlots => [
        '10:00',
        '10:30',
        '11:00',
        '11:30',
        '12:00',
        '12:30',
        '13:00',
        '13:30',
        '14:00',
        '14:30',
        '15:00',
        '15:30',
        '16:00',
        '16:30',
        '17:00',
        '17:30',
        '18:00',
        '18:30',
        '19:00',
        '19:30',
        '20:00',
        '20:30',
        '21:00',
        '21:30',
      ];

  // Getters for mock data
  List<UserModel> get users => _users;
  List<VendorModel> get vendors => _vendors;
  List<OrderModel> get orders => _orders;
  List<ReviewModel> get reviews => _reviews;
  List<NotificationModel> get notifications => _notifications;
  List<SupportTicketModel> get supportTickets => _supportTickets;

  // Generate unique ID
  String generateId() => _uuid.v4();

  // Generate OTP
  String generateOTP() {
    final random = DateTime.now().millisecondsSinceEpoch;
    return (random % 900000 + 100000).toString();
  }

  // Generate QR Code data
  String generateQRCode(String orderId) {
    return 'FOODHUB_ORDER:$orderId';
  }
}
