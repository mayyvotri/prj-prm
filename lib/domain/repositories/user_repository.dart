import '../entities/user.dart';

abstract class UserRepository {
  Future<List<User>> getAllUsers();
  Future<User?> getUserById(String userId);
  Future<User> updateUser(User user);
  Future<void> suspendUser(String userId);
  Future<void> activateUser(String userId);
  Future<List<User>> searchUsers(String query);
}
