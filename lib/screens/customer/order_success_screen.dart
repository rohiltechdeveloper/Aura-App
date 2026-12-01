import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/order_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/aura_buttons.dart';

class OrderSuccessScreen extends StatelessWidget {
  final String orderId;

  const OrderSuccessScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<AppProvider>().orders;
    OrderModel? currentOrder;
    for (final o in orders) {
      if (o.id == orderId) {
        currentOrder = o;
        break;
      }
    }
    currentOrder ??= orders.isNotEmpty ? orders.first : null;

    final fullName = currentOrder?.shippingDetails['fullName']?.toString() ?? '';

    return Scaffold(
      backgroundColor: AuraColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
          child: Column(
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                  color: AuraColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 58,
                  height: 58,
                  decoration: const BoxDecoration(
                    color: AuraColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 34, color: Colors.white),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'ORDER CONFIRMED',
                style: AuraTheme.sans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AuraColors.primary,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Thank You${fullName.isNotEmpty ? ', $fullName' : ''}',
                textAlign: TextAlign.center,
                style: AuraTheme.serif(fontSize: 26, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(
                'Order Reference: ${currentOrder?.id ?? orderId}',
                style: AuraTheme.sans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AuraColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Your order has been received. Our team in Tamil Nadu is carefully packing your garments for express courier dispatch.',
                textAlign: TextAlign.center,
                style: AuraTheme.sans(
                  fontSize: 13,
                  color: AuraColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AuraColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AuraColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order Status', style: AuraTheme.serif(fontSize: 17)),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        _StepBadge(label: 'Confirmed', done: true),
                        _StepBadge(label: 'Atelier Prep', done: true),
                        _StepBadge(label: 'In Transit', done: false),
                        _StepBadge(label: 'Delivered', done: false),
                      ],
                    ),
                    const Divider(height: 24, color: AuraColors.border),
                    Text(
                      'Carrier: ${currentOrder?.carrier ?? 'BlueDart Express (Tamil Nadu Fleet)'}',
                      style: AuraTheme.sans(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Estimated Delivery: ${currentOrder?.estimatedDelivery ?? '2–3 Business Days across Tamil Nadu'}',
                      style: AuraTheme.sans(fontSize: 12, color: AuraColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              AuraPrimaryButton(
                title: 'Track in Orders',
                iconRight: Icons.receipt_long_outlined,
                onPressed: () => context.go('/orders'),
              ),
              const SizedBox(height: 12),
              AuraSecondaryButton(
                title: 'Continue Shopping',
                onPressed: () => context.go('/home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepBadge extends StatelessWidget {
  final String label;
  final bool done;

  const _StepBadge({required this.label, required this.done});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: done ? AuraColors.primary : AuraColors.surfaceContainerHigh,
            shape: BoxShape.circle,
          ),
          child: done
              ? const Icon(Icons.check, size: 14, color: Colors.white)
              : null,
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: AuraTheme.sans(
            fontSize: 10,
            fontWeight: done ? FontWeight.w700 : FontWeight.w500,
            color: done ? AuraColors.textPrimary : AuraColors.textMuted,
          ),
        ),
      ],
    );
  }
}
