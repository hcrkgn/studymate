import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import 'api_client.dart';
import 'api_exception.dart';
import 'token_storage.dart';

/// Manages authentication state, JWT token lifecycle, and current user profile.
class AuthService extends ChangeNotifier {
  final TokenStorage _tokenStorage;
  late final ApiClient apiClient;

  String? _token;
  UserModel? _currentUser;
  bool _isInitializing = true;
  bool _isBusy = false;

  AuthService({TokenStorage? tokenStorage})
      : _tokenStorage = tokenStorage ?? TokenStorage() {
    apiClient = ApiClient(
      tokenProvider: () => _token,
      onUnauthorized: () {
        // Automatically clear session when server rejects an expired/invalid JWT
        logout();
      },
    );
  }

  String? get token => _token;
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _token != null && _currentUser != null;
  bool get isInitializing => _isInitializing;
  bool get isBusy => _isBusy;

  /// Restores saved session on app start and verifies token against /api/auth/me.
  Future<void> restoreSession() async {
    _isInitializing = true;
    notifyListeners();

    try {
      final savedToken = await _tokenStorage.readToken();
      final savedUser = await _tokenStorage.readUser();

      if (savedToken != null && savedToken.isNotEmpty) {
        _token = savedToken;
        _currentUser = savedUser;

        try {
          final data = await apiClient.get('/auth/me');
          final userJson = data['user'];
          if (userJson is Map<String, dynamic>) {
            final freshUser = UserModel.fromJson(userJson);
            _currentUser = freshUser;
            await _tokenStorage.saveUser(freshUser);
          } else {
            await _clearLocalSession();
          }
        } on ApiException catch (e) {
          if (e.isUnauthorized) {
            await _clearLocalSession();
          }
          // If backend is temporarily offline, keep cached user so UI can show retry
        } catch (_) {
          await _clearLocalSession();
        }
      }
    } catch (_) {
      await _clearLocalSession();
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String department,
  }) async {
    _setBusy(true);
    try {
      final data = await apiClient.post(
        '/auth/register',
        body: {
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          'department': department.trim(),
        },
      );
      await _applyAuthResponse(data);
    } finally {
      _setBusy(false);
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _setBusy(true);
    try {
      final data = await apiClient.post(
        '/auth/login',
        body: {
          'email': email.trim(),
          'password': password,
        },
      );
      await _applyAuthResponse(data);
    } finally {
      _setBusy(false);
    }
  }

  Future<void> updateProfile({
    required String name,
    required String department,
  }) async {
    _setBusy(true);
    try {
      final data = await apiClient.put(
        '/auth/me',
        body: {
          'name': name.trim(),
          'department': department.trim(),
        },
      );
      final updated = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      _currentUser = updated;
      await _tokenStorage.saveUser(updated);
      notifyListeners();
    } finally {
      _setBusy(false);
    }
  }

  Future<void> logout() async {
    await _clearLocalSession();
    notifyListeners();
  }

  Future<void> _applyAuthResponse(Map<String, dynamic> data) async {
    final token = (data['token'] ?? '').toString();
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    _token = token;
    _currentUser = user;
    await _tokenStorage.saveSession(token: token, user: user);
    notifyListeners();
  }

  Future<void> _clearLocalSession() async {
    _token = null;
    _currentUser = null;
    await _tokenStorage.clearSession();
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
}
