import 'package:supabase_flutter/supabase_flutter.dart' hide User, LocalStorage;
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local/local_storage.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final LocalStorage _localStorage;
  final SupabaseClient _supabaseClient;

  User? _currentUser;

  AuthRepositoryImpl(this._localStorage, this._supabaseClient);

  @override
  Future<User?> getCurrentUser() async {
    if (_currentUser != null) return _currentUser;

    final session = _supabaseClient.auth.currentSession;
    final user = session?.user;
    if (user != null) {
      final profileData = await _supabaseClient
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (profileData != null) {
        _currentUser = UserModel.fromJson(profileData);
        return _currentUser;
      }
    }
    return null;
  }

  @override
  Future<User> login(String email, String password) async {
    final response = await _supabaseClient.auth.signInWithPassword(
      email: email,
      password: password,
    );

    if (response.user == null) {
      throw Exception('Invalid credentials');
    }

    // Profile sẽ được tạo tự động bởi trigger
    final profileData = await _supabaseClient
        .from('profiles')
        .select()
        .eq('id', response.user!.id)
        .single();

    _currentUser = UserModel.fromJson(profileData);

    await _localStorage.saveToken(response.session?.accessToken ?? '');
    await _localStorage.saveUser((_currentUser as UserModel).toJson());
    await _localStorage.saveRole(_currentUser!.role);

    return _currentUser!;
  }

  @override
  Future<User> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    UserRole role = UserRole.customer,
  }) async {
    // Sign up via Supabase Auth
    final response = await _supabaseClient.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'phone': phone,
        'role': role.name,
      },
    );

    if (response.user == null) {
      throw Exception('Registration failed');
    }

    // Trigger tự động tạo profile, chờ một chút rồi fetch
    await Future.delayed(const Duration(milliseconds: 500));

    final profileData = await _supabaseClient
        .from('profiles')
        .select()
        .eq('id', response.user!.id)
        .single();

    final newUser = UserModel.fromJson(profileData);
    _currentUser = newUser;

    await _localStorage.saveToken(response.session?.accessToken ?? '');
    await _localStorage.saveUser(newUser.toJson());
    await _localStorage.saveRole(newUser.role);

    return newUser;
  }

  @override
  Future<void> logout() async {
    await _supabaseClient.auth.signOut();
    _currentUser = null;
    await _localStorage.clearAll();
  }

  @override
  Future<bool> isLoggedIn() async {
    return _localStorage.isLoggedIn();
  }

  @override
  Future<void> forgotPassword(String email) async {
    await _supabaseClient.auth.resetPasswordForEmail(email);
  }

  @override
  Future<void> resetPassword(String email, String token, String newPassword) async {
    // Supabase tự xử lý reset password qua email
  }

  @override
  Future<User> updateProfile(User user) async {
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

    _currentUser = UserModel.fromJson(response);
    await _localStorage.saveUser((_currentUser as UserModel).toJson());

    return _currentUser!;
  }

  @override
  Future<String> getToken() async {
    return _localStorage.getToken() ?? '';
  }
}
