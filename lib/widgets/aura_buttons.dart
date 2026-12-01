import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class AuraPrimaryButton extends StatelessWidget {
  final String title;
  final VoidCallback? onPressed;
  final bool loading;
  final bool disabled;
  final IconData? iconRight;

  const AuraPrimaryButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.loading = false,
    this.disabled = false,
    this.iconRight,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = disabled || loading || onPressed == null;
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isDisabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AuraColors.primary,
          disabledBackgroundColor: AuraColors.primary.withValues(alpha: 0.5),
          foregroundColor: AuraColors.textOnPrimary,
          disabledForegroundColor: AuraColors.textOnPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: AuraTheme.sans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1.0,
                    ),
                  ),
                  if (iconRight != null) ...[
                    const SizedBox(width: 8),
                    Icon(iconRight, size: 16, color: Colors.white),
                  ],
                ],
              ),
      ),
    );
  }
}

class AuraSecondaryButton extends StatelessWidget {
  final String title;
  final VoidCallback? onPressed;
  final IconData? iconLeft;

  const AuraSecondaryButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.iconLeft,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AuraColors.textPrimary,
          side: const BorderSide(color: AuraColors.border, width: 1),
          backgroundColor: AuraColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (iconLeft != null) ...[
              Icon(iconLeft, size: 17, color: AuraColors.textPrimary),
              const SizedBox(width: 8),
            ],
            Text(
              title,
              style: AuraTheme.sans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AuraColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
