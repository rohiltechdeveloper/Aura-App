import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/aura_buttons.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String _authMethod = 'phone'; // 'phone' | 'email'
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _showPassword = false;
  bool _phoneLoading = false;
  bool _emailLoading = false;
  bool _googleLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showAlert(String title, String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AuraColors.surface,
        title: Text(title, style: AuraTheme.serif(fontSize: 18)),
        content: Text(message, style: AuraTheme.sans(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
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

  Future<void> _handleGoogleSignIn() async {
    setState(() => _googleLoading = true);
    try {
      final result = await context.read<AppProvider>().signInWithGoogle();
      if (!mounted) return;
      if (result.cancelled) return;
      if (!result.success) {
        _showAlert(
          'Google Sign-In Failed',
          result.error ?? 'Authentication could not be completed.',
        );
      }
      // On success, GoRouter auth gate navigates automatically.
    } catch (e) {
      _showAlert('Google Sign-In Error', e.toString());
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  Future<void> _handleSendOtp() async {
    final cleanPhone = _phoneController.text.trim().replaceAll(RegExp(r'\D'), '');
    if (!AuthService.validateIndianMobile(cleanPhone)) {
      _showAlert(
        'Invalid Mobile Number',
        'Please enter a valid 10-digit Indian mobile number starting with 6, 7, 8, or 9.',
      );
      return;
    }

    setState(() => _phoneLoading = true);
    try {
      final res = await context.read<AppProvider>().sendPhoneOtp(cleanPhone);
      if (!mounted) return;

      if (res.success && res.autoVerified) {
        // GoRouter auth gate handles redirect automatically
        return;
      }

      if (res.success && res.verificationId != null) {
        context.push(
          '/otp?phone=${Uri.encodeComponent(cleanPhone)}&verificationId=${Uri.encodeComponent(res.verificationId!)}${res.resendToken != null ? '&resendToken=${res.resendToken}' : ''}',
        );
      } else {
        _showAlert(
          'Phone Authentication',
          res.error ?? 'Unable to send verification OTP.',
        );
      }
    } catch (e) {
      _showAlert('Phone Verification', e.toString());
    } finally {
      if (mounted) setState(() => _phoneLoading = false);
    }
  }

  Future<void> _handleEmailLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.trim().isEmpty) {
      _showAlert('Missing Details', 'Please provide both email and password.');
      return;
    }

    setState(() => _emailLoading = true);
    try {
      final res = await context.read<AppProvider>().loginWithEmail(email, password);
      if (!mounted) return;
      if (!res.success) {
        _showAlert('Sign In Failed', res.error ?? 'Invalid email or password.');
      }
    } catch (e) {
      _showAlert('Authentication Error', e.toString());
    } finally {
      if (mounted) setState(() => _emailLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuraColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Brand Header
              Image.asset(
                AuraBrand.logoAsset,
                height: 40,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Text(
                  'AURA',
                  style: AuraTheme.serif(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AuraColors.primary,
                    letterSpacing: 3,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(width: 24, height: 1, color: const Color(0xFFE0BEC2)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.eco_outlined, size: 14, color: AuraColors.primary),
                  ),
                  Container(width: 24, height: 1, color: const Color(0xFFE0BEC2)),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Welcome to Aura',
                style: AuraTheme.serif(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: AuraColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Sign in to continue shopping',
                style: AuraTheme.sans(
                  fontSize: 14,
                  color: AuraColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),

              // Editorial Luxury Banner Card
              Container(
                width: double.infinity,
                height: 145,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AuraColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: AuraBrand.heroImageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: AuraColors.surfaceContainer),
                      errorWidget: (_, __, ___) => Container(color: AuraColors.surfaceContainer),
                    ),
                    Container(
                      color: const Color.fromRGBO(40, 35, 38, 0.42),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'FESTIVE COUTURE 2026',
                            style: AuraTheme.sans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFFFCCD2),
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Handcrafted Elegance from Tamil Nadu',
                            style: AuraTheme.serif(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Continue with Google CTA
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: _googleLoading ? null : _handleGoogleSignIn,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AuraColors.surface,
                    side: const BorderSide(color: AuraColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _googleLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AuraColors.primary,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFFFCE8E6),
                              ),
                              child: Text(
                                'G',
                                style: AuraTheme.sans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFFEA4335),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Continue with Google',
                              style: AuraTheme.sans(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AuraColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 18),

              // Divider
              Row(
                children: [
                  const Expanded(child: Divider(color: AuraColors.border, height: 1)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'OR',
                      style: AuraTheme.sans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AuraColors.textSecondary,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider(color: AuraColors.border, height: 1)),
                ],
              ),
              const SizedBox(height: 18),

              // Method Switcher Tabs
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AuraColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _authMethod = 'phone'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _authMethod == 'phone'
                                ? AuraColors.surface
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Mobile Number',
                            style: AuraTheme.sans(
                              fontSize: 13,
                              fontWeight: _authMethod == 'phone'
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: _authMethod == 'phone'
                                  ? AuraColors.primary
                                  : AuraColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _authMethod = 'email'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _authMethod == 'email'
                                ? AuraColors.surface
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Email & Password',
                            style: AuraTheme.sans(
                              fontSize: 13,
                              fontWeight: _authMethod == 'email'
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: _authMethod == 'email'
                                  ? AuraColors.primary
                                  : AuraColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Form Section
              if (_authMethod == 'phone') ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'MOBILE NUMBER',
                    style: AuraTheme.sans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AuraColors.textSecondary,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: AuraColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AuraColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        height: double.infinity,
                        decoration: const BoxDecoration(
                          color: AuraColors.surfaceContainerLow,
                          border: Border(right: BorderSide(color: AuraColors.border)),
                          borderRadius: BorderRadius.horizontal(left: Radius.circular(9)),
                        ),
                        child: Row(
                          children: [
                            Text(
                              '+91',
                              style: AuraTheme.sans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AuraColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.keyboard_arrow_down,
                              size: 14,
                              color: AuraColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: 'Enter 10-digit mobile number',
                            hintStyle: AuraTheme.sans(
                              fontSize: 14,
                              color: AuraColors.textMuted,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'We will send a 6-digit verification code to this mobile number.',
                    style: AuraTheme.sans(
                      fontSize: 12,
                      color: AuraColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AuraPrimaryButton(
                  title: 'Continue with OTP',
                  iconRight: Icons.arrow_forward,
                  onPressed: _handleSendOtp,
                  loading: _phoneLoading,
                ),
              ] else ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'EMAIL ADDRESS',
                    style: AuraTheme.sans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AuraColors.textSecondary,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AuraColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AuraColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.mail_outline, size: 18, color: AuraColors.textSecondary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            hintText: 'Enter your email',
                            hintStyle: AuraTheme.sans(fontSize: 14, color: AuraColors.textMuted),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'PASSWORD',
                    style: AuraTheme.sans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AuraColors.textSecondary,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AuraColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AuraColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lock_outline, size: 18, color: AuraColors.textSecondary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _passwordController,
                          obscureText: !_showPassword,
                          decoration: InputDecoration(
                            hintText: 'Enter password',
                            hintStyle: AuraTheme.sans(fontSize: 14, color: AuraColors.textMuted),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _showPassword = !_showPassword),
                        child: Icon(
                          _showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          size: 18,
                          color: AuraColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AuraPrimaryButton(
                  title: 'Sign In with Email',
                  onPressed: _handleEmailLogin,
                  loading: _emailLoading,
                ),
              ],

              const SizedBox(height: 24),
              const Divider(color: AuraColors.border),
              const SizedBox(height: 14),
              Text(
                "By continuing, you agree to Aura's Terms of Service and Privacy Policy.",
                textAlign: TextAlign.center,
                style: AuraTheme.sans(
                  fontSize: 12,
                  color: AuraColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'New to Aura? ',
                    style: AuraTheme.sans(fontSize: 13, color: AuraColors.textSecondary),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/register'),
                    child: Text(
                      'Create Customer Account',
                      style: AuraTheme.sans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AuraColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
