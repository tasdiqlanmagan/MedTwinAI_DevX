// Loyiha DevX jamoasi tomonidan tuzildi!!!
import '../models/hospital.dart';

class MockHospitals {
  MockHospitals._();

  static final List<Hospital> all = [
    const Hospital(
      id: 'h001',
      hospitalName: 'Akfa Medline Ko\'p Tarmoqli Tibbiyot Markazi',
      type: 'Xususiy',
      region: 'Toshkent shahri',
      address: 'Toshkent shahri, Olmazor tumani, Kichik halqa yo\'li, 5A',
      phone: '+998712033003',
      openHours: '24/7 (Kechayu-kunduz)',
      availableSpecialties: [
        'Kardiolog',
        'Nevrolog',
        'Gastroenterolog',
        'Dermatolog',
        'Terapevt'
      ],
      isOpenNow: true,
      latitude: 41.3444,
      longitude: 69.2081,
    ),
    const Hospital(
      id: 'h002',
      hospitalName: 'Respublika Shoshilinch Tibbiy Yordam Ilmiy Markazi (16-gorbolnitsa)',
      type: 'Davlat',
      region: 'Toshkent shahri',
      address: 'Toshkent shahri, Chilonzor tumani, Kichik halqa yo\'li, 2',
      phone: '+998712781504',
      openHours: '24/7 (Kechayu-kunduz)',
      availableSpecialties: [
        'Terapevt',
        'Kardiolog',
        'Nevrolog',
        'Pulmonolog'
      ],
      isOpenNow: true,
      latitude: 41.2829,
      longitude: 69.1915,
    ),
    const Hospital(
      id: 'h003',
      hospitalName: 'Samarqand Viloyat Ko\'p Tarmoqli Tibbiyot Markazi',
      type: 'Davlat',
      region: 'Samarqand viloyati',
      address: 'Samarqand shahri, Dahbed ko\'chasi, 145-uy',
      phone: '+998662335102',
      openHours: '08:00 - 18:00',
      availableSpecialties: [
        'Terapevt',
        'Nevrolog',
        'Endokrinolog',
        'Gastroenterolog'
      ],
      isOpenNow: true,
      latitude: 39.6703,
      longitude: 66.9452,
    ),
    const Hospital(
      id: 'h004',
      hospitalName: 'Shifo Nur Diagnostika va Davolash Markazi',
      type: 'Xususiy',
      region: 'Samarqand viloyati',
      address: 'Samarqand shahri, Gagarin ko\'chasi, 44-uy',
      phone: '+998662210003',
      openHours: '08:30 - 17:00',
      availableSpecialties: [
        'Dermatolog',
        'Kardiolog',
        'Terapevt'
      ],
      isOpenNow: false,
      latitude: 39.6582,
      longitude: 66.9247,
    ),
    const Hospital(
      id: 'h005',
      hospitalName: 'Farg\'ona Viloyat Klinik Shifoxonasi',
      type: 'Davlat',
      region: 'Farg\'ona viloyati',
      address: 'Farg\'ona shahri, Al-Fargoniy ko\'chasi, 24-uy',
      phone: '+998732440303',
      openHours: '24/7 (Kechayu-kunduz)',
      availableSpecialties: [
        'Terapevt',
        'Nevrolog',
        'Kardiolog',
        'Pulmonolog'
      ],
      isOpenNow: true,
      latitude: 40.3861,
      longitude: 71.7825,
    ),
    const Hospital(
      id: 'h006',
      hospitalName: 'Shifo Med Namangan Klinikasi',
      type: 'Xususiy',
      region: 'Namangan viloyati',
      address: 'Namangan shahri, Amir Temur ko\'chasi, 82-uy',
      phone: '+998692271010',
      openHours: '08:00 - 17:30',
      availableSpecialties: [
        'Gastroenterolog',
        'Terapevt',
        'Endokrinolog'
      ],
      isOpenNow: true,
      latitude: 40.9983,
      longitude: 71.6033,
    ),
    const Hospital(
      id: 'h007',
      hospitalName: 'Andijon Viloyat Kardiologiya Markazi',
      type: 'Davlat',
      region: 'Andijon viloyati',
      address: 'Andijon shahri, Sog\'lom avlod ko\'chasi, 12-uy',
      phone: '+998742232512',
      openHours: '24/7 (Kechayu-kunduz)',
      availableSpecialties: [
        'Kardiolog',
        'Terapevt'
      ],
      isOpenNow: true,
      latitude: 40.7634,
      longitude: 72.3275,
    ),
    const Hospital(
      id: 'h008',
      hospitalName: 'Buxoro Shifo Diagnostika Markazi',
      type: 'Xususiy',
      region: 'Buxoro viloyati',
      address: 'Buxoro shahri, Mustaqillik ko\'chasi, 18-uy',
      phone: '+998652230505',
      openHours: '08:00 - 18:00',
      availableSpecialties: [
        'Nevrolog',
        'Endokrinolog',
        'Dermatolog',
        'Terapevt'
      ],
      isOpenNow: false,
      latitude: 39.7712,
      longitude: 64.4258,
    ),
  ];

  /// Filter by region
  static List<Hospital> byRegion(String region) {
    if (region == 'Barchasi') return all;
    return all.where((h) => h.region.toLowerCase() == region.toLowerCase()).toList();
  }

  /// Filter by specialty
  static List<Hospital> bySpecialty(String specialty) {
    return all
        .where((h) => h.availableSpecialties.any(
            (s) => s.toLowerCase() == specialty.toLowerCase()))
        .toList();
  }

  /// Filter by region & specialty & openNow
  static List<Hospital> filter({
    required String region,
    required String specialty,
    required bool openOnly,
    required String search,
  }) {
    return all.where((h) {
      final matchesRegion = region == 'Barchasi' || h.region == region;
      final matchesSpecialty = specialty == 'Barchasi' ||
          h.availableSpecialties.any((s) => s.toLowerCase() == specialty.toLowerCase());
      final matchesOpen = !openOnly || h.isOpenNow;
      final matchesSearch = search.isEmpty ||
          h.hospitalName.toLowerCase().contains(search.toLowerCase()) ||
          h.address.toLowerCase().contains(search.toLowerCase());

      return matchesRegion && matchesSpecialty && matchesOpen && matchesSearch;
    }).toList();
  }
}
