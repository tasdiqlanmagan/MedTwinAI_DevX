import 'package:flutter_test/flutter_test.dart';
import 'package:medtwin_ai/data/models/medication_reminder.dart';

void main() {
  group('MedicationReminder Model', () {
    final now = DateTime.now();
    final reminder = MedicationReminder(
      id: 'rem_123',
      patientId: 'pat_456',
      medicineName: 'Metformin',
      dosage: '500',
      unit: 'mg',
      instructions: 'Ovqatdan keyin',
      timesPerDay: 2,
      reminderTimes: const ['08:00', '20:00'],
      startDate: now,
      isActive: true,
      source: 'doctorApproved',
      doctorName: 'Dr. Alimov',
      createdAt: now,
      updatedAt: now,
    );

    test('toJson and fromJson serialize correctly', () {
      final json = reminder.toJson();
      expect(json['id'], equals('rem_123'));
      expect(json['medicineName'], equals('Metformin'));
      expect(json['dosage'], equals('500'));
      expect(json['unit'], equals('mg'));
      expect(json['instructions'], equals('Ovqatdan keyin'));
      expect(json['timesPerDay'], equals(2));
      expect(json['reminderTimes'], equals(['08:00', '20:00']));
      expect(json['isActive'], isTrue);
      expect(json['source'], equals('doctorApproved'));
      expect(json['doctorName'], equals('Dr. Alimov'));

      final parsed = MedicationReminder.fromJson(json);
      expect(parsed.id, equals(reminder.id));
      expect(parsed.patientId, equals(reminder.patientId));
      expect(parsed.medicineName, equals(reminder.medicineName));
      expect(parsed.dosage, equals(reminder.dosage));
      expect(parsed.unit, equals(reminder.unit));
      expect(parsed.instructions, equals(reminder.instructions));
      expect(parsed.timesPerDay, equals(reminder.timesPerDay));
      expect(parsed.reminderTimes, equals(reminder.reminderTimes));
      expect(parsed.isActive, equals(reminder.isActive));
      expect(parsed.source, equals(reminder.source));
      expect(parsed.doctorName, equals(reminder.doctorName));
    });

    test('copyWith works correctly', () {
      final copied = reminder.copyWith(isActive: false, dosage: '1000');
      expect(copied.id, equals(reminder.id));
      expect(copied.isActive, isFalse);
      expect(copied.dosage, equals('1000'));
      expect(copied.medicineName, equals('Metformin'));
    });

    test('fromJsonString parses valid JSON string', () {
      final jsonStr = reminder.toJsonString();
      final parsed = MedicationReminder.fromJsonString(jsonStr);
      expect(parsed.medicineName, equals('Metformin'));
      expect(parsed.dosage, equals('500'));
    });
  });
}
