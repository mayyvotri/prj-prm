import '../entities/cart.dart';
import '../entities/menu_item.dart';

abstract class CartRepository {
  Future<Cart> getCart(String userId);
  Future<Cart> addToCart(String userId, MenuItem menuItem, int quantity, List<String> customizations);
  Future<Cart> updateCartItemQuantity(String cartItemId, int quantity);
  Future<Cart> removeFromCart(String cartItemId);
  Future<Cart> clearCart(String userId);
  Future<Cart> applyPromoCode(String userId, String promoCode);
  Future<double> calculateTotal(String userId);
}
