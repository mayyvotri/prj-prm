import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('foodhub.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        full_name TEXT NOT NULL,
        phone TEXT,
        avatar_url TEXT,
        role TEXT DEFAULT 'customer',
        created_at TEXT,
        updated_at TEXT,
        is_active INTEGER DEFAULT 1
      )
    ''');

    // Vendors table
    await db.execute('''
      CREATE TABLE vendors (
        id TEXT PRIMARY KEY,
        user_id TEXT,
        business_name TEXT NOT NULL,
        description TEXT,
        address TEXT,
        phone TEXT,
        email TEXT,
        avatar_url TEXT,
        is_active INTEGER DEFAULT 0,
        is_approved INTEGER DEFAULT 0,
        opening_time TEXT DEFAULT '10:00',
        closing_time TEXT DEFAULT '22:00',
        created_at TEXT,
        rating REAL,
        total_orders INTEGER DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // Restaurants table
    await db.execute('''
      CREATE TABLE restaurants (
        id TEXT PRIMARY KEY,
        vendor_id TEXT,
        name TEXT NOT NULL,
        description TEXT,
        address TEXT,
        image_url TEXT,
        rating REAL DEFAULT 0,
        delivery_time TEXT,
        is_active INTEGER DEFAULT 1,
        created_at TEXT,
        category TEXT,
        distance REAL,
        FOREIGN KEY (vendor_id) REFERENCES vendors(id)
      )
    ''');

    // Menu items table
    await db.execute('''
      CREATE TABLE menu_items (
        id TEXT PRIMARY KEY,
        restaurant_id TEXT,
        name TEXT NOT NULL,
        description TEXT,
        price REAL NOT NULL,
        image_url TEXT,
        category TEXT,
        is_available INTEGER DEFAULT 1,
        created_at TEXT,
        customizations TEXT,
        discount_price REAL,
        FOREIGN KEY (restaurant_id) REFERENCES restaurants(id)
      )
    ''');

    // Orders table
    await db.execute('''
      CREATE TABLE orders (
        id TEXT PRIMARY KEY,
        user_id TEXT,
        vendor_id TEXT,
        restaurant_id TEXT,
        restaurant_name TEXT,
        status TEXT DEFAULT 'pending',
        subtotal REAL,
        tax REAL,
        delivery_fee REAL,
        total REAL,
        pickup_time TEXT,
        pickup_date TEXT,
        otp_code TEXT,
        qr_code TEXT,
        payment_method TEXT,
        is_paid INTEGER DEFAULT 0,
        special_instructions TEXT,
        created_at TEXT,
        updated_at TEXT,
        FOREIGN KEY (user_id) REFERENCES users(id),
        FOREIGN KEY (vendor_id) REFERENCES vendors(id)
      )
    ''');

    // Order items table
    await db.execute('''
      CREATE TABLE order_items (
        id TEXT PRIMARY KEY,
        order_id TEXT,
        menu_item_id TEXT,
        item_name TEXT,
        quantity INTEGER,
        price REAL,
        customizations TEXT,
        FOREIGN KEY (order_id) REFERENCES orders(id),
        FOREIGN KEY (menu_item_id) REFERENCES menu_items(id)
      )
    ''');

    // Reviews table
    await db.execute('''
      CREATE TABLE reviews (
        id TEXT PRIMARY KEY,
        order_id TEXT,
        user_id TEXT,
        user_name TEXT,
        restaurant_id TEXT,
        food_rating INTEGER,
        service_rating INTEGER,
        comment TEXT,
        image_url TEXT,
        created_at TEXT,
        FOREIGN KEY (order_id) REFERENCES orders(id),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // Support tickets table
    await db.execute('''
      CREATE TABLE support_tickets (
        id TEXT PRIMARY KEY,
        user_id TEXT,
        user_name TEXT,
        order_id TEXT,
        issue_type TEXT,
        subject TEXT,
        description TEXT,
        status TEXT DEFAULT 'open',
        attachment_url TEXT,
        created_at TEXT,
        updated_at TEXT,
        admin_response TEXT,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // Notifications table
    await db.execute('''
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        user_id TEXT,
        title TEXT,
        message TEXT,
        type TEXT,
        is_read INTEGER DEFAULT 0,
        order_id TEXT,
        image_url TEXT,
        created_at TEXT,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // Cart table
    await db.execute('''
      CREATE TABLE cart (
        id TEXT PRIMARY KEY,
        user_id TEXT,
        menu_item_id TEXT,
        quantity INTEGER,
        customizations TEXT,
        special_instructions TEXT,
        FOREIGN KEY (user_id) REFERENCES users(id),
        FOREIGN KEY (menu_item_id) REFERENCES menu_items(id)
      )
    ''');
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }

  Future<void> clearAllTables() async {
    final db = await instance.database;
    await db.delete('notifications');
    await db.delete('support_tickets');
    await db.delete('reviews');
    await db.delete('order_items');
    await db.delete('orders');
    await db.delete('cart');
    await db.delete('menu_items');
    await db.delete('restaurants');
    await db.delete('vendors');
    await db.delete('users');
  }
}
