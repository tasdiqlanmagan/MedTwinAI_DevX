// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/ai_analysis_result.dart';

class RiskBadge extends StatelessWidget {
  final RiskLevel riskLevel;
  final bool large;

  const RiskBadge({
    super.key,
    required this.riskLevel,
    this.large = false,
  });

  Color get _bgColor {
    switch (riskLevel) {
      case RiskLevel.green:
        return AppTheme.riskGreenBg;
      case RiskLevel.yellow:
        return AppTheme.riskYellowBg;
      case RiskLevel.red:
        return AppTheme.riskRedBg;
    }
  }

  Color get _fgColor {
    switch (riskLevel) {
      case RiskLevel.green:
        return AppTheme.riskGreen;
      case RiskLevel.yellow:
        return AppTheme.riskYellow;
      case RiskLevel.red:
        return AppTheme.riskRed;
    }
  }

  IconData get _icon {
    switch (riskLevel) {
      case RiskLevel.green:
        return Icons.check_circle_rounded;
      case RiskLevel.yellow:
        return Icons.warning_amber_rounded;
      case RiskLevel.red:
        return Icons.emergency_rounded;
    }
  }

  String get _label => riskLevel.label;

  @override
  Widget build(BuildContext context) {
    if (large) {
      return _buildLarge();
    }
    return _buildCompact();
  }

  Widget _buildCompact() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _fgColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 14, color: _fgColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              _label,
              style: TextStyle(
                color: _fgColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLarge() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _fgColor.withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        children: [
          Icon(_icon, size: 48, color: _fgColor),
          const SizedBox(height: 12),
          Text(
            _label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _fgColor,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
