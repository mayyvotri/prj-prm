import '../entities/vendor.dart';
import '../entities/menu_item.dart';
import '../entities/restaurant.dart';

abstract class VendorRepository {
  Future<Vendor?> getVendorByUserId(String userId);
  Future<Vendor?> getVendorByEmail(String email);
  Future<Vendor> createVendor({
    required String userId,
    required String businessName,
    required String description,
    required String address,
    required String phone,
    required String email,
  });
  Future<Vendor> updateVendor(Vendor vendor);
  Future<List<Vendor>> getAllVendors();
  Future<List<Vendor>> getPendingVendors();
  Future<Vendor> approveVendor(String vendorId);
  Future<Vendor> rejectVendor(String vendorId);
  Future<Restaurant> createRestaurant({
    required String vendorId,
    required String name,
    required String description,
    required String address,
    required String category,
    String? imageUrl,
  });
  Future<Restaurant> updateRestaurant(Restaurant restaurant);
  Future<MenuItem> createMenuItem({
    required String restaurantId,
    required String name,
    required String description,
    required double price,
    required String category,
    required List<String> customizations,
    String? imageUrl,
  });
  Future<MenuItem> updateMenuItem(MenuItem menuItem);
  Future<void> deleteMenuItem(String itemId);
  Future<void> toggleMenuItemAvailability(String itemId);
}
