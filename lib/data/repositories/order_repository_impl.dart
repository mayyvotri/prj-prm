import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/cart.dart';
import '../../domain/repositories/order_repository.dart';
import '../models/order_model.dart';

class OrderRepositoryImpl implements OrderRepository {
  final SupabaseClient _supabaseClient;
  final _uuid = const Uuid();

  OrderRepositoryImpl(this._supabaseClient);

  @override
  Future<Order> createOrder({
    required String userId,
    required String vendorId,
    required String restaurantId,
    required String restaurantName,
    required List<CartItem> items,
    required DateTime pickupDate,
    required DateTime pickupTime,
    required String paymentMethod,
    String? specialInstructions,
  }) async {
    final orderId = _uuid.v4();
    final subtotal = items.fold(0.0, (sum, item) => sum + item.totalPrice);
    final tax = subtotal * 0.1;
    final deliveryFee = subtotal >= 50 ? 0.0 : 5.0;
    final total = subtotal + tax + deliveryFee;
    final otpCode = _generateOTP();
    final qrCode = 'FOODHUB_ORDER:$orderId';

    // Insert order
    final orderData = {
      'id': orderId,
      'user_id': userId,
      'vendor_id': vendorId,
      'restaurant_id': restaurantId,
      'restaurant_name': restaurantName,
      'total_amount': total,
      'status': 'pending',
      'delivery_time': pickupTime.toIso8601String(),
      'notes': specialInstructions,
      'payment_method': paymentMethod,
      'payment_status': 'pending', // Cash payment - no online payment
      'otp_code': otpCode, // Save OTP for pickup verification
      'qr_code': qrCode, // Save QR code data
      'pickup_date': pickupDate.toIso8601String(),
      'pickup_time': pickupTime.toIso8601String(),
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _supabaseClient.from('orders').insert(orderData);

    // Insert order items
    for (final item in items) {
      final orderItemData = {
        'id': _uuid.v4(),
        'order_id': orderId,
        'menu_item_id': item.menuItem.id,
        'quantity': item.quantity,
        'unit_price': item.menuItem.effectivePrice,
        'customizations': item.selectedCustomizations,
        'subtotal': item.totalPrice,
        'created_at': DateTime.now().toIso8601String(),
      };
      await _supabaseClient.from('order_items').insert(orderItemData);
    }

    // Fetch the created order
    final createdOrder = await getOrderById(orderId);
    if (createdOrder == null) {
      throw Exception('Failed to create order');
    }

    return createdOrder;
  }

  @override
  Future<List<Order>> getUserOrders(String userId) async {
    final response = await _supabaseClient
        .from('orders')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    
    final orders = <Order>[];
    for (final json in response) {
      final order = await _orderFromJson(json);
      if (order != null) {
        orders.add(order);
      }
    }
    return orders;
  }

  @override
  Future<List<Order>> getVendorOrders(String vendorId) async {
    // Get restaurant IDs for this vendor
    final restaurants = await _supabaseClient
        .from('restaurants')
        .select('id')
        .eq('vendor_id', vendorId);
    
    final restaurantIds = restaurants.map((r) => r['id'] as String).toList();
    if (restaurantIds.isEmpty) return [];
    
    // Filter orders by restaurant IDs manually
    final response = await _supabaseClient
        .from('orders')
        .select()
        .order('created_at', ascending: false);
    
    final orders = <Order>[];
    for (final json in response) {
      final orderRestaurantId = json['restaurant_id'] as String?;
      if (orderRestaurantId != null && restaurantIds.contains(orderRestaurantId)) {
        final order = await _orderFromJson(json);
        if (order != null) {
          orders.add(order);
        }
      }
    }
    return orders;
  }

  @override
  Future<Order?> getOrderById(String orderId) async {
    final response = await _supabaseClient
        .from('orders')
        .select()
        .eq('id', orderId)
        .maybeSingle();
    
    if (response == null) return null;
    return _orderFromJson(response);
  }

  @override
  Future<Order> updateOrderStatus(String orderId, OrderStatus status) async {
    await _supabaseClient
        .from('orders')
        .update({'status': status.name, 'updated_at': DateTime.now().toIso8601String()})
        .eq('id', orderId);
    
    final updatedOrder = await getOrderById(orderId);
    if (updatedOrder == null) {
      throw Exception('Order not found');
    }
    return updatedOrder;
  }

  @override
  Future<bool> verifyPickup(String orderId, String otpCode) async {
    final order = await getOrderById(orderId);
    if (order == null) return false;
    
    // Compare entered OTP with stored OTP
    return order.otpCode == otpCode;
  }

  @override
  Future<Order> cancelOrder(String orderId) async {
    return await updateOrderStatus(orderId, OrderStatus.cancelled);
  }

  @override
  Future<List<Order>> getAllOrders() async {
    final response = await _supabaseClient
        .from('orders')
        .select()
        .order('created_at', ascending: false);
    
    final orders = <Order>[];
    for (final json in response) {
      final order = await _orderFromJson(json);
      if (order != null) {
        orders.add(order);
      }
    }
    return orders;
  }

  Future<Order?> _orderFromJson(Map<String, dynamic> json) async {
    final orderId = json['id'] as String;
    
    // Get restaurant name and vendor_id in one query
    String restaurantName = '';
    String? vendorId;
    if (json['restaurant_id'] != null) {
      final restaurant = await _supabaseClient
          .from('restaurants')
          .select('name, vendor_id')
          .eq('id', json['restaurant_id'])
          .maybeSingle();
      restaurantName = restaurant?['name'] ?? '';
      vendorId = restaurant?['vendor_id'];
    }
    
    // Fetch order items
    final orderItemsResponse = await _supabaseClient
        .from('order_items')
        .select()
        .eq('order_id', orderId);

    // Resolve item names from menu_items so order lines show names, not IDs
    final itemIds = orderItemsResponse
        .map((item) => item['menu_item_id'] as String?)
        .where((id) => id != null && id.isNotEmpty)
        .map((id) => id!)
        .toSet()
        .toList();

    final itemNames = <String, String>{};
    for (final id in itemIds) {
      final menuItem = await _supabaseClient
          .from('menu_items')
          .select('name')
          .eq('id', id)
          .maybeSingle();

      if (menuItem != null && (menuItem['name'] as String?)?.trim().isNotEmpty == true) {
        itemNames[id] = menuItem['name'] as String;
      }
    }

    // Calculate subtotal from items
    double subtotal = 0;
    final orderItems = orderItemsResponse.map<OrderItemModel>((item) {
      final price = (item['unit_price'] as num).toDouble();
      final qty = item['quantity'] as int;
      final itemId = item['menu_item_id'] as String? ?? '';
      final resolvedName = itemId.isEmpty ? null : itemNames[itemId];
      subtotal += price * qty;
      return OrderItemModel(
        id: item['id'] as String,
        orderId: item['order_id'] as String,
        menuItemId: itemId,
        itemName: (resolvedName == null || resolvedName.isEmpty) ? itemId : resolvedName,
        quantity: qty,
        price: price,
        customizations: item['customizations'] != null 
            ? List<String>.from(item['customizations'] as List)
            : [],
      );
    }).toList();
    
    // Get OTP and QR code from order
    final otpCode = json['otp_code'] as String? ?? '';
    final qrCodeData = json['qr_code'] as String? ?? 'FOODHUB_ORDER:$orderId';
    
    // Calculate tax and delivery fee
    final tax = subtotal * 0.1;
    final deliveryFee = subtotal >= 50 ? 0.0 : 5.0;
    
    return OrderModel(
      id: orderId,
      userId: json['user_id'] as String?,
      vendorId: vendorId,
      restaurantId: json['restaurant_id'] as String?,
      restaurantName: restaurantName,
      status: OrderStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => OrderStatus.pending,
      ),
      items: orderItems,
      subtotal: subtotal,
      tax: tax,
      deliveryFee: deliveryFee,
      total: (json['total_amount'] as num).toDouble(),
      pickupTime: DateTime.tryParse(json['delivery_time'] ?? '') ?? DateTime.now(),
      pickupDate: DateTime.parse(json['created_at'] as String),
      otpCode: otpCode,
      qrCode: qrCodeData,
      paymentMethod: PaymentMethod.values.firstWhere(
        (e) => e.name == json['payment_method'],
        orElse: () => PaymentMethod.cash,
      ),
      isPaid: json['payment_status'] == 'paid',
      specialInstructions: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  String _generateOTP() {
    final random = DateTime.now().millisecondsSinceEpoch;
    return (random % 900000 + 100000).toString();
  }
}
