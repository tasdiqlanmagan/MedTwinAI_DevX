// Loyiha DevX jamoasi tomonidan tuzildi!!!
import '../models/doctor.dart';

class MockDoctors {
  MockDoctors._();

  static final List<Doctor> all = [
    // ── Terapevtlar (3) ──────────────────────────────────────────────────────
    const Doctor(
      id: 'd001',
      fullName: 'Karimov Alisher Baxtiyorovich',
      specialty: 'Terapevt',
      clinicName: 'Toshkent Shahar Klinik Shifoxonasi',
      region: 'Toshkent shahri',
      experienceYears: 14,
      rating: 4.8,
      isOnline: true,
      chatAvailable: true,
      videoAvailable: true,
      nextAvailableTime: 'Bugun 15:00',
      telegramUsername: '@dr_karimov',
      phone: '+998901234501',
      videoRoomUrl: 'https://meet.jit.si/MedTwin-dr-karimov',
    ),
    const Doctor(
      id: 'd002',
      fullName: 'Nazarova Dilnoza Hamidovna',
      specialty: 'Terapevt',
      clinicName: 'Yunusobod Tibbiyot Markazi',
      region: 'Toshkent shahri',
      experienceYears: 9,
      rating: 4.6,
      isOnline: false,
      chatAvailable: true,
      videoAvailable: false,
      nextAvailableTime: 'Ertaga 09:00',
      telegramUsername: '@dr_nazarova_d',
      phone: '+998901234502',
      videoRoomUrl: null,
    ),
    const Doctor(
      id: 'd003',
      fullName: 'Toshmatov Nodir Ravshanbek o\'g\'li',
      specialty: 'Terapevt',
      clinicName: 'Samarqand Viloyat Shifoxonasi',
      region: 'Samarqand viloyati',
      experienceYears: 18,
      rating: 4.9,
      isOnline: true,
      chatAvailable: true,
      videoAvailable: true,
      nextAvailableTime: 'Bugun 17:30',
      telegramUsername: '@dr_toshmatov',
      phone: '+998901234503',
      videoRoomUrl: 'https://meet.jit.si/MedTwin-dr-toshmatov',
    ),

    // ── Kardiologlar (2) ─────────────────────────────────────────────────────
    const Doctor(
      id: 'd004',
      fullName: 'Raximov Sardor Ulugbek o\'g\'li',
      specialty: 'Kardiolog',
      clinicName: 'Republican Kardiologiya Markazi',
      region: 'Toshkent shahri',
      experienceYears: 22,
      rating: 4.9,
      isOnline: true,
      chatAvailable: true,
      videoAvailable: true,
      nextAvailableTime: 'Bugun 16:00',
      telegramUsername: '@dr_rakhimov_cardio',
      phone: '+998901234504',
      videoRoomUrl: 'https://meet.jit.si/MedTwin-dr-rakhimov',
    ),
    const Doctor(
      id: 'd005',
      fullName: 'Yusupova Feruza Baxtiyor qizi',
      specialty: 'Kardiolog',
      clinicName: 'Chilonzor Tibbiyot Markazi',
      region: 'Toshkent shahri',
      experienceYears: 11,
      rating: 4.7,
      isOnline: false,
      chatAvailable: true,
      videoAvailable: true,
      nextAvailableTime: 'Ertaga 10:30',
      telegramUsername: '@dr_yusupova_f',
      phone: '+998901234505',
      videoRoomUrl: 'https://meet.jit.si/MedTwin-dr-yusupova',
    ),

    // ── Endokrinologlar (2) ──────────────────────────────────────────────────
    const Doctor(
      id: 'd006',
      fullName: 'Mirzo\'yev Jahongir Komilovich',
      specialty: 'Endokrinolog',
      clinicName: 'Endokrinologiya Ilmiy Markazi',
      region: 'Toshkent shahri',
      experienceYears: 16,
      rating: 4.8,
      isOnline: true,
      chatAvailable: true,
      videoAvailable: true,
      nextAvailableTime: 'Bugun 18:00',
      telegramUsername: '@dr_mirzoyev_endo',
      phone: '+998901234506',
      videoRoomUrl: 'https://meet.jit.si/MedTwin-dr-mirzoyev',
    ),
    const Doctor(
      id: 'd007',
      fullName: 'Saidova Mohira Otajonovna',
      specialty: 'Endokrinolog',
      clinicName: 'Namangan Viloyat Shifoxonasi',
      region: 'Namangan viloyati',
      experienceYears: 8,
      rating: 4.5,
      isOnline: false,
      chatAvailable: true,
      videoAvailable: false,
      nextAvailableTime: 'Ertaga 11:00',
      telegramUsername: '@dr_saidova_m',
      phone: '+998901234507',
      videoRoomUrl: null,
    ),

    // ── Nevrologlar (2) ──────────────────────────────────────────────────────
    const Doctor(
      id: 'd008',
      fullName: 'Xolmatov Bekzod Farhodovich',
      specialty: 'Nevrolog',
      clinicName: 'Neyrologiya va Neyrojarrohlik Markazi',
      region: 'Toshkent shahri',
      experienceYears: 19,
      rating: 4.9,
      isOnline: true,
      chatAvailable: true,
      videoAvailable: true,
      nextAvailableTime: 'Bugun 14:00',
      telegramUsername: '@dr_xolmatov_neuro',
      phone: '+998901234508',
      videoRoomUrl: 'https://meet.jit.si/MedTwin-dr-xolmatov',
    ),
    const Doctor(
      id: 'd009',
      fullName: 'Ergasheva Sitora Mansur qizi',
      specialty: 'Nevrolog',
      clinicName: 'Farg\'ona Viloyat Klinik Shifoxonasi',
      region: 'Farg\'ona viloyati',
      experienceYears: 7,
      rating: 4.4,
      isOnline: false,
      chatAvailable: true,
      videoAvailable: false,
      nextAvailableTime: 'Ertaga 09:30',
      telegramUsername: '@dr_ergasheva_s',
      phone: '+998901234509',
      videoRoomUrl: null,
    ),

    // ── Dermatolog (1) ───────────────────────────────────────────────────────
    const Doctor(
      id: 'd010',
      fullName: 'Qodirov Sherzod Nurbek o\'g\'li',
      specialty: 'Dermatolog',
      clinicName: 'Dermatologiya va Venerologiya Klinikasi',
      region: 'Toshkent shahri',
      experienceYears: 12,
      rating: 4.7,
      isOnline: true,
      chatAvailable: true,
      videoAvailable: true,
      nextAvailableTime: 'Bugun 16:30',
      telegramUsername: '@dr_qodirov_derm',
      phone: '+998901234510',
      videoRoomUrl: 'https://meet.jit.si/MedTwin-dr-qodirov',
    ),

    // ── Pulmonolog (1) ───────────────────────────────────────────────────────
    const Doctor(
      id: 'd011',
      fullName: 'Botirov Anvar Muhammadali o\'g\'li',
      specialty: 'Pulmonolog',
      clinicName: 'Nafas Olish Kasalliklari Markazi',
      region: 'Toshkent shahri',
      experienceYears: 20,
      rating: 4.8,
      isOnline: true,
      chatAvailable: true,
      videoAvailable: true,
      nextAvailableTime: 'Bugun 15:30',
      telegramUsername: '@dr_botirov_pulmo',
      phone: '+998901234511',
      videoRoomUrl: 'https://meet.jit.si/MedTwin-dr-botirov',
    ),

    // ── Gastroenterolog (1) ──────────────────────────────────────────────────
    const Doctor(
      id: 'd012',
      fullName: 'Usmonova Kamola Hamza qizi',
      specialty: 'Gastroenterolog',
      clinicName: 'Gastroenterologiya Klinikasi',
      region: 'Toshkent shahri',
      experienceYears: 13,
      rating: 4.6,
      isOnline: false,
      chatAvailable: true,
      videoAvailable: true,
      nextAvailableTime: 'Ertaga 12:00',
      telegramUsername: '@dr_usmonova_gastro',
      phone: '+998901234512',
      videoRoomUrl: 'https://meet.jit.si/MedTwin-dr-usmonova',
    ),
  ];

  /// Filter by specialty (case-insensitive)
  static List<Doctor> bySpecialty(String specialty) {
    return all
        .where((d) =>
            d.specialty.toLowerCase() == specialty.toLowerCase())
        .toList();
  }

  /// Filter by list of specialties
  static List<Doctor> bySpecialties(List<String> specialties) {
    final lower = specialties.map((s) => s.toLowerCase()).toSet();
    final results = all
        .where((d) => lower.contains(d.specialty.toLowerCase()))
        .toList();
    // Sort: online first, then by rating
    results.sort((a, b) {
      if (a.isOnline && !b.isOnline) return -1;
      if (!a.isOnline && b.isOnline) return 1;
      return b.rating.compareTo(a.rating);
    });
    return results;
  }

  /// Terapevt fallback
  static List<Doctor> terapevts() => bySpecialty('Terapevt');
}
