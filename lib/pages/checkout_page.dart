import 'package:flutter/material.dart';

import '../services/cart_controller.dart';
import '../services/order_service.dart';
import '../theme/flextaste_colors.dart';
import 'order_confirmation_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({
    super.key,
    required this.cart,
    required this.authToken,
  });

  final CartController cart;
  final String authToken;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _addressController = TextEditingController(text: 'East Legon, Accra');
  final _phoneController = TextEditingController(text: '024 000 0000');
  final _noteController = TextEditingController();
  String _paymentMethod = 'Cash on delivery';
  bool _isSubmitting = false;
  String? _error;

  static const _payments = [
    'Cash on delivery',
    'MTN Mobile Money',
    'Vodafone Cash',
  ];

  int get _etaMinutes {
    final match = RegExp(r'(\d+)').firstMatch(widget.cart.kitchenEta ?? '');
    return match == null ? 35 : int.parse(match.group(1)!);
  }

  Future<void> _placeOrder() async {
    final address = _addressController.text.trim();
    final phone = _phoneController.text.trim();
    if (address.isEmpty || phone.isEmpty) {
      setState(() => _error = 'Address and phone are required.');
      return;
    }
    if (widget.cart.isEmpty) {
      setState(() => _error = 'Your cart is empty.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      final order = await OrderService.placeOrder(
        token: widget.authToken,
        kitchenName: widget.cart.kitchenName!,
        kitchenImage: widget.cart.kitchenImage ?? '',
        items: widget.cart.items,
        subtotal: widget.cart.subtotal,
        deliveryFee: widget.cart.deliveryFee,
        total: widget.cart.total,
        address: address,
        phone: phone,
        paymentMethod: _paymentMethod,
        etaMinutes: _etaMinutes,
      );

      widget.cart.clear();

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => OrderConfirmationPage(
            order: order,
            authToken: widget.authToken,
          ),
        ),
        (route) => route.isFirst,
      );
    } catch (error) {
      setState(() {
        _error = error is OrderException
            ? error.message
            : 'Could not place order. Is the backend running?';
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;

    return Scaffold(
      backgroundColor: FlexTasteColors.cream,
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: FlexTasteColors.orange,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Delivery details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: FlexTasteColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _addressController,
            decoration: const InputDecoration(
              labelText: 'Delivery address',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
                borderSide: BorderSide.none,
              ),
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone number',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
                borderSide: BorderSide.none,
              ),
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Delivery note (optional)',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
                borderSide: BorderSide.none,
              ),
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Payment',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: FlexTasteColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          for (final method in _payments)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => _paymentMethod = method),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _paymentMethod == method
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color: _paymentMethod == method
                              ? FlexTasteColors.orange
                              : FlexTasteColors.muted,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          method,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order from ${cart.kitchenName}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                for (final item in cart.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '${item.quantity}× ${item.meal.name}',
                      style: const TextStyle(color: FlexTasteColors.muted),
                    ),
                  ),
                const Divider(height: 20),
                _row('Subtotal', 'GH₵ ${cart.subtotal.toStringAsFixed(0)}'),
                _row(
                  'Delivery',
                  cart.deliveryFee == 0
                      ? 'Free'
                      : 'GH₵ ${cart.deliveryFee.toStringAsFixed(0)}',
                ),
                const SizedBox(height: 6),
                _row(
                  'Total',
                  'GH₵ ${cart.total.toStringAsFixed(0)}',
                  bold: true,
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(
              _error!,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _isSubmitting ? null : _placeOrder,
            style: ElevatedButton.styleFrom(
              backgroundColor: FlexTasteColors.orange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    'Place order · GH₵ ${cart.total.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
      fontSize: bold ? 16 : 14,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(label, style: style),
          const Spacer(),
          Text(value, style: style),
        ],
      ),
    );
  }
}
