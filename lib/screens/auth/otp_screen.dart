import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/aura_buttons.dart';

class OtpScreen extends StatefulWidget {
  final String phone;
  final String verificationId;
  final int? resendToken;

  const OtpScreen({
    super.key,
    required this.phone,
    required this.verificationId,
    this.resendToken,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  late String _verificationId;
  int? _resendToken;
  bool _loading = false;
  int _resendCooldown = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _verificationId = widget.verificationId;
    _resendToken = widget.resendToken;
    _startCooldown();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _resendCooldown = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_resendCooldown <= 1) {
        t.cancel();
        setState(() => _resendCooldown = 0);
      } else {
        setState(() => _resendCooldown--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _fullOtp => _controllers.map((c) => c.text).join();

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

  Future<void> _handleVerify() async {
    if (_fullOtp.length != 6) {
      _showAlert('Incomplete Code', 'Please enter all 6 digits of your SMS verification code.');
      return;
    }

    setState(() => _loading = true);
    try {
      final res = await context.read<AppProvider>().confirmPhoneOtp(
            verificationId: _verificationId,
            smsCode: _fullOtp,
          );
      if (!mounted) return;
      if (!res.success) {
        _showAlert(
          'Verification Failed',
          res.error ?? 'Incorrect verification code. Please check your SMS and try again.',
        );
      }
    } catch (e) {
      _showAlert('Verification Failed', e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleResend() async {
    if (_resendCooldown > 0 || _loading) return;
    setState(() => _loading = true);
    try {
      final res = await context.read<AppProvider>().sendPhoneOtp(
            widget.phone,
            forceResendingToken: _resendToken,
          );
      if (!mounted) return;
      if (res.success && res.verificationId != null) {
        setState(() {
          _verificationId = res.verificationId!;
          _resendToken = res.resendToken;
        });
        _startCooldown();
        _showAlert(
          'OTP Dispatched',
          'A fresh verification code was sent to ${AuthService.maskPhoneNumber(widget.phone)}.',
        );
      } else {
        _showAlert('Resend Failed', res.error ?? 'Unable to resend OTP at this time.');
      }
    } catch (e) {
      _showAlert('Resend Error', e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final masked = AuthService.maskPhoneNumber(widget.phone);

    return Scaffold(
      backgroundColor: AuraColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back, color: AuraColors.textPrimary),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(
                  color: AuraColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.verified_user_outlined, size: 32, color: AuraColors.primary),
              ),
              const SizedBox(height: 20),
              Text(
                'Verification Code',
                style: AuraTheme.serif(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: AuraColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: AuraTheme.sans(fontSize: 14, color: AuraColors.textSecondary, height: 1.5),
                  children: [
                    const TextSpan(text: 'We have sent a 6-digit SMS verification code to '),
                    TextSpan(
                      text: masked.isNotEmpty ? masked : '+91 ••••• •••••',
                      style: AuraTheme.sans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AuraColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.edit_outlined, size: 15, color: AuraColors.primary),
                label: Text(
                  'Change Mobile Number',
                  style: AuraTheme.sans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AuraColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 6 Digit Input Cells
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (index) {
                  return SizedBox(
                    width: 46,
                    height: 54,
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      enabled: !_loading,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: AuraTheme.sans(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AuraColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: AuraColors.surface,
                        contentPadding: EdgeInsets.zero,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: _controllers[index].text.isNotEmpty
                                ? AuraColors.primary
                                : AuraColors.border,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AuraColors.primary, width: 1.5),
                        ),
                      ),
                      onChanged: (val) {
                        setState(() {});
                        if (val.isNotEmpty && index < 5) {
                          _focusNodes[index + 1].requestFocus();
                        } else if (val.isEmpty && index > 0) {
                          _focusNodes[index - 1].requestFocus();
                        }
                      },
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),

              // Resend Cooldown
              if (_resendCooldown > 0)
                RichText(
                  text: TextSpan(
                    style: AuraTheme.sans(fontSize: 13, color: AuraColors.textSecondary),
                    children: [
                      const TextSpan(text: 'Resend verification code in '),
                      TextSpan(
                        text: '${_resendCooldown}s',
                        style: AuraTheme.sans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AuraColors.primary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                GestureDetector(
                  onTap: _handleResend,
                  child: Text(
                    'Resend Code via SMS',
                    style: AuraTheme.sans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AuraColors.primary,
                    ),
                  ),
                ),

              const SizedBox(height: 28),
              AuraPrimaryButton(
                title: 'Verify & Continue',
                onPressed: _handleVerify,
                loading: _loading,
                disabled: _fullOtp.length != 6 || _loading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
