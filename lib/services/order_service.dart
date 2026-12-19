import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../state/cart_controller.dart';
import 'auth_service.dart';

class OrderApiException implements Exception {
  final String message;
  OrderApiException(this.message);

  @override
  String toString() => message;
}

enum DeliveryType {
  pickup('pickup', 'Recoger en sucursal'),
  delivery('delivery', 'EnvÃ­o a domicilio');

  final String apiValue;
  final String label;
  const DeliveryType(this.apiValue, this.label);
}

enum PaymentMethod {
  cash('cash', 'Efectivo'),
  cardOnDelivery('card', 'Tarjeta al recibir'),
  transfer('transfer', 'Transferencia');

  final String apiValue;
  final String label;
  const PaymentMethod(this.apiValue, this.label);
}

class OrderReceipt {
  final String orderCode;
  final String status;
  final double total;
  final DeliveryType deliveryType;
  final PaymentMethod paymentMethod;
  final bool fromFallback;

  const OrderReceipt({
    required this.orderCode,
    required this.status,
    required this.total,
    required this.deliveryType,
    required this.paymentMethod,
    required this.fromFallback,
  });

  factory OrderReceipt.fromJson(
    Map<String, dynamic> json, {
    required double fallbackTotal,
    required DeliveryType deliveryType,
    required PaymentMethod paymentMethod,
  }) {
    final dynamic rawId = json['code'] ?? json['folio'] ?? json['id'];
    final String code = rawId != null ? '#$rawId' : 'ORD-LOCAL';
    return OrderReceipt(
      orderCode: code,
      status: (json['status'] ?? 'pendiente').toString(),
      total: double.tryParse((json['total'] ?? '').toString()) ?? fallbackTotal,
      deliveryType: deliveryType,
      paymentMethod: paymentMethod,
      fromFallback: false,
    );
  }
}

class OrderService {
  final AuthService _authService = AuthService();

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

  Future<OrderReceipt> submitOrder({
    required List<CartItem> items,
    required double subtotal,
    required DeliveryType deliveryType,
    required PaymentMethod paymentMethod,
    String? address,
    String? notes,
  }) async {
    final Uri uri = Uri.parse('${ApiConfig.baseUrl}/orders');
    final Map<String, dynamic> payload = <String, dynamic>{
      'delivery_type': deliveryType.apiValue,
      'payment_method': paymentMethod.apiValue,
      'address': deliveryType == DeliveryType.delivery ? address?.trim() : null,
      'notes': (notes == null || notes.trim().isEmpty) ? null : notes.trim(),
      'subtotal': subtotal,
      'items': items
          .map(
            (item) => <String, dynamic>{
              'product_id': item.product.id,
              'name': item.product.name,
              'quantity': item.quantity,
              'unit_price': item.product.price,
            },
          )
          .toList(),
    };

    try {
      final http.Response response = await http
          .post(uri, headers: await _headers(), body: jsonEncode(payload))
          .timeout(const Duration(seconds: 10));

      Map<String, dynamic> body = <String, dynamic>{};
      if (response.body.isNotEmpty) {
        final dynamic decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          body = decoded;
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final Map<String, dynamic> data = body['data'] is Map<String, dynamic>
            ? body['data'] as Map<String, dynamic>
            : body;
        return OrderReceipt.fromJson(
          data,
          fallbackTotal: subtotal,
          deliveryType: deliveryType,
          paymentMethod: paymentMethod,
        );
      }

      if (response.statusCode == 401) {
        throw OrderApiException(
          'Tu sesiÃ³n expirÃ³ o no has iniciado sesiÃ³n. Entra para confirmar.',
        );
      }

      throw OrderApiException(
        (body['message'] ?? 'No se pudo registrar el pedido.').toString(),
      );
    } on OrderApiException {
      rethrow;
    } catch (_) {
      final String shortCode =
          'DEMO-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
      return OrderReceipt(
        orderCode: shortCode,
        status: 'pendiente (demo)',
        total: subtotal,
        deliveryType: deliveryType,
        paymentMethod: paymentMethod,
        fromFallback: true,
      );
    }
  }
}
