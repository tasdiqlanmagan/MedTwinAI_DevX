// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/hospital.dart';
import '../../data/mock/mock_hospitals.dart';
import '../widgets/hospital_card.dart';
import '../widgets/app_text_field.dart';
import '../widgets/status_badge.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/animated_list_item.dart';
import '../widgets/app_buttons.dart';

enum LocationState {
  notRequested,
  denied,
  loading,
  available,
  serviceDisabled
}

class HospitalsScreen extends StatefulWidget {
  const HospitalsScreen({super.key});

  @override
  State<HospitalsScreen> createState() => _HospitalsScreenState();
}

class _HospitalsScreenState extends State<HospitalsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedRegion = 'Barchasi';
  String _selectedSpecialty = 'Barchasi';
  bool _openOnly = false;
  String _searchQuery = '';
  String _selectedChip = 'Barchasi';

  List<String> _allSpecialties = [];
  List<Hospital> _filteredHospitals = [];

  LocationState _locationState = LocationState.notRequested;
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    final specialties = MockHospitals.all
        .expand((h) => h.availableSpecialties)
        .toSet()
        .toList()
      ..sort();
    _allSpecialties = ['Barchasi', ...specialties];
    _checkLocationPermissionSilent();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    var p = 0.017453292519943295; // Math.PI / 180
    var c = cos;
    var a = 0.5 - c((lat2 - lat1) * p)/2 + 
          c(lat1 * p) * c(lat2 * p) * 
          (1 - c((lon2 - lon1) * p))/2;
    return 12742 * asin(sqrt(a)); // 2 * R; R = 6371 km
  }

  Future<void> _checkLocationPermissionSilent() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationState = LocationState.serviceDisabled;
        });
        _applyFilters();
        return;
      }

      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        _getCurrentLocation();
      } else if (permission == LocationPermission.denied) {
        setState(() {
          _locationState = LocationState.notRequested;
        });
        _applyFilters();
      } else if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationState = LocationState.denied;
        });
        _applyFilters();
      }
    } catch (e) {
      _applyFilters();
    }
  }

  Future<void> _requestPermission() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationState = LocationState.serviceDisabled;
        });
        return;
      }

      setState(() {
        _locationState = LocationState.loading;
      });

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _locationState = LocationState.denied;
          });
          _applyFilters();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationState = LocationState.denied;
        });
        _applyFilters();
        return;
      }

      _getCurrentLocation();
    } catch (e) {
      setState(() {
        _locationState = LocationState.denied;
      });
      _applyFilters();
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _locationState = LocationState.loading;
    });
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
        timeLimit: const Duration(seconds: 5),
      );
      setState(() {
        _currentPosition = position;
        _locationState = LocationState.available;
      });
      _applyFilters();
    } catch (e) {
      setState(() {
        _locationState = LocationState.available; // fallback to manual list
      });
      _applyFilters();
    }
  }

  Future<void> _openSettings() async {
    await Geolocator.openAppSettings();
  }

  void _applyFilters() {
    List<Hospital> list = MockHospitals.filter(
      region: _selectedRegion,
      specialty: _selectedSpecialty,
      openOnly: _openOnly || _selectedChip == 'Ochiq',
      search: _searchQuery,
    );

    // Distance calculation if available
    if (_locationState == LocationState.available && _currentPosition != null) {
      list = list.map((h) {
        final dist = _calculateDistance(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
          h.latitude,
          h.longitude,
        );
        return h.copyWith(distanceKm: dist);
      }).toList();

      // Sort by distance
      list.sort((a, b) => (a.distanceKm ?? 0.0).compareTo(b.distanceKm ?? 0.0));
    }

    // Filter Chips
    if (_selectedChip == 'Yaqin') {
      if (_locationState == LocationState.available && _currentPosition != null) {
        list = list.where((h) => h.distanceKm != null && h.distanceKm! <= 15.0).toList();
      }
    } else if (_selectedChip == 'Klinika') {
      list = list.where((h) =>
          h.hospitalName.toLowerCase().contains('klinika') ||
          h.hospitalName.toLowerCase().contains('diagnostika') ||
          h.hospitalName.toLowerCase().contains('markazi') ||
          h.type == 'Xususiy').toList();
    } else if (_selectedChip == 'Shifoxona') {
      list = list.where((h) =>
          h.hospitalName.toLowerCase().contains('shifoxona') ||
          h.hospitalName.toLowerCase().contains('shifoxonasi') ||
          h.hospitalName.toLowerCase().contains('ilmiy markazi')).toList();
    } else if (_selectedChip == 'Diagnostika') {
      list = list.where((h) =>
          h.hospitalName.toLowerCase().contains('diagnostika') ||
          h.hospitalName.toLowerCase().contains('tahlil') ||
          h.hospitalName.toLowerCase().contains('shifo nur')).toList();
    }

    setState(() {
      _filteredHospitals = list;
    });
  }

  void _showHospitalDetails(Hospital hospital) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: AppTheme.borderLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          hospital.hospitalName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      hospital.type == 'Xususiy'
                          ? StatusBadge.private()
                          : StatusBadge.public(),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  _detailRow(Icons.location_on_outlined, 'Manzil', hospital.address),
                  const SizedBox(height: 12),
                  _detailRow(Icons.map_outlined, 'Hudud', hospital.region),
                  const SizedBox(height: 12),
                  _detailRow(Icons.access_time_rounded, 'Ish tartibi', hospital.openHours),
                  const SizedBox(height: 12),
                  _detailRow(Icons.phone_outlined, 'Telefon', hospital.phone),
                  if (hospital.distanceKm != null) ...[
                    const SizedBox(height: 12),
                    _detailRow(Icons.directions_walk_rounded, 'Masofa', '${hospital.distanceKm!.toStringAsFixed(1)} km uzoqlikda'),
                  ],
                  const SizedBox(height: 20),
                  const Text(
                    'Mavjud yo\'nalishlar:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: hospital.availableSpecialties.map((spec) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: Text(
                          spec,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: AppPrimaryButton(
                          label: 'Qo\'ng\'iroq',
                          icon: Icons.phone_in_talk_rounded,
                          onPressed: () async {
                            Navigator.pop(ctx);
                            final uri = Uri.parse('tel:${hospital.phone}');
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.map_outlined, size: 16),
                          label: const Text('Xaritada'),
                          onPressed: () async {
                            Navigator.pop(ctx);
                            final url = 'https://www.google.com/maps/search/?api=1&query=${hospital.latitude},${hospital.longitude}';
                            final uri = Uri.parse(url);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri, mode: LaunchMode.externalApplication);
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            foregroundColor: AppTheme.primaryBlue,
                            side: const BorderSide(color: AppTheme.primaryBlue),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.navigation_outlined, size: 16),
                      label: const Text('Yo\'nalish olish (GPS)'),
                      onPressed: () async {
                        Navigator.pop(ctx);
                        final url = 'https://www.google.com/maps/dir/?api=1&destination=${hospital.latitude},${hospital.longitude}';
                        final uri = Uri.parse(url);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        foregroundColor: AppTheme.primaryBlue,
                        side: const BorderSide(color: AppTheme.primaryBlue),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppTheme.primaryBlue),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textHint,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLocationStatusCard() {
    switch (_locationState) {
      case LocationState.notRequested:
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.accentBlue,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.my_location_rounded, color: AppTheme.primaryBlue, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Yaqin shifoxonalarni ko\'rish uchun geolokatsiyani yoqing.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _requestPermission,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Geolokatsiyani yoqish'),
                ),
              ),
            ],
          ),
        );
      case LocationState.denied:
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceVariant,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.location_off_rounded, color: AppTheme.textHint, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Geolokatsiya ruxsati berilmadi. Shifoxonalar ro\'yxatini qo\'lda ko\'rishingiz mumkin.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _openSettings,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryBlue,
                    side: const BorderSide(color: AppTheme.primaryBlue),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Sozlamalardan yoqish'),
                ),
              ),
            ],
          ),
        );
      case LocationState.loading:
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.accentBlue.withOpacity(0.5),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Joylashuvingiz aniqlanmoqda…',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ],
          ),
        );
      case LocationState.serviceDisabled:
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.riskRedBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.riskRed.withOpacity(0.2)),
          ),
          child: const Row(
            children: [
              Icon(Icons.gps_off_rounded, color: AppTheme.riskRed, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Qurilmada geolokatsiya o\'chirilgan. Iltimos, GPS xizmatini yoqing.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.riskRed,
                  ),
                ),
              ),
            ],
          ),
        );
      case LocationState.available:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shifoxonalar & Klinikalar'),
      ),
      body: Column(
        children: [
          _buildSearchAndFilters(),
          _buildLocationStatusCard(),
          Expanded(
            child: _filteredHospitals.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.local_hospital_rounded,
                    title: 'Klinika topilmadi',
                    subtitle: 'Boshqa qidiruv so\'zi yoki hududni tanlab ko\'ring.',
                    buttonLabel: 'Filtrlarni tozalash',
                    onButtonPressed: () {
                      setState(() {
                        _searchController.clear();
                        _searchQuery = '';
                        _selectedRegion = 'Barchasi';
                        _selectedSpecialty = 'Barchasi';
                        _openOnly = false;
                        _selectedChip = 'Barchasi';
                      });
                      _applyFilters();
                    },
                  )
                : RefreshIndicator(
                    onRefresh: () async {
                      _checkLocationPermissionSilent();
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 120),
                      itemCount: _filteredHospitals.length,
                      itemBuilder: (_, i) {
                        final hospital = _filteredHospitals[i];
                        return AnimatedListItem(
                          index: i,
                          child: HospitalCard(
                            hospital: hospital,
                            onTapDetails: () => _showHospitalDetails(hospital),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        children: [
          AppTextField(
            controller: _searchController,
            hintText: 'Klinika nomi yoki manzilini qidiring...',
            prefixIcon: Icons.search_rounded,
            onChanged: (v) {
              setState(() => _searchQuery = v);
              _applyFilters();
            },
          ),
          const SizedBox(height: 8),
          _buildFilterChips(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedRegion,
                      isExpanded: true,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                      onChanged: (v) {
                        setState(() => _selectedRegion = v!);
                        _applyFilters();
                      },
                      items: ['Barchasi', ...AppConstants.regions]
                          .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                          .toList(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedSpecialty,
                      isExpanded: true,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                      onChanged: (v) {
                        setState(() => _selectedSpecialty = v!);
                        _applyFilters();
                      },
                      items: _allSpecialties
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final chips = ['Barchasi', 'Yaqin', 'Ochiq', 'Klinika', 'Shifoxona', 'Diagnostika'];
    return SizedBox(
      height: 38,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        itemBuilder: (context, index) {
          final chip = chips[index];
          final isSelected = _selectedChip == chip;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(chip),
              selected: isSelected,
              selectedColor: AppTheme.primaryBlue.withOpacity(0.12),
              backgroundColor: AppTheme.surfaceVariant,
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? AppTheme.primaryBlue : AppTheme.textSecondary,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected ? AppTheme.primaryBlue.withOpacity(0.3) : AppTheme.borderLight,
                ),
              ),
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedChip = chip;
                  });
                  _applyFilters();
                }
              },
            ),
          );
        },
      ),
    );
  }
}
