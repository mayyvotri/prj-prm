import 'package:uuid/uuid.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/menu_item.dart';
import '../../domain/repositories/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  final _uuid = const Uuid();
  
  // In-memory cart storage (client-side only)
  final Map<String, Cart> _carts = {};

  CartRepositoryImpl();

  @override
  Future<Cart> getCart(String userId) async {
    return _carts[userId] ?? Cart(
      id: _uuid.v4(),
      userId: userId,
      items: [],
    );
  }

  @override
  Future<Cart> addToCart(
    String userId,
    MenuItem menuItem,
    int quantity,
    List<String> customizations,
  ) async {
    final cart = _carts[userId] ?? Cart(
      id: _uuid.v4(),
      userId: userId,
      items: [],
    );

    // Check if item already exists in cart
    final existingIndex = cart.items.indexWhere(
      (item) => item.menuItem.id == menuItem.id,
    );

    List<CartItem> updatedItems;
    
    if (existingIndex != -1) {
      // Update quantity
      updatedItems = List.from(cart.items);
      updatedItems[existingIndex] = updatedItems[existingIndex].copyWith(
        quantity: updatedItems[existingIndex].quantity + quantity,
      );
    } else {
      // Add new item
      final newItem = CartItem(
        id: _uuid.v4(),
        menuItem: menuItem,
        quantity: quantity,
        selectedCustomizations: customizations,
      );
      updatedItems = [...cart.items, newItem];
    }

    final updatedCart = cart.copyWith(
      items: updatedItems,
      restaurantId: menuItem.restaurantId,
    );

    _carts[userId] = updatedCart;
    return updatedCart;
  }

  @override
  Future<Cart> updateCartItemQuantity(String cartItemId, int quantity) async {
    for (final userId in _carts.keys) {
      final cart = _carts[userId]!;
      final index = cart.items.indexWhere((item) => item.id == cartItemId);
      
      if (index != -1) {
        if (quantity <= 0) {
          // Remove item
          final updatedItems = List<CartItem>.from(cart.items)..removeAt(index);
          _carts[userId] = cart.copyWith(items: updatedItems);
        } else {
          // Update quantity
          final updatedItems = List<CartItem>.from(cart.items);
          updatedItems[index] = updatedItems[index].copyWith(quantity: quantity);
          _carts[userId] = cart.copyWith(items: updatedItems);
        }
        return _carts[userId]!;
      }
    }

    throw Exception('Cart item not found');
  }

  @override
  Future<Cart> removeFromCart(String cartItemId) async {
    for (final userId in _carts.keys) {
      final cart = _carts[userId]!;
      final index = cart.items.indexWhere((item) => item.id == cartItemId);
      
      if (index != -1) {
        final updatedItems = List<CartItem>.from(cart.items)..removeAt(index);
        _carts[userId] = cart.copyWith(items: updatedItems);
        return _carts[userId]!;
      }
    }

    throw Exception('Cart item not found');
  }

  @override
  Future<Cart> clearCart(String userId) async {
    _carts[userId] = Cart(
      id: _uuid.v4(),
      userId: userId,
      items: [],
    );
    return _carts[userId]!;
  }

  @override
  Future<Cart> applyPromoCode(String userId, String promoCode) async {
    final cart = _carts[userId];
    if (cart == null) {
      throw Exception('Cart not found');
    }

    // Simulate promo code validation
    double discount = 0;
    if (promoCode.toUpperCase() == 'SAVE10') {
      discount = cart.subtotal * 0.1;
    } else if (promoCode.toUpperCase() == 'SAVE20') {
      discount = cart.subtotal * 0.2;
    } else {
      throw Exception('Invalid promo code');
    }

    return cart.copyWith(
      promoCode: promoCode,
      discount: discount,
    );
  }

  @override
  Future<double> calculateTotal(String userId) async {
    final cart = _carts[userId];
    if (cart == null) return 0;
    return cart.total;
  }
}
