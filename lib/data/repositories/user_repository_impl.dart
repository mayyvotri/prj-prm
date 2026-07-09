import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  final SupabaseClient _supabaseClient;

  UserRepositoryImpl(this._supabaseClient);

  @override
  Future<List<User>> getAllUsers() async {
    final response = await _supabaseClient
        .from('profiles')
        .select()
        .order('created_at', ascending: false);
    
    return response.map((json) => _userFromJson(json)).toList();
  }

  @override
  Future<User?> getUserById(String userId) async {
    final response = await _supabaseClient
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    
    if (response == null) return null;
    return _userFromJson(response);
  }

  @override
  Future<User> updateUser(User user) async {
    final userData = {
      'full_name': user.fullName,
      'phone': user.phone,
      'avatar_url': user.avatarUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _supabaseClient
        .from('profiles')
        .update(userData)
        .eq('id', user.id);
    
    final response = await _supabaseClient
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();
    
    return _userFromJson(response);
  }

  @override
  Future<void> suspendUser(String userId) async {
    await _supabaseClient
        .from('profiles')
        .update({
          'is_active': false,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', userId);
  }

  @override
  Future<void> activateUser(String userId) async {
    await _supabaseClient
        .from('profiles')
        .update({
          'is_active': true,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', userId);
  }

  @override
  Future<List<User>> searchUsers(String query) async {
    final response = await _supabaseClient
        .from('profiles')
        .select()
        .or('full_name.ilike.%$query%,email.ilike.%$query%');
    
    return response.map((json) => _userFromJson(json)).toList();
  }

  User _userFromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String? ?? '',
      phone: json['phone'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      role: UserRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => UserRole.customer,
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      isActive: json['is_active'] == 1 || json['is_active'] == true,
    );
  }
}
