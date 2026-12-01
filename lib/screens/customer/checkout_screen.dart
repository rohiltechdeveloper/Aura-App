import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../widgets/aura_buttons.dart';
import '../../widgets/brand_header.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _streetController = TextEditingController();
  final _pincodeController = TextEditingController();

  String _city = 'Chennai';
  String _paymentMethod = 'UPI (Google Pay / PhonePe)';
  bool _submitting = false;

  static const _paymentOptions = [
    'UPI (Google Pay / PhonePe)',
    'Credit / Debit Card',
    'Cash on Delivery (Tamil Nadu)',
  ];

  @override
  void initState() {
    super.initState();
    final user = context.read<AppProvider>().user;
    if (user != null) {
      final addr = user.addresses.isNotEmpty ? user.addresses.first : null;
      _nameController.text = user.name.isNotEmpty ? user.name : (addr?.name ?? '');
      _phoneController.text = user.phone.isNotEmpty ? user.phone : (addr?.phone ?? '');
      _streetController.text = addr?.street ?? '';
      if (addr != null && addr.city.isNotEmpty) _city = addr.city;
      _pincodeController.text = addr?.pincode ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  Future<void> _handlePlaceOrder() async {
    if (_nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _streetController.text.trim().isEmpty ||
        _pincodeController.text.trim().isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Missing Details', style: AuraTheme.serif(fontSize: 18)),
          content: const Text('Please complete all delivery address fields.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
          ],
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final order = await context.read<AppProvider>().placeOrder(
        {
          'fullName': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'street': _streetController.text.trim(),
          'city': _city,
          'state': 'Tamil Nadu',
          'pincode': _pincodeController.text.trim(),
        },
        _paymentMethod,
      );
      if (!mounted) return;
      context.go('/order-success?orderId=${Uri.encodeComponent(order.id)}');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order placement error: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final priceFormat = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: AuraColors.canvas,
      body: Column(
        children: [
          const BrandHeader(
            title: 'Checkout',
            showBack: true,
            showLogo: false,
            showCart: false,
            showWishlist: false,
            showSearch: false,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AuraColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AuraColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '1. Tamil Nadu Delivery Address',
                          style: AuraTheme.serif(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 14),
                        _CheckoutInput(
                          label: 'Full Name *',
                          controller: _nameController,
                          hint: 'e.g. Kavitha Ramasamy',
                        ),
                        const SizedBox(height: 12),
                        _CheckoutInput(
                          label: 'Mobile Number * (+91)',
                          controller: _phoneController,
                          hint: '98401 23456',
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        _CheckoutInput(
                          label: 'Street / Door No. / Locality *',
                          controller: _streetController,
                          hint: 'e.g. 14, Anna Salai, T. Nagar',
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'District (Tamil Nadu) *',
                          style: AuraTheme.sans(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 36,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: AuraBrand.tnDistricts.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 8),
                            itemBuilder: (_, idx) {
                              final d = AuraBrand.tnDistricts[idx];
                              final active = d == _city;
                              return GestureDetector(
                                onTap: () => setState(() => _city = d),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AuraColors.primary
                                        : AuraColors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: active ? AuraColors.primary : AuraColors.border,
                                    ),
                                  ),
                                  child: Text(
                                    d,
                                    style: AuraTheme.sans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: active ? Colors.white : AuraColors.textPrimary,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        _CheckoutInput(
                          label: 'PIN Code *',
                          controller: _pincodeController,
                          hint: '600001',
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AuraColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AuraColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '2. Payment Method',
                          style: AuraTheme.serif(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 10),
                        ..._paymentOptions.map((method) {
                          return RadioListTile<String>(
                            value: method,
                            groupValue: _paymentMethod,
                            activeColor: AuraColors.primary,
                            contentPadding: EdgeInsets.zero,
                            title: Text(method, style: AuraTheme.sans(fontSize: 14)),
                            onChanged: (v) {
                              if (v != null) setState(() => _paymentMethod = v);
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AuraColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AuraColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Order Total (${app.cartTotalItems} items)',
                          style: AuraTheme.sans(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          priceFormat.format(app.cartTotal),
                          style: AuraTheme.sans(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AuraColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  AuraPrimaryButton(
                    title: 'Confirm & Place Order',
                    iconRight: Icons.check_circle_outline,
                    onPressed: _handlePlaceOrder,
                    loading: _submitting,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckoutInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;

  const _CheckoutInput({
    required this.label,
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AuraTheme.sans(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AuraTheme.sans(fontSize: 13, color: AuraColors.textMuted),
            filled: true,
            fillColor: AuraColors.surfaceContainerLow,
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AuraColors.border),
            ),
          ),
        ),
      ],
    );
  }
}
