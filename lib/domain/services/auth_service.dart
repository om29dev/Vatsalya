import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maternal_infant_care/core/constants/env.dart';

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

class AppUser {
  final String id;
  final String? email;
  final Map<String, dynamic>? userMetadata;

  const AppUser({
    required this.id,
    this.email,
    this.userMetadata,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id']?.toString() ?? '',
      email: json['email'] as String?,
      userMetadata: json['userMetadata'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['userMetadata'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'userMetadata': userMetadata,
      };
}

class AppSession {
  final String accessToken;
  final AppUser user;

  const AppSession({
    required this.accessToken,
    required this.user,
  });

  factory AppSession.fromJson(Map<String, dynamic> json) {
    return AppSession(
      accessToken: json['accessToken'] as String,
      user: AppUser.fromJson(Map<String, dynamic>.from(json['user'])),
    );
  }

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        'user': user.toJson(),
      };
}

class AppAuthState {
  final AppSession? session;
  const AppAuthState(this.session);
}

class AuthResponse {
  final AppSession? session;
  final AppUser? user;
  const AuthResponse({this.session, this.user});
}

class UserResponse {
  final AppUser? user;
  const UserResponse({this.user});
}

class AuthService {
  static final AuthService instance = AuthService._internal();
  factory AuthService() => instance;
  AuthService._internal();

  static const String _sessionPrefKey = 'vatsalya_auth_session';
  final StreamController<AppAuthState> _authStateController =
      StreamController<AppAuthState>.broadcast();

  AppSession? _currentSession;

  AppSession? get currentSession => _currentSession;
  AppUser? get currentUser => _currentSession?.user;
  Stream<AppAuthState> get authStateChanges => _authStateController.stream;

  String get _baseUrl => Env.apiBaseUrl;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionPrefKey);
    if (raw == null || raw.isEmpty) {
      _currentSession = null;
      _authStateController.add(const AppAuthState(null));
      return;
    }

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _currentSession = AppSession.fromJson(decoded);
      _authStateController.add(AppAuthState(_currentSession));
    } catch (_) {
      await prefs.remove(_sessionPrefKey);
      _currentSession = null;
      _authStateController.add(const AppAuthState(null));
    }
  }

  Future<void> _saveSession(AppSession? session) async {
    _currentSession = session;
    final prefs = await SharedPreferences.getInstance();
    if (session == null) {
      await prefs.remove(_sessionPrefKey);
    } else {
      await prefs.setString(_sessionPrefKey, jsonEncode(session.toJson()));
    }
    _authStateController.add(AppAuthState(session));
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'data': data ?? {},
      }),
    );

    final body = _decodeBody(response.body);
    if (response.statusCode >= 400) {
      throw AuthException(body['message']?.toString() ?? 'Sign up failed');
    }

    final user = AppUser.fromJson(Map<String, dynamic>.from(body['user']));
    final session = AppSession(
      accessToken: body['token'] as String,
      user: user,
    );
    await _saveSession(session);
    return AuthResponse(session: session, user: user);
  }

  Future<AuthResponse> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final body = _decodeBody(response.body);
    if (response.statusCode >= 400) {
      throw AuthException(body['message']?.toString() ?? 'Login failed');
    }

    final user = AppUser.fromJson(Map<String, dynamic>.from(body['user']));
    final session = AppSession(
      accessToken: body['token'] as String,
      user: user,
    );
    await _saveSession(session);
    return AuthResponse(session: session, user: user);
  }

  Future<void> signOut() async {
    try {
      await http.post(Uri.parse('$_baseUrl/auth/logout'));
    } catch (_) {}
    await _saveSession(null);
  }

  Future<UserResponse> updateUserMetadata(Map<String, dynamic> data) async {
    final token = _currentSession?.accessToken;
    if (token == null) {
      throw const AuthException('Not authenticated');
    }

    final response = await http.patch(
      Uri.parse('$_baseUrl/auth/user'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'data': data}),
    );

    final body = _decodeBody(response.body);
    if (response.statusCode >= 400) {
      throw AuthException(body['message']?.toString() ?? 'Update failed');
    }

    final user = AppUser.fromJson(Map<String, dynamic>.from(body['user']));
    await _saveSession(AppSession(accessToken: token, user: user));
    return UserResponse(user: user);
  }

  Future<UserResponse> updatePassword(String newPassword) async {
    final token = _currentSession?.accessToken;
    if (token == null) {
      throw const AuthException('Not authenticated');
    }

    final response = await http.patch(
      Uri.parse('$_baseUrl/auth/user'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'password': newPassword}),
    );

    final body = _decodeBody(response.body);
    if (response.statusCode >= 400) {
      throw AuthException(body['message']?.toString() ?? 'Password update failed');
    }

    final user = AppUser.fromJson(Map<String, dynamic>.from(body['user']));
    await _saveSession(AppSession(accessToken: token, user: user));
    return UserResponse(user: user);
  }

  Map<String, dynamic> _decodeBody(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return {};
  }
}
