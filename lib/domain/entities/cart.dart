import 'package:equatable/equatable.dart';
import 'menu_item.dart';

class CartItem extends Equatable {
  final String id;
  final MenuItem menuItem;
  final int quantity;
  final List<String> selectedCustomizations;
  final String? specialInstructions;

  const CartItem({
    required this.id,
    required this.menuItem,
    required this.quantity,
    this.selectedCustomizations = const [],
    this.specialInstructions,
  });

  double get totalPrice => menuItem.effectivePrice * quantity;

  CartItem copyWith({
    String? id,
    MenuItem? menuItem,
    int? quantity,
    List<String>? selectedCustomizations,
    String? specialInstructions,
  }) {
    return CartItem(
      id: id ?? this.id,
      menuItem: menuItem ?? this.menuItem,
      quantity: quantity ?? this.quantity,
      selectedCustomizations: selectedCustomizations ?? this.selectedCustomizations,
      specialInstructions: specialInstructions ?? this.specialInstructions,
    );
  }

  @override
  List<Object?> get props => [id, menuItem, quantity, selectedCustomizations, specialInstructions];
}

class Cart extends Equatable {
  final String id;
  final String userId;
  final List<CartItem> items;
  final String? restaurantId;
  final String? promoCode;
  final double discount;

  const Cart({
    required this.id,
    required this.userId,
    required this.items,
    this.restaurantId,
    this.promoCode,
    this.discount = 0,
  });

  double get subtotal => items.fold(0, (sum, item) => sum + item.totalPrice);

  double get tax => subtotal * 0.1;

  double get deliveryFee => subtotal >= 50 ? 0 : 5;

  double get total => subtotal + tax + deliveryFee - discount;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => items.isEmpty;

  Cart copyWith({
    String? id,
    String? userId,
    List<CartItem>? items,
    String? restaurantId,
    String? promoCode,
    double? discount,
  }) {
    return Cart(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      restaurantId: restaurantId ?? this.restaurantId,
      promoCode: promoCode ?? this.promoCode,
      discount: discount ?? this.discount,
    );
  }

  @override
  List<Object?> get props => [id, userId, items, restaurantId, promoCode, discount];
}
