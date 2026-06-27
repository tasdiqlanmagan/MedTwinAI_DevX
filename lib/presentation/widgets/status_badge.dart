// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final bool showDot;
  final Color? dotColor;

  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.showDot = false,
    this.dotColor,
  });

  factory StatusBadge.online() {
    return const StatusBadge(
      label: 'Online',
      backgroundColor: AppTheme.softGreenBg,
      textColor: AppTheme.softGreen,
      showDot: true,
      dotColor: AppTheme.softGreen,
    );
  }

  factory StatusBadge.offline() {
    return const StatusBadge(
      label: 'Offline',
      backgroundColor: AppTheme.surfaceVariant,
      textColor: AppTheme.textSecondary,
      showDot: true,
      dotColor: AppTheme.textHint,
    );
  }

  factory StatusBadge.demo() {
    return const StatusBadge(
      label: 'Demo rejim',
      backgroundColor: AppTheme.softGreenBg,
      textColor: AppTheme.softGreen,
    );
  }

  factory StatusBadge.private() {
    return const StatusBadge(
      label: 'Xususiy',
      backgroundColor: AppTheme.accentBlue,
      textColor: AppTheme.primaryBlue,
    );
  }

  factory StatusBadge.public() {
    return const StatusBadge(
      label: 'Davlat',
      backgroundColor: AppTheme.softGreenBg,
      textColor: AppTheme.softGreen,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor ?? textColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
