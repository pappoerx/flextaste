import 'package:flutter/material.dart';

import '../models/order.dart';
import '../theme/flextaste_colors.dart';
import 'orders_page.dart';

class OrderConfirmationPage extends StatelessWidget {
  const OrderConfirmationPage({
    super.key,
    required this.order,
    required this.authToken,
    this.showHomeActions = true,
  });

  final FoodOrder order;
  final String authToken;
  final bool showHomeActions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FlexTasteColors.cream,
      appBar: AppBar(
        title: Text(showHomeActions ? 'Order confirmed' : 'Order details'),
        backgroundColor: FlexTasteColors.orange,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: !showHomeActions,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAF7EC),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Color(0xFF3C8247),
                    size: 48,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Your order is confirmed',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: FlexTasteColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Estimated delivery in about ${order.etaMinutes} minutes',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: FlexTasteColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                _detail('Order ID', order.id),
                _detail('Kitchen', order.kitchenName),
                _detail('Deliver to', order.address),
                _detail('Phone', order.phone),
                _detail('Payment', order.paymentMethod),
                _detail('Total', order.totalLabel),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Delivery progress',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: FlexTasteColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          _StatusTimeline(status: order.status),
          if (showHomeActions) ...[
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => OrdersPage(authToken: authToken),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: FlexTasteColors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Track my orders',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              child: const Text(
                'Back to home',
                style: TextStyle(
                  color: FlexTasteColors.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                color: FlexTasteColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  const _StatusTimeline({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final steps = OrderStatus.values;
    final activeIndex = steps.indexOf(status);

    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: i <= activeIndex
                          ? FlexTasteColors.orange
                          : const Color(0xFFD8D6CF),
                      shape: BoxShape.circle,
                    ),
                    child: i <= activeIndex
                        ? const Icon(
                            Icons.check,
                            size: 14,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  if (i < steps.length - 1)
                    Container(
                      width: 2,
                      height: 28,
                      color: i < activeIndex
                          ? FlexTasteColors.orange
                          : const Color(0xFFD8D6CF),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 2, bottom: 18),
                child: Text(
                  steps[i].label,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: i <= activeIndex
                        ? FlexTasteColors.ink
                        : FlexTasteColors.muted,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
