import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../widgets/aura_buttons.dart';
import '../../widgets/brand_header.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AuraColors.surface,
        title: Text('Sign Out', style: AuraTheme.serif(fontSize: 18)),
        content: const Text('Are you sure you want to sign out of your Aura account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<AppProvider>().logout();
            },
            child: Text(
              'Sign Out',
              style: AuraTheme.sans(
                color: AuraColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final user = app.user;

    return Scaffold(
      backgroundColor: AuraColors.canvas,
      body: Column(
        children: [
          const BrandHeader(title: 'Customer Profile', showBack: false, showLogo: false),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              child: user == null
                  ? const SizedBox.shrink()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Authenticated Customer Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AuraColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AuraColors.border),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: AuraColors.primaryLight,
                                child: Text(
                                  (user.name.isNotEmpty ? user.name[0] : 'A').toUpperCase(),
                                  style: AuraTheme.serif(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: AuraColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AuraColors.primaryLight,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.verified_user,
                                              size: 11, color: AuraColors.primary),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Verified Customer',
                                            style: AuraTheme.sans(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: AuraColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      user.name.isNotEmpty ? user.name : 'Aura Customer',
                                      style: AuraTheme.serif(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (user.email.isNotEmpty)
                                      Text(
                                        user.email,
                                        style: AuraTheme.sans(
                                          fontSize: 12,
                                          color: AuraColors.textSecondary,
                                        ),
                                      ),
                                    if (user.phone.isNotEmpty)
                                      Text(
                                        user.phone,
                                        style: AuraTheme.sans(
                                          fontSize: 12,
                                          color: AuraColors.textSecondary,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Quick Stats
                        Row(
                          children: [
                            Expanded(
                              child: _StatBox(
                                value: '${app.orders.length}',
                                label: 'My Orders',
                                onTap: () => context.push('/orders'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatBox(
                                value: '${app.wishlistIds.length}',
                                label: 'Saved Pieces',
                                onTap: () => context.go('/wishlist'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: _StatBox(
                                value: 'TN',
                                label: 'Delivery Zone',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Saved Delivery Addresses
                        Text(
                          'Saved Delivery Addresses',
                          style: AuraTheme.serif(fontSize: 17, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AuraColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AuraColors.border),
                          ),
                          child: user.addresses.isEmpty
                              ? Text(
                                  'No saved addresses yet. Address entered during checkout will be saved here automatically.',
                                  style: AuraTheme.sans(
                                    fontSize: 13,
                                    color: AuraColors.textSecondary,
                                  ),
                                )
                              : Column(
                                  children: user.addresses
                                      .map((a) => Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Icon(Icons.location_on_outlined,
                                                  size: 20, color: AuraColors.primary),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      a.name.isNotEmpty
                                                          ? a.name
                                                          : user.name,
                                                      style: AuraTheme.sans(
                                                        fontSize: 13,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                    Text(
                                                      [a.street, a.city, a.state, a.pincode]
                                                          .where((s) => s.isNotEmpty)
                                                          .join(', '),
                                                      style: AuraTheme.sans(
                                                        fontSize: 12,
                                                        color: AuraColors.textSecondary,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ))
                                      .toList(),
                                ),
                        ),
                        const SizedBox(height: 20),

                        // Menu Options
                        Text(
                          'Account & Help',
                          style: AuraTheme.serif(fontSize: 17, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: AuraColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AuraColors.border),
                          ),
                          child: Column(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.receipt_long_outlined),
                                title: Text('Order History & Tracking',
                                    style: AuraTheme.sans(fontWeight: FontWeight.w600)),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => context.push('/orders'),
                              ),
                              const Divider(height: 1, color: AuraColors.border),
                              ListTile(
                                leading: const Icon(Icons.favorite_border),
                                title: Text('My Wishlist',
                                    style: AuraTheme.sans(fontWeight: FontWeight.w600)),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => context.go('/wishlist'),
                              ),
                              const Divider(height: 1, color: AuraColors.border),
                              ListTile(
                                leading: const Icon(Icons.support_agent_outlined),
                                title: Text('Customer Care (Tamil Nadu)',
                                    style: AuraTheme.sans(fontWeight: FontWeight.w600)),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Aura Customer Care'),
                                    content: const Text(
                                      'Call or WhatsApp: +91 98401 23456\nEmail: care@auraclothing.in\nHours: 9:00 AM - 8:00 PM IST',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: const Text('OK'),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        AuraSecondaryButton(
                          title: 'Sign Out',
                          iconLeft: Icons.logout,
                          onPressed: () => _confirmLogout(context),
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

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  final VoidCallback? onTap;

  const _StatBox({required this.value, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AuraColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AuraColors.border),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: AuraTheme.serif(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AuraColors.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AuraTheme.sans(fontSize: 11, color: AuraColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
