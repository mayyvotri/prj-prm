import '../entities/order.dart';
import '../entities/cart.dart';

abstract class OrderRepository {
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
  });
  Future<List<Order>> getUserOrders(String userId);
  Future<List<Order>> getVendorOrders(String vendorId);
  Future<Order?> getOrderById(String orderId);
  Future<Order> updateOrderStatus(String orderId, OrderStatus status);
  Future<bool> verifyPickup(String orderId, String otpCode);
  Future<Order> cancelOrder(String orderId);
  Future<List<Order>> getAllOrders();
}
