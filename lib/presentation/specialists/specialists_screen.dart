// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/doctor.dart';
import '../../data/mock/mock_doctors.dart';
import '../widgets/doctor_card.dart';
import '../widgets/specialist_category_card.dart';
import '../widgets/app_text_field.dart';
import '../widgets/status_badge.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/animated_list_item.dart';
import '../widgets/section_header.dart';
import '../doctor_chat/doctor_chat_screen.dart';

class SpecialistsScreen extends StatefulWidget {
  final List<String>? specialties;

  const SpecialistsScreen({super.key, this.specialties});

  @override
  State<SpecialistsScreen> createState() => _SpecialistsScreenState();
}

class _SpecialistsScreenState extends State<SpecialistsScreen> {
  String _selectedSpecialty = 'Barchasi';
  String _selectedRegion = 'Barchasi';
  String _searchQuery = '';
  bool _onlineOnly = false;

  List<String> _allSpecialties = [];
  List<Doctor> _filteredDoctors = [];

  final List<Map<String, dynamic>> _categories = const [
    {
      'title': 'Terapevt',
      'description': 'Umumiy shikoyatlar va birlamchi tibbiy ko‘rik',
      'icon': Icons.medical_services_outlined,
      'count': '3 ta shifokor',
      'online': true,
    },
    {
      'title': 'Kardiolog',
      'description': 'Qon bosimi, yurak og‘riqlari va ko‘krak sohasidagi shikoyatlar',
      'icon': Icons.favorite_border_rounded,
      'count': '2 ta shifokor',
      'online': true,
    },
    {
      'title': 'Endokrinolog',
      'description': 'Qandli diabet, gormonal buzilishlar va qalqonsimon bez',
      'icon': Icons.water_drop_outlined,
      'count': '2 ta shifokor',
      'online': false,
    },
    {
      'title': 'Nevrolog',
      'description': 'Bosh og‘rig‘i, uyqusizlik, asab va umurtqa kasalliklari',
      'icon': Icons.psychology_outlined,
      'count': '2 ta shifokor',
      'online': true,
    },
    {
      'title': 'Dermatolog',
      'description': 'Teri toshmalari, qichishish va teri kasalliklari',
      'icon': Icons.bubble_chart_outlined,
      'count': '1 ta shifokor',
      'online': true,
    },
    {
      'title': 'Pulmonolog',
      'description': 'Nafas qisishi, o\'pka, bronxit va surunkali yo\'tal',
      'icon': Icons.air_rounded,
      'count': '1 ta shifokor',
      'online': true,
    },
    {
      'title': 'Gastroenterolog',
      'description': 'Qorin og‘riqlari, jigar, oshqozon-ichak va hazm tizimi',
      'icon': Icons.restaurant_menu_outlined,
      'count': '1 ta shifokor',
      'online': false,
    },
    {
      'title': 'Allergolog',
      'description': 'Mavsumiy allergiya, aksirish, burun bitishi va toshmalar',
      'icon': Icons.coronavirus_outlined,
      'count': '0 ta shifokor',
      'online': false,
    },
    {
      'title': 'Shoshilinch yordam',
      'description': 'Tezkor tibbiy yordam chaqirish va 103 xizmati',
      'icon': Icons.emergency_outlined,
      'count': 'Tez yordam',
      'online': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    final specialtiesList = MockDoctors.all.map((d) => d.specialty).toSet().toList()..sort();
    _allSpecialties = ['Barchasi', ...specialtiesList];

    if (widget.specialties != null && widget.specialties!.isNotEmpty) {
      _selectedSpecialty = widget.specialties!.first;
    }

    _applyFilters();
  }

  void _applyFilters() {
    setState(() {
      _filteredDoctors = MockDoctors.all.where((doc) {
        final matchesSpecialty =
            _selectedSpecialty == 'Barchasi' || doc.specialty == _selectedSpecialty;
        final matchesRegion = _selectedRegion == 'Barchasi' || doc.region == _selectedRegion;
        final matchesOnline = !_onlineOnly || doc.isOnline;
        final matchesSearch = _searchQuery.isEmpty ||
            doc.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            doc.specialty.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            doc.clinicName.toLowerCase().contains(_searchQuery.toLowerCase());

        return matchesSpecialty && matchesRegion && matchesOnline && matchesSearch;
      }).toList();

      _filteredDoctors.sort((a, b) {
        if (a.isOnline && !b.isOnline) return -1;
        if (!a.isOnline && b.isOnline) return 1;
        return b.rating.compareTo(a.rating);
      });
    });
  }

  void _handleCategoryTap(Map<String, dynamic> cat) {
    if (cat['title'] == 'Shoshilinch yordam') {
      _showEmergencyCallDialog();
    } else {
      setState(() {
        _selectedSpecialty = cat['title'];
      });
      _applyFilters();
    }
  }

  void _showEmergencyCallDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: const [
            Icon(Icons.emergency_rounded, color: AppTheme.riskRed, size: 28),
            SizedBox(width: 10),
            Text('Shoshilinch yordam'),
          ],
        ),
        content: const Text(
          'Og\'ir yoki hayotga xavf soluvchi belgilarda darhol Tez Tibbiy Yordam (103) xizmatiga qo\'ng\'iroq qiling.\n\n'
          'MedTwin AI shoshilinch yordam o\'rnini bosa olmaydi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              final uri = Uri.parse('tel:103');
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.riskRed,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            icon: const Icon(Icons.call, color: Colors.white, size: 16),
            label: const Text(
              '103 - Tez yordam',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showCategories = _selectedSpecialty == 'Barchasi' &&
        _searchQuery.isEmpty &&
        _selectedRegion == 'Barchasi' &&
        !_onlineOnly;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mutaxassislar'),
        leading: !showCategories
            ? BackButton(
                onPressed: () {
                  setState(() {
                    _selectedSpecialty = 'Barchasi';
                    _searchQuery = '';
                    _selectedRegion = 'Barchasi';
                    _onlineOnly = false;
                  });
                  _applyFilters();
                },
              )
            : null,
      ),
      body: Column(
        children: [
          // Search & Filter Panel
          _buildSearchAndFilters(),
          Expanded(
            child: showCategories ? _buildCategoriesGrid() : _buildDoctorsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Input
          AppTextField(
            hintText: 'Mutaxassis yoki shifokor qidirish...',
            prefixIcon: Icons.search_rounded,
            onChanged: (val) {
              setState(() => _searchQuery = val);
              _applyFilters();
            },
          ),
          const SizedBox(height: 10),
          // Region selector and Online toggle
          Row(
            children: [
              // Region drop
              Expanded(
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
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
              const SizedBox(width: 12),
              // Online Badge toggle
              GestureDetector(
                onTap: () {
                  setState(() => _onlineOnly = !_onlineOnly);
                  _applyFilters();
                },
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: _onlineOnly ? AppTheme.softGreenBg : AppTheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _onlineOnly ? AppTheme.softGreen.withOpacity(0.5) : AppTheme.borderLight,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _onlineOnly ? AppTheme.softGreen : AppTheme.textHint,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Online shifokorlar',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _onlineOnly ? AppTheme.softGreen : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildCategoriesGrid() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 120),
      children: [
        const SectionHeader(
          title: 'Yo\'nalishlar bo\'yicha saralash',
          padding: EdgeInsets.only(bottom: 12),
        ),
        ..._categories.asMap().entries.map((entry) {
          final index = entry.key;
          final cat = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AnimatedListItem(
              index: index,
              child: SpecialistCategoryCard(
                title: cat['title'] as String,
                description: cat['description'] as String,
                icon: cat['icon'] as IconData,
                doctorCountText: cat['count'] as String,
                isOnlineAvailable: cat['online'] as bool,
                onTap: () => _handleCategoryTap(cat),
              ),
            ),
          );
        }),
        const SizedBox(height: 0),
      ],
    );
  }

  Widget _buildDoctorsList() {
    if (_filteredDoctors.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.person_search_rounded,
        title: 'Mutaxassis topilmadi',
        subtitle: 'Boshqa qidiruv so\'zi yoki filtrlarni sinab ko\'ring.',
        buttonLabel: 'Filtrlarni tozalash',
        onButtonPressed: () {
          setState(() {
            _selectedSpecialty = 'Barchasi';
            _searchQuery = '';
            _selectedRegion = 'Barchasi';
            _onlineOnly = false;
          });
          _applyFilters();
        },
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        _applyFilters();
      },
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 120),
        itemCount: _filteredDoctors.length,
        itemBuilder: (_, i) {
          final doc = _filteredDoctors[i];
          return AnimatedListItem(
            index: i,
            child: DoctorCard(
              doctor: doc,
              onChat: () => _openChat(doc),
              onVideo: () => _openVideo(doc),
              onAppointment: () => _showAppointmentDialog(doc),
            ),
          );
        },
      ),
    );
  }

  void _openChat(Doctor doctor) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DoctorChatScreen(doctor: doctor)),
    );
  }

  Future<void> _openVideo(Doctor doctor) async {
    if (doctor.videoRoomUrl == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Video maslahat xonasi faol emas')),
        );
      }
      return;
    }
    final uri = Uri.parse(doctor.videoRoomUrl!);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showAppointmentDialog(Doctor doctor) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.check_circle_rounded, color: AppTheme.softGreen, size: 48),
        title: const Text('So\'rov yuborildi ✓'),
        content: Text(
          '${doctor.fullName} shifokoriga qabul so\'rovi yuborildi.\n\n'
          'Tasdiqlash xabari profilingizga yoki SMS orqali yuboriladi.',
          textAlign: TextAlign.center,
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Yaxshi'),
            ),
          ),
        ],
      ),
    );
  }
}
