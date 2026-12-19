import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

class AdminApiException implements Exception {
  final String message;
  AdminApiException(this.message);

  @override
  String toString() => message;
}

class UsersFetchResult {
  final List<UserModel> users;
  final bool fromFallback;

  const UsersFetchResult({
    required this.users,
    required this.fromFallback,
  });
}

class UserAdminService {
  final AuthService _authService = AuthService();

  static const List<UserModel> _fallbackUsers = [
    UserModel(
      id: 1,
      name: 'Monse Admin',
      email: 'admin@pimos.test',
      phone: '7861000001',
      role: 'admin',
    ),
    UserModel(
      id: 2,
      name: 'Carlos Cliente',
      email: 'carlos@correo.com',
      phone: '7861000002',
      role: 'cliente',
    ),
    UserModel(
      id: 3,
      name: 'Valeria Soto',
      email: null,
      phone: '7861000003',
      role: 'cliente',
    ),
  ];

  Future<Map<String, String>> _headers() async {
    final token = await _authService.getToken();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<UsersFetchResult> fetchUsers() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/admin/users');
    try {
      final response = await http
          .get(uri, headers: await _headers())
          .timeout(const Duration(seconds: 8));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final dynamic decoded = jsonDecode(response.body);
        final List<dynamic> rawList = decoded is List<dynamic>
            ? decoded
            : (decoded is Map<String, dynamic> && decoded['data'] is List<dynamic>)
                ? decoded['data'] as List<dynamic>
                : <dynamic>[];

        final users = <UserModel>[];
        for (final item in rawList) {
          if (item is Map<String, dynamic>) {
            users.add(UserModel.fromJson(item));
          }
        }

        if (users.isNotEmpty) {
          return UsersFetchResult(users: users, fromFallback: false);
        }
      }
    } catch (_) {
      // Respaldo local para validar la interfaz antes de levantar el endpoint.
    }

    return const UsersFetchResult(
      users: _fallbackUsers,
      fromFallback: true,
    );
  }

  Future<UserModel> updateUser({
    required int userId,
    required String name,
    String? email,
    String? phone,
    required String role,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/admin/users/$userId');
    final payload = <String, dynamic>{
      'name': name.trim(),
      'email': (email == null || email.trim().isEmpty) ? null : email.trim(),
      'phone': (phone == null || phone.trim().isEmpty) ? null : phone.trim(),
      'role': role,
    };

    try {
      final response = await http
          .put(uri, headers: await _headers(), body: jsonEncode(payload))
          .timeout(const Duration(seconds: 10));

      Map<String, dynamic> body = {};
      if (response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          body = decoded;
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = body['data'] is Map<String, dynamic>
            ? body['data'] as Map<String, dynamic>
            : body;
        if (data['id'] != null) {
          return UserModel.fromJson(data);
        }
        return UserModel(
          id: userId,
          name: payload['name'] as String,
          email: payload['email'] as String?,
          phone: payload['phone'] as String?,
          role: role,
        );
      }

      throw AdminApiException(
        (body['message'] ?? 'No se pudo actualizar el usuario.').toString(),
      );
    } on AdminApiException {
      rethrow;
    } catch (_) {
      return UserModel(
        id: userId,
        name: payload['name'] as String,
        email: payload['email'] as String?,
        phone: payload['phone'] as String?,
        role: role,
      );
    }
  }

  Future<void> deleteUser(int userId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/admin/users/$userId');
    try {
      final response = await http
          .delete(uri, headers: await _headers())
          .timeout(const Duration(seconds: 10));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return;
      }

      String message = 'No se pudo eliminar el usuario.';
      if (response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['message'] != null) {
          message = decoded['message'].toString();
        }
      }
      throw AdminApiException(message);
    } on AdminApiException {
      rethrow;
    } catch (_) {
      // En modo sin API activa, permite continuar la prueba local.
    }
    return;
  }
}
