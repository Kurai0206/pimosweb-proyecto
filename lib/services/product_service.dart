import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/product_model.dart';

class MenuFetchResult {
  final List<ProductModel> products;
  final bool fromFallback;

  const MenuFetchResult({
    required this.products,
    required this.fromFallback,
  });
}

class ProductService {
  static const List<ProductModel> _fallbackProducts = [
    ProductModel(
      id: 1,
      name: 'Alitas Clásicas (10 pzas)',
      description:
          'Crujientes al horno/freidora con salsa a elegir: BBQ, Búfalo o Mango Habanero.',
      price: 145.0,
      category: 'Alitas',
    ),
    ProductModel(
      id: 2,
      name: 'Alitas Lemon Pepper (12 pzas)',
      description:
          'Sazonadas con limón y pimienta negra, acompañadas de aderezo ranch.',
      price: 165.0,
      category: 'Alitas',
    ),
    ProductModel(
      id: 3,
      name: "Pimo's Burger Doble",
      description:
          'Doble carne a la plancha, queso cheddar, tocino crujiente y aderezo especial.',
      price: 138.0,
      category: 'Hamburguesas',
    ),
    ProductModel(
      id: 4,
      name: 'Crispy Chicken Burger',
      description:
          'Pechuga empanizada dorada, ensalada fresca y mayonesa de ajo.',
      price: 122.0,
      category: 'Hamburguesas',
    ),
    ProductModel(
      id: 5,
      name: 'Boneless 250g',
      description:
          'Trozos de pechuga sin hueso bañados en tu salsa favorita con bastones de apio.',
      price: 118.0,
      category: 'Boneless',
    ),
    ProductModel(
      id: 6,
      name: "Combo Pareja Pimo's",
      description:
          '1 hamburguesa clásica + 8 alitas + papas a la francesa grandes.',
      price: 259.0,
      category: 'Combos',
    ),
  ];

  Future<MenuFetchResult> fetchMenu() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/menu');
    try {
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 8));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final dynamic decoded = jsonDecode(response.body);
        final List<dynamic> rawList = decoded is List<dynamic>
            ? decoded
            : (decoded is Map<String, dynamic> &&
                    decoded['data'] is List<dynamic>)
                ? decoded['data'] as List<dynamic>
                : <dynamic>[];

        final List<ProductModel> products = <ProductModel>[];
        for (final item in rawList) {
          if (item is Map<String, dynamic>) {
            products.add(ProductModel.fromJson(item));
          }
        }

        final availableProducts =
            products.where((ProductModel p) => p.isAvailable).toList();

        if (availableProducts.isNotEmpty) {
          return MenuFetchResult(
            products: availableProducts,
            fromFallback: false,
          );
        }
      }
    } catch (_) {
      // Fallback local para seguir probando la UI sin bloquear el desarrollo.
    }

    return const MenuFetchResult(
      products: _fallbackProducts,
      fromFallback: true,
    );
  }
}