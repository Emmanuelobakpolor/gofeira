import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// An error from the Gofeira API, with a message that is safe to show.
class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as int,
    email: json['email'] as String,
    fullName: json['full_name'] as String,
    role: json['role'] as String,
  );

  final int id;
  final String email;
  final String fullName;
  final String role;
}

/// The signed-in user and tokens, plus values that must carry between the
/// steps of signup and password reset.
class AuthSession {
  AuthSession._();

  static AuthUser? user;
  static String? accessToken;
  static String? refreshToken;

  /// Proof that the emailed code was verified; consumed by the next step.
  static String? pendingToken;

  static bool get signedIn => accessToken != null;

  static void clear() {
    user = null;
    accessToken = null;
    refreshToken = null;
    pendingToken = null;
  }
}

enum OtpKind { signup, reset }

/// Client for the Django auth endpoints in `backend/`.
///
/// Override the server with `--dart-define=API_URL=https://host/api`.
class AuthApi {
  AuthApi._();

  static const _override = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    // The Android emulator reaches the host machine at 10.0.2.2.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  static Future<Map<String, dynamic>> _post(
    String path,
    Map<String, Object?> body,
  ) async {
    final http.Response res;
    try {
      res = await http
          .post(
            Uri.parse('$baseUrl/auth/$path'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
    } catch (_) {
      throw const ApiException(
        'Can’t reach the server. Check your connection.',
      );
    }
    Object? data;
    try {
      data = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      data = null;
    }
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return data is Map<String, dynamic> ? data : <String, dynamic>{};
    }
    throw ApiException(_messageFrom(data));
  }

  /// Reads a DRF error body: `{detail}` or `{field: [messages]}`.
  static String _messageFrom(Object? data) {
    if (data is Map) {
      final detail = data['detail'];
      if (detail is String) return detail;
      for (final v in data.values) {
        if (v is List && v.isNotEmpty && v.first is String) {
          return v.first as String;
        }
        if (v is String) return v;
      }
    }
    return 'Something went wrong. Please try again.';
  }

  static void _startSession(Map<String, dynamic> data) {
    AuthSession.accessToken = data['access'] as String;
    AuthSession.refreshToken = data['refresh'] as String;
    AuthSession.user = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    AuthSession.pendingToken = null;
  }

  static Future<void> signup({
    required String fullName,
    required String email,
    String role = 'buyer',
  }) => _post('signup/', {'full_name': fullName, 'email': email, 'role': role});

  static Future<void> resendCode(String email, OtpKind kind) =>
      _post('otp/resend/', {'email': email, 'purpose': kind.name});

  /// Checks the code and stores the resulting token for the next step.
  static Future<void> verifyCode(
    String email,
    OtpKind kind,
    String code,
  ) async {
    final data = await _post('otp/verify/', {
      'email': email,
      'purpose': kind.name,
      'code': code,
    });
    AuthSession.pendingToken = data['token'] as String;
  }

  /// Finishes signup and signs the user in.
  static Future<void> setPassword(String password) async {
    final data = await _post('password/set/', {
      'token': AuthSession.pendingToken,
      'password': password,
    });
    _startSession(data);
  }

  static Future<void> login(String email, String password) async {
    final data = await _post('login/', {'email': email, 'password': password});
    _startSession(data);
  }

  static Future<void> forgotPassword(String email) =>
      _post('password/forgot/', {'email': email});

  static Future<void> resetPassword(String password) async {
    await _post('password/reset/', {
      'token': AuthSession.pendingToken,
      'password': password,
    });
    AuthSession.pendingToken = null;
  }
}
