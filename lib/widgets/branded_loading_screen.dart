import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class BrandedLoadingScreen extends StatelessWidget {
  final String message;

  const BrandedLoadingScreen({
    super.key,
    this.message = 'Loading Aura Maison...',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuraColors.canvas,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                AuraBrand.logoAsset,
                height: 60,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Text(
                  AuraBrand.name,
                  style: AuraTheme.serif(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    color: AuraColors.primary,
                    letterSpacing: 4,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'AURA',
                style: AuraTheme.serif(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AuraColors.textPrimary,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'CONTEMPORARY ETHNIC COUTURE',
                style: AuraTheme.sans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AuraColors.primary,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 28),
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  valueColor: AlwaysStoppedAnimation<Color>(AuraColors.primary),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                message,
                style: AuraTheme.sans(
                  fontSize: 13,
                  color: AuraColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
