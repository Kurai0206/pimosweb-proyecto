import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/order_service.dart';
import '../state/cart_controller.dart';

class CheckoutScreen extends StatefulWidget {
  final CartController cartController;
  final UserModel? currentUser;

  const CheckoutScreen({
    super.key,
    required this.cartController,
    this.currentUser,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final OrderService _orderService = OrderService();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  DeliveryType _deliveryType = DeliveryType.pickup;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  bool _submitting = false;

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _confirmOrder() async {
    if (_submitting) return;
    if (_deliveryType == DeliveryType.delivery &&
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final List<CartItem> items = widget.cartController.items;
    if (items.isEmpty) return;

    setState(() => _submitting = true);
    try {
      final OrderReceipt receipt = await _orderService.submitOrder(
        items: items,
        subtotal: widget.cartController.subtotal,
        deliveryType: _deliveryType,
        paymentMethod: _paymentMethod,
        address: _addressController.text,
        notes: _notesController.text,
      );

      widget.cartController.clear();
      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF151922),
          title: const Text('¡Pedido enviado!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Folio: ${receipt.orderCode}'),
              Text('Estado: ${receipt.status}'),
              Text('Entrega: ${receipt.deliveryType.label}'),
              Text('Pago: ${receipt.paymentMethod.label}'),
              Text('Total: \$${receipt.total.toStringAsFixed(2)}'),
              if (receipt.fromFallback) ...[
                const SizedBox(height: 10),
                const Text(
                  'Guardado en modo demostración (sin conexión al API).',
                  style: TextStyle(color: Colors.amber, fontSize: 12),
                ),
              ],
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop(true);
              },
              child: const Text('Listo'),
            ),
          ],
        ),
      );
    } on OrderApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primary = Theme.of(context).colorScheme.primary;
    final List<CartItem> items = widget.cartController.items;
    final double subtotal = widget.cartController.subtotal;

    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar pedido')),
      body: items.isEmpty
          ? const Center(child: Text('Tu carrito está vacío.'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.currentUser == null)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: primary.withValues(alpha: 0.45),
                              ),
                            ),
                            child: const Text(
                              'Tip: si inicias sesión antes, tu pedido quedará vinculado a tu cuenta.',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        const Text(
                          'Resumen',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...items.map(
                          (entry) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(entry.product.name),
                            subtitle: Text('Cantidad: ${entry.quantity}'),
                            trailing: Text(
                              '\$${(entry.product.price * entry.quantity).toStringAsFixed(2)}',
                            ),
                          ),
                        ),
                        const Divider(),
                        const SizedBox(height: 12),
                        const Text(
                          'Tipo de entrega',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SegmentedButton<DeliveryType>(
                          segments: DeliveryType.values
                              .map(
                                (type) => ButtonSegment<DeliveryType>(
                                  value: type,
                                  label: Text(type.label),
                                ),
                              )
                              .toList(),
                          selected: <DeliveryType>{_deliveryType},
                          onSelectionChanged: (selection) {
                            setState(() => _deliveryType = selection.first);
                          },
                        ),
                        if (_deliveryType == DeliveryType.delivery) ...[
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _addressController,
                            decoration: const InputDecoration(
                              labelText: 'Dirección de entrega',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().length < 6) {
                                return 'Escribe calle, número y colonia.';
                              }
                              return null;
                            },
                          ),
                        ],
                        const SizedBox(height: 14),
                        InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Método de pago',
                            border: OutlineInputBorder(),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<PaymentMethod>(
                              value: _paymentMethod,
                              isExpanded: true,
                              items: PaymentMethod.values
                                  .map(
                                    (m) => DropdownMenuItem<PaymentMethod>(
                                      value: m,
                                      child: Text(m.label),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (PaymentMethod? value) {
                                if (value != null) {
                                  setState(() => _paymentMethod = value);
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _notesController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Notas (salsas aparte, sin cebolla, etc.)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total a pagar',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '\$${subtotal.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _submitting ? null : _confirmOrder,
                            icon: _submitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.check_circle_outline),
                            label: Text(
                              _submitting ? 'Enviando...' : 'Confirmar pedido',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}