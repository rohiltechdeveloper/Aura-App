import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../widgets/brand_header.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<AppProvider>().orders;
    final priceFormat = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: AuraColors.canvas,
      body: Column(
        children: [
          const BrandHeader(title: 'Order History', showBack: true, showLogo: false),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CLIENT PURCHASES',
                            style: AuraTheme.sans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AuraColors.primary,
                              letterSpacing: 1.5,
                            ),
                          ),
                          Text(
                            'Orders & Courier',
                            style: AuraTheme.serif(fontSize: 22, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      Text(
                        '${orders.length} Dispatched',
                        style: AuraTheme.sans(
                          fontSize: 12,
                          color: AuraColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (orders.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
                      decoration: BoxDecoration(
                        color: AuraColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AuraColors.border),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.receipt_long_outlined,
                              size: 44, color: AuraColors.textMuted),
                          const SizedBox(height: 12),
                          Text('No Orders Yet', style: AuraTheme.serif(fontSize: 20)),
                          const SizedBox(height: 6),
                          Text(
                            'Your purchase receipts, atelier tailors, and courier updates will appear here.',
                            textAlign: TextAlign.center,
                            style: AuraTheme.sans(
                              fontSize: 13,
                              color: AuraColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...orders.map((order) => Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AuraColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AuraColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        order.id,
                                        style: AuraTheme.sans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        order.date,
                                        style: AuraTheme.sans(
                                          fontSize: 12,
                                          color: AuraColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: order.status == 'Delivered'
                                          ? AuraColors.successLight
                                          : AuraColors.primaryLight,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      order.status,
                                      style: AuraTheme.sans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: order.status == 'Delivered'
                                            ? AuraColors.success
                                            : AuraColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 18, color: AuraColors.border),
                              ...order.items.map((item) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(8),
                                          child: SizedBox(
                                            width: 52,
                                            height: 64,
                                            child: item.imageUrl.isNotEmpty
                                                ? CachedNetworkImage(
                                                    imageUrl: item.imageUrl,
                                                    fit: BoxFit.cover,
                                                  )
                                                : Container(
                                                    color: AuraColors.surfaceContainer),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: AuraTheme.sans(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              Text(
                                                'Size: ${item.size} • Color: ${item.color} • Qty: ${item.qty}',
                                                style: AuraTheme.sans(
                                                  fontSize: 11,
                                                  color: AuraColors.textSecondary,
                                                ),
                                              ),
                                              Text(
                                                priceFormat.format(item.price * item.qty),
                                                style: AuraTheme.sans(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AuraColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.local_shipping_outlined,
                                        size: 16, color: AuraColors.primary),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Tracking: ${order.trackingNumber} • ${order.carrier}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AuraTheme.sans(
                                          fontSize: 11,
                                          color: AuraColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Total Paid',
                                    style: AuraTheme.sans(
                                      fontSize: 13,
                                      color: AuraColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    priceFormat.format(order.total),
                                    style: AuraTheme.sans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
