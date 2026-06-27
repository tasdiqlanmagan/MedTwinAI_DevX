// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/hospital.dart';
import 'status_badge.dart';

class HospitalCard extends StatelessWidget {
  final Hospital hospital;
  final VoidCallback? onTapDetails;

  const HospitalCard({
    super.key,
    required this.hospital,
    this.onTapDetails,
  });

  Future<void> _makeCall(BuildContext context) async {
    final uri = Uri.parse('tel:${hospital.phone}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Qo\'ng\'iroq qilish imkoni bo\'lmadi')),
        );
      }
    }
  }

  Future<void> _openMap(BuildContext context) async {
    final url = 'https://www.google.com/maps/search/?api=1&query=${hospital.latitude},${hospital.longitude}';
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Xaritani ochish imkoni bo\'lmadi')),
        );
      }
    }
  }

  Future<void> _openRoute(BuildContext context) async {
    final url = 'https://www.google.com/maps/dir/?api=1&destination=${hospital.latitude},${hospital.longitude}';
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Yo\'nalishni ochish imkoni bo\'lmadi')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.premiumShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Color Strip (Soft blue for Xususiy, Soft green for Davlat)
            Container(
              height: 6,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: hospital.type == 'Xususiy'
                      ? [AppTheme.primaryBlueLight, AppTheme.accentBlue]
                      : [AppTheme.softGreenLight, AppTheme.softGreenBg],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Type Badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          hospital.hospitalName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      hospital.type == 'Xususiy'
                          ? StatusBadge.private()
                          : StatusBadge.public(),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Address & Region
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 16, color: AppTheme.primaryBlue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          hospital.address,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Working Hours & Open Status
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded,
                          size: 16, color: AppTheme.textHint),
                      const SizedBox(width: 8),
                      Text(
                        hospital.openHours,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      // Open/Closed status badge
                      hospital.isOpenNow
                          ? const StatusBadge(
                              label: 'Ochiq',
                              backgroundColor: AppTheme.softGreenBg,
                              textColor: AppTheme.softGreen,
                              showDot: true,
                              dotColor: AppTheme.softGreen,
                            )
                          : const StatusBadge(
                              label: 'Yopiq',
                              backgroundColor: AppTheme.surfaceVariant,
                              textColor: AppTheme.textSecondary,
                              showDot: true,
                              dotColor: AppTheme.textHint,
                            ),
                    ],
                  ),
                  if (hospital.distanceKm != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.directions_walk_rounded,
                            size: 16, color: AppTheme.primaryBlue),
                        const SizedBox(width: 8),
                        Text(
                          '${hospital.distanceKm!.toStringAsFixed(1)} km uzoqlikda',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 10),
                  // Specialties List
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: hospital.availableSpecialties.take(3).map((spec) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: Text(
                          spec,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: _HospitalActionButton(
                          icon: Icons.phone_in_talk_rounded,
                          label: 'Qo\'ng\'iroq',
                          isPrimary: true,
                          onPressed: () => _makeCall(context),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _HospitalActionButton(
                          icon: Icons.map_outlined,
                          label: 'Xarita',
                          isPrimary: false,
                          onPressed: () => _openMap(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _HospitalActionButton(
                          icon: Icons.navigation_outlined,
                          label: 'Yo\'nalish',
                          isPrimary: false,
                          onPressed: () => _openRoute(context),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _HospitalActionButton(
                          icon: Icons.info_outline_rounded,
                          label: 'Batafsil',
                          isPrimary: false,
                          onPressed: onTapDetails,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HospitalActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isPrimary;
  final VoidCallback? onPressed;

  const _HospitalActionButton({
    required this.icon,
    required this.label,
    required this.isPrimary,
    this.onPressed,
  });

  @override
  State<_HospitalActionButton> createState() => _HospitalActionButtonState();
}

class _HospitalActionButtonState extends State<_HospitalActionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0.0,
      upperBound: 0.04,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => widget.onPressed != null ? _controller.forward() : null,
      onTapUp: (_) => widget.onPressed != null ? _controller.reverse() : null,
      onTapCancel: () => widget.onPressed != null ? _controller.reverse() : null,
      onTap: widget.onPressed,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: widget.isPrimary ? AppTheme.primaryBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: widget.isPrimary
                ? null
                : Border.all(color: AppTheme.primaryBlue, width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.icon,
                size: 16,
                color: widget.isPrimary ? Colors.white : AppTheme.primaryBlue,
              ),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: widget.isPrimary ? Colors.white : AppTheme.primaryBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
