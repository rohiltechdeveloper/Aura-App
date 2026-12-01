import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../widgets/aura_buttons.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedCity = 'Chennai';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppProvider>().user;
    if (user != null) {
      _nameController.text = user.name;
      _emailController.text = user.email;
      _phoneController.text = user.phone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showAlert(String title, String message, {VoidCallback? onOk}) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AuraColors.surface,
        title: Text(title, style: AuraTheme.serif(fontSize: 18)),
        content: Text(message, style: AuraTheme.sans(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onOk?.call();
            },
            child: Text(
              'OK',
              style: AuraTheme.sans(
                fontWeight: FontWeight.w700,
                color: AuraColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSubmit() async {
    final app = context.read<AppProvider>();
    final isAuthenticatedUser = app.isAuthenticated && app.user != null;

    if (_nameController.text.trim().isEmpty) {
      _showAlert('Validation Error', 'Please enter your full name.');
      return;
    }

    setState(() => _loading = true);
    try {
      if (isAuthenticatedUser) {
        await app.updateCustomerProfile({
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone': _phoneController.text.trim(),
          'addresses': [
            {
              'id': 'addr-primary',
              'label': 'Home',
              'name': _nameController.text.trim(),
              'phone': _phoneController.text.trim(),
              'street': '',
              'city': _selectedCity,
              'state': 'Tamil Nadu',
              'pincode': '',
              'isDefault': true,
            }
          ],
        });
        if (!mounted) return;
        _showAlert(
          'Profile Completed',
          'Welcome to Aura, ${_nameController.text.trim()}!',
          onOk: () => context.go('/home'),
        );
      } else {
        final email = _emailController.text.trim();
        final password = _passwordController.text;
        if (email.isEmpty || password.trim().isEmpty) {
          _showAlert('Validation Error', 'Please provide both email and password.');
          setState(() => _loading = false);
          return;
        }
        if (password.length < 6) {
          _showAlert('Password Too Short', 'Password must be at least 6 characters.');
          setState(() => _loading = false);
          return;
        }

        final res = await app.registerWithEmail(
          name: _nameController.text.trim(),
          email: email,
          password: password,
          phone: _phoneController.text.trim(),
          city: _selectedCity,
        );
        if (!mounted) return;
        if (res.success) {
          context.go('/home');
        } else {
          _showAlert('Registration Notice', res.error ?? 'Failed to create account.');
        }
      }
    } catch (e) {
      _showAlert('Notice', e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final isProfileCompletion = app.isAuthenticated && app.user != null;

    return Scaffold(
      backgroundColor: AuraColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              if (!isProfileCompletion)
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back, color: AuraColors.textPrimary),
                  ),
                ),
              Image.asset(
                AuraBrand.logoAsset,
                height: 40,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 8),
              Text(
                'AURA',
                style: AuraTheme.serif(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isProfileCompletion
                    ? 'COMPLETE CUSTOMER PROFILE'
                    : 'CREATE CUSTOMER PROFILE',
                style: AuraTheme.sans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AuraColors.primary,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AuraColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AuraColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isProfileCompletion ? 'Welcome to Aura' : 'New Customer Sign Up',
                      style: AuraTheme.serif(fontSize: 20, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isProfileCompletion
                          ? 'Add your name and delivery city to complete your profile.'
                          : 'Create your Aura account for express courier across Tamil Nadu, personalized sizing, and private edits.',
                      style: AuraTheme.sans(
                        fontSize: 13,
                        color: AuraColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 18),

                    _LabeledField(
                      label: 'Full Name *',
                      icon: Icons.person_outline,
                      controller: _nameController,
                      hint: 'e.g. Kavitha Ramasamy',
                    ),
                    const SizedBox(height: 14),
                    _LabeledField(
                      label: 'Email Address ${isProfileCompletion ? '(Optional)' : '*'}',
                      icon: Icons.mail_outline,
                      controller: _emailController,
                      hint: 'kavitha@example.com',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 14),
                    _LabeledField(
                      label: 'Mobile Number (Tamil Nadu)',
                      icon: Icons.phone_outlined,
                      controller: _phoneController,
                      hint: '98401 23456',
                      keyboardType: TextInputType.phone,
                    ),
                    if (!isProfileCompletion) ...[
                      const SizedBox(height: 14),
                      _LabeledField(
                        label: 'Password *',
                        icon: Icons.lock_outline,
                        controller: _passwordController,
                        hint: 'Minimum 6 characters',
                        obscureText: true,
                      ),
                    ],
                    const SizedBox(height: 14),
                    Text(
                      'Delivery District (Tamil Nadu)',
                      style: AuraTheme.sans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AuraColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: AuraBrand.tnDistricts.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final city = AuraBrand.tnDistricts[idx];
                          final selected = city == _selectedCity;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedCity = city),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: selected
                                    ? AuraColors.primary
                                    : AuraColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: selected ? AuraColors.primary : AuraColors.border,
                                ),
                              ),
                              child: Text(
                                city,
                                style: AuraTheme.sans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: selected ? Colors.white : AuraColors.textPrimary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 22),
                    AuraPrimaryButton(
                      title: isProfileCompletion ? 'Save & Continue' : 'Create Account',
                      onPressed: _handleSubmit,
                      loading: _loading,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final bool obscureText;

  const _LabeledField({
    required this.label,
    required this.icon,
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AuraTheme.sans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AuraColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AuraColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AuraColors.border),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: AuraColors.textSecondary),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  obscureText: obscureText,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: AuraTheme.sans(fontSize: 13, color: AuraColors.textMuted),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
