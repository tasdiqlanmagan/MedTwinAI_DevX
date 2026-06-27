// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class SafetyBanner extends StatelessWidget {
  final String text;
  final bool compact;

  const SafetyBanner({
    super.key,
    required this.text,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: AppTheme.riskYellowBg,
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded, size: 16, color: AppTheme.riskYellow),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF8A5300),
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.riskYellowBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.riskYellow.withOpacity(0.15), width: 1.5),
        boxShadow: AppTheme.premiumShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.shield_outlined, size: 22, color: AppTheme.riskYellow),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF8A5300),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
