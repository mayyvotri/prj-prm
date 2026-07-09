import 'package:equatable/equatable.dart';

enum OrderStatus {
  pending,
  confirmed,
  preparing,
  ready,
  pickedUp,
  completed,
  cancelled,
}

enum PaymentMethod {
  cash,
  creditCard,
  digitalWallet,
}

class OrderItem extends Equatable {
  final String id;
  final String orderId;
  final String? menuItemId;
  final String itemName;
  final int quantity;
  final double price;
  final List<String> customizations;

  const OrderItem({
    required this.id,
    required this.orderId,
    this.menuItemId,
    required this.itemName,
    required this.quantity,
    required this.price,
    this.customizations = const [],
  });

  double get totalPrice => price * quantity;

  @override
  List<Object?> get props => [id, orderId, menuItemId, itemName, quantity, price, customizations];
}

class Order extends Equatable {
  final String id;
  final String? userId;
  final String? vendorId;
  final String? restaurantId;
  final String restaurantName;
  final OrderStatus status;
  final List<OrderItem> items;
  final double subtotal;
  final double tax;
  final double deliveryFee;
  final double total;
  final DateTime pickupTime;
  final DateTime pickupDate;
  final String otpCode;
  final String qrCode;
  final PaymentMethod paymentMethod;
  final bool isPaid;
  final String? specialInstructions;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Order({
    required this.id,
    this.userId,
    this.vendorId,
    this.restaurantId,
    required this.restaurantName,
    required this.status,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.deliveryFee,
    required this.total,
    required this.pickupTime,
    required this.pickupDate,
    required this.otpCode,
    required this.qrCode,
    required this.paymentMethod,
    this.isPaid = false,
    this.specialInstructions,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get canCancel =>
      status == OrderStatus.pending || status == OrderStatus.confirmed;

  String get statusText {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready for Pickup';
      case OrderStatus.pickedUp:
        return 'Picked Up';
      case OrderStatus.completed:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  Order copyWith({
    String? id,
    String? userId,
    String? vendorId,
    String? restaurantId,
    String? restaurantName,
    OrderStatus? status,
    List<OrderItem>? items,
    double? subtotal,
    double? tax,
    double? deliveryFee,
    double? total,
    DateTime? pickupTime,
    DateTime? pickupDate,
    String? otpCode,
    String? qrCode,
    PaymentMethod? paymentMethod,
    bool? isPaid,
    String? specialInstructions,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      vendorId: vendorId ?? this.vendorId,
      restaurantId: restaurantId ?? this.restaurantId,
      restaurantName: restaurantName ?? this.restaurantName,
      status: status ?? this.status,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      total: total ?? this.total,
      pickupTime: pickupTime ?? this.pickupTime,
      pickupDate: pickupDate ?? this.pickupDate,
      otpCode: otpCode ?? this.otpCode,
      qrCode: qrCode ?? this.qrCode,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isPaid: isPaid ?? this.isPaid,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        vendorId,
        restaurantId,
        restaurantName,
        status,
        items,
        subtotal,
        tax,
        deliveryFee,
        total,
        pickupTime,
        pickupDate,
        otpCode,
        qrCode,
        paymentMethod,
        isPaid,
        specialInstructions,
        createdAt,
        updatedAt,
      ];
}
