import 'package:flutter/material.dart';

import '../services/cart_controller.dart';
import '../theme/flextaste_colors.dart';
import '../widgets/flextaste_image.dart';
import 'checkout_page.dart';

class CartPage extends StatelessWidget {
  const CartPage({
    super.key,
    required this.cart,
    required this.authToken,
  });

  final CartController cart;
  final String authToken;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: FlexTasteColors.cream,
          appBar: AppBar(
            title: const Text('Your cart'),
            backgroundColor: FlexTasteColors.orange,
            foregroundColor: Colors.white,
          ),
          body: cart.isEmpty
              ? const Center(
                  child: Text(
                    'Your cart is empty.\nAdd meals from a kitchen to continue.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: FlexTasteColors.muted,
                      fontSize: 16,
                      height: 1.4,
                    ),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        children: [
                          Text(
                            cart.kitchenName ?? 'Kitchen',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: FlexTasteColors.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ETA ${cart.kitchenEta ?? '30–40 min'}',
                            style: const TextStyle(
                              color: FlexTasteColors.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          for (final item in cart.items)
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  FlexTasteImage(
                                    image: item.meal.image,
                                    width: 64,
                                    height: 64,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.meal.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'GH₵ ${item.lineTotal.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                            color: FlexTasteColors.muted,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _QtyControl(
                                    quantity: item.quantity,
                                    onChanged: (qty) =>
                                        cart.setQuantity(item.meal.id, qty),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 12,
                            offset: Offset(0, -4),
                          ),
                        ],
                      ),
                      child: SafeArea(
                        top: false,
                        child: Column(
                          children: [
                            _SummaryRow(
                              label: 'Subtotal',
                              value:
                                  'GH₵ ${cart.subtotal.toStringAsFixed(0)}',
                            ),
                            const SizedBox(height: 8),
                            _SummaryRow(
                              label: 'Delivery',
                              value: cart.deliveryFee == 0
                                  ? 'Free'
                                  : 'GH₵ ${cart.deliveryFee.toStringAsFixed(0)}',
                            ),
                            const SizedBox(height: 10),
                            _SummaryRow(
                              label: 'Total',
                              value: 'GH₵ ${cart.total.toStringAsFixed(0)}',
                              bold: true,
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => CheckoutPage(
                                        cart: cart,
                                        authToken: authToken,
                                      ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: FlexTasteColors.orange,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: const Text(
                                  'Go to checkout',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _QtyControl extends StatelessWidget {
  const _QtyControl({required this.quantity, required this.onChanged});

  final int quantity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: FlexTasteColors.cream,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => onChanged(quantity - 1),
            icon: const Icon(Icons.remove_rounded, size: 18),
          ),
          Text(
            '$quantity',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => onChanged(quantity + 1),
            icon: const Icon(Icons.add_rounded, size: 18),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
      fontSize: bold ? 17 : 14,
      color: FlexTasteColors.ink,
    );
    return Row(
      children: [
        Text(label, style: style),
        const Spacer(),
        Text(value, style: style),
      ],
    );
  }
}
