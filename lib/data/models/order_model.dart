import '../../domain/entities/order.dart';

class OrderItemModel extends OrderItem {
  const OrderItemModel({
    required super.id,
    required super.orderId,
    required super.menuItemId,
    required super.itemName,
    required super.quantity,
    required super.price,
    super.customizations,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      menuItemId: json['menu_item_id'] as String,
      itemName: json['item_name'] as String,
      quantity: json['quantity'] as int,
      price: (json['price'] as num).toDouble(),
      customizations: json['customizations'] != null
          ? List<String>.from(json['customizations'] as List)
          : const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'menu_item_id': menuItemId,
      'item_name': itemName,
      'quantity': quantity,
      'price': price,
      'customizations': customizations,
    };
  }

  factory OrderItemModel.fromEntity(OrderItem item) {
    return OrderItemModel(
      id: item.id,
      orderId: item.orderId,
      menuItemId: item.menuItemId,
      itemName: item.itemName,
      quantity: item.quantity,
      price: item.price,
      customizations: item.customizations,
    );
  }
}

class OrderModel extends Order {
  const OrderModel({
    required super.id,
    required super.userId,
    required super.vendorId,
    required super.restaurantId,
    required super.restaurantName,
    required super.status,
    required super.items,
    required super.subtotal,
    required super.tax,
    required super.deliveryFee,
    required super.total,
    required super.pickupTime,
    required super.pickupDate,
    required super.otpCode,
    required super.qrCode,
    required super.paymentMethod,
    super.isPaid,
    super.specialInstructions,
    required super.createdAt,
    required super.updatedAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final itemsList = json['items'] as List<dynamic>? ?? [];
    
    return OrderModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      vendorId: json['vendor_id'] as String,
      restaurantId: json['restaurant_id'] as String,
      restaurantName: json['restaurant_name'] as String,
      status: OrderStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => OrderStatus.pending,
      ),
      items: itemsList
          .map((item) => OrderItemModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num).toDouble(),
      tax: (json['tax'] as num).toDouble(),
      deliveryFee: (json['delivery_fee'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      pickupTime: DateTime.parse(json['pickup_time'] as String),
      pickupDate: DateTime.parse(json['pickup_date'] as String),
      otpCode: json['otp_code'] as String,
      qrCode: json['qr_code'] as String,
      paymentMethod: PaymentMethod.values.firstWhere(
        (e) => e.name == json['payment_method'],
        orElse: () => PaymentMethod.cash,
      ),
      isPaid: json['is_paid'] == 1 || json['is_paid'] == true,
      specialInstructions: json['special_instructions'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'vendor_id': vendorId,
      'restaurant_id': restaurantId,
      'restaurant_name': restaurantName,
      'status': status.name,
      'items': items.map((item) => OrderItemModel.fromEntity(item).toJson()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'delivery_fee': deliveryFee,
      'total': total,
      'pickup_time': pickupTime.toIso8601String(),
      'pickup_date': pickupDate.toIso8601String(),
      'otp_code': otpCode,
      'qr_code': qrCode,
      'payment_method': paymentMethod.name,
      'is_paid': isPaid ? 1 : 0,
      'special_instructions': specialInstructions,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory OrderModel.fromEntity(Order order) {
    return OrderModel(
      id: order.id,
      userId: order.userId,
      vendorId: order.vendorId,
      restaurantId: order.restaurantId,
      restaurantName: order.restaurantName,
      status: order.status,
      items: order.items,
      subtotal: order.subtotal,
      tax: order.tax,
      deliveryFee: order.deliveryFee,
      total: order.total,
      pickupTime: order.pickupTime,
      pickupDate: order.pickupDate,
      otpCode: order.otpCode,
      qrCode: order.qrCode,
      paymentMethod: order.paymentMethod,
      isPaid: order.isPaid,
      specialInstructions: order.specialInstructions,
      createdAt: order.createdAt,
      updatedAt: order.updatedAt,
    );
  }
}
