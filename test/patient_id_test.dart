import 'package:flutter_test/flutter_test.dart';
import 'package:medtwin_ai/data/local/local_storage_service.dart';

void main() {
  group('Patient ID Generation', () {
    // Note: LocalStorageService.generatePatientId() is a pure function
    // so we can test it without initializing SharedPreferences.

    late LocalStorageService service;

    setUp(() {
      service = LocalStorageService.instance;
    });

    test('generated ID matches MT-YYYY-XXXXXX format', () {
      final id = service.generatePatientId();
      final pattern = RegExp(r'^MT-\d{4}-\d{6}$');
      expect(pattern.hasMatch(id), isTrue,
          reason: 'ID "$id" does not match MT-YYYY-XXXXXX format');
    });

    test('generated ID starts with MT-', () {
      final id = service.generatePatientId();
      expect(id.startsWith('MT-'), isTrue);
    });

    test('generated ID contains current year', () {
      final id = service.generatePatientId();
      final year = DateTime.now().year.toString();
      expect(id.contains(year), isTrue,
          reason: 'ID "$id" does not contain year $year');
    });

    test('generated IDs are different across calls', () {
      // With 900000 possible values, collision is extremely unlikely
      final ids = List.generate(5, (_) => service.generatePatientId());
      final uniqueIds = ids.toSet();
      expect(uniqueIds.length, equals(5),
          reason: 'Generated IDs are not unique: $ids');
    });

    test('6-digit suffix is between 100000 and 999999', () {
      for (int i = 0; i < 10; i++) {
        final id = service.generatePatientId();
        final suffix = int.parse(id.split('-').last);
        expect(suffix, greaterThanOrEqualTo(100000));
        expect(suffix, lessThanOrEqualTo(999999));
      }
    });
  });
}
