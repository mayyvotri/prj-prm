import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> getCurrentUser();
  Future<User> login(String email, String password);
  Future<User> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    UserRole role = UserRole.customer,
  });
  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<void> forgotPassword(String email);
  Future<void> resetPassword(String email, String token, String newPassword);
  Future<User> updateProfile(User user);
  Future<String> getToken();
}
