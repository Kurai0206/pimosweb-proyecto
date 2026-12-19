import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/product_model.dart';
import 'auth_service.dart';
import 'user_admin_service.dart';

class ProductsFetchResult {
  final List<ProductModel> products;
  final bool fromFallback;

  const ProductsFetchResult({
    required this.products,
    required this.fromFallback,
  });
}

class ProductAdminService {
  final AuthService _authService = AuthService();

  static const List<ProductModel> _fallbackProducts = [
    ProductModel(
      id: 1,
      name: 'Alitas ClÃ¡sicas (10 pzas)',
      description: 'Crujientes al momento, baÃ±adas en salsa a elegir.',
      price: 149.0,
      category: 'Alitas',
      isAvailable: true,
    ),
    ProductModel(
      id: 2,
      name: 'Boneless BBQ (250g)',
      description: 'Trozos de pechuga sin hueso con aderezo ranch.',
      price: 129.0,
      category: 'Boneless',
      isAvailable: true,
    ),
    ProductModel(
      id: 3,
      name: "Hamburguesa Pimo's Doble",
      description: 'Doble carne a la plancha, queso cheddar y tocino.',
      price: 135.0,
      category: 'Hamburguesas',
      isAvailable: true,
    ),
    ProductModel(
      id: 4,
      name: 'Combo Pareja Pimo\'s',
      description: '20 alitas, papas a la francesa y 2 bebidas.',
      price: 299.0,
      category: 'Combos',
      isAvailable: true,
    ),
  ];

  Future<Map<String, String>> _headers() async {
    final String? token = await _authService.getToken();
    final Map<String, String> headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<ProductsFetchResult> fetchProducts() async {
    final Uri uri = Uri.parse('${ApiConfig.baseUrl}/admin/products');
    try {
      final http.Response response = await http
          .get(uri, headers: await _headers())
          .timeout(const Duration(seconds: 8));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final dynamic decoded = jsonDecode(response.body);
        final List<dynamic> rawList = decoded is List<dynamic>
            ? decoded
            : (decoded is Map<String, dynamic> &&
                    decoded['data'] is List<dynamic>)
                ? decoded['data'] as List<dynamic>
                : <dynamic>[];

        final List<ProductModel> list = <ProductModel>[];
        for (final dynamic item in rawList) {
          if (item is Map<String, dynamic>) {
            list.add(ProductModel.fromJson(item));
          }
        }
        if (list.isNotEmpty) {
          return ProductsFetchResult(products: list, fromFallback: false);
        }
      }
    } catch (_) {
      // Fallback local para trabajar sin backend activo.
    }
    return const ProductsFetchResult(
      products: _fallbackProducts,
      fromFallback: true,
    );
  }

  Future<ProductModel> createProduct({
    required String name,
    required String category,
    required double price,
    required String description,
    String? imageUrl,
    required bool isAvailable,
  }) async {
    final Uri uri = Uri.parse('${ApiConfig.baseUrl}/admin/products');
    final Map<String, dynamic> payload = <String, dynamic>{
      'name': name.trim(),
      'category': category.trim(),
      'price': price,
      'description': description.trim(),
      'image_url': (imageUrl == null || imageUrl.trim().isEmpty)
          ? null
          : imageUrl.trim(),
      'is_available': isAvailable,
    };

    try {
      final http.Response response = await http
          .post(uri, headers: await _headers(), body: jsonEncode(payload))
          .timeout(const Duration(seconds: 10));

      Map<String, dynamic> body = <String, dynamic>{};
      if (response.body.isNotEmpty) {
        final dynamic decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) body = decoded;
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final dynamic data =
            body['data'] is Map<String, dynamic> ? body['data'] : body;
        if (data is Map<String, dynamic> && data['id'] != null) {
          return ProductModel.fromJson(data);
        }
      }
      throw AdminApiException(
        (body['message'] ?? 'No se pudo crear el producto.').toString(),
      );
    } on AdminApiException {
      rethrow;
    } catch (_) {
      return ProductModel(
        id: DateTime.now().millisecondsSinceEpoch,
        name: payload['name'] as String,
        description: payload['description'] as String,
        price: price,
        category: payload['category'] as String,
        imageUrl: payload['image_url'] as String?,
        isAvailable: isAvailable,
      );
    }
  }

  Future<ProductModel> updateProduct({
    required int productId,
    required String name,
    required String category,
    required double price,
    required String description,
    String? imageUrl,
    required bool isAvailable,
  }) async {
    final Uri uri = Uri.parse('${ApiConfig.baseUrl}/admin/products/$productId');
    final Map<String, dynamic> payload = <String, dynamic>{
      'name': name.trim(),
      'category': category.trim(),
      'price': price,
      'description': description.trim(),
      'image_url': (imageUrl == null || imageUrl.trim().isEmpty)
          ? null
          : imageUrl.trim(),
      'is_available': isAvailable,
    };

    try {
      final http.Response response = await http
          .put(uri, headers: await _headers(), body: jsonEncode(payload))
          .timeout(const Duration(seconds: 10));

      Map<String, dynamic> body = <String, dynamic>{};
      if (response.body.isNotEmpty) {
        final dynamic decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) body = decoded;
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final dynamic data =
            body['data'] is Map<String, dynamic> ? body['data'] : body;
        if (data is Map<String, dynamic> && data['id'] != null) {
          return ProductModel.fromJson(data);
        }
      }
      throw AdminApiException(
        (body['message'] ?? 'No se pudo actualizar el producto.').toString(),
      );
    } on AdminApiException {
      rethrow;
    } catch (_) {
      return ProductModel(
        id: productId,
        name: payload['name'] as String,
        description: payload['description'] as String,
        price: price,
        category: payload['category'] as String,
        imageUrl: payload['image_url'] as String?,
        isAvailable: isAvailable,
      );
    }
  }

  Future<void> deleteProduct(int productId) async {
    final Uri uri = Uri.parse('${ApiConfig.baseUrl}/admin/products/$productId');
    try {
      final http.Response response = await http
          .delete(uri, headers: await _headers())
          .timeout(const Duration(seconds: 10));

      if (response.statusCode >= 200 && response.statusCode < 300) return;

      String message = 'No se pudo eliminar el producto.';
      if (response.body.isNotEmpty) {
        final dynamic decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['message'] != null) {
          message = decoded['message'].toString();
        }
      }
      throw AdminApiException(message);
    } on AdminApiException {
      rethrow;
    } catch (_) {
      // Permite continuar la prueba local sin backend activo.
    }
  }
}
