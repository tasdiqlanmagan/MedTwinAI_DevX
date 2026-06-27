import 'package:flutter_test/flutter_test.dart';
import 'package:medtwin_ai/services/risk/risk_engine.dart';
import 'package:medtwin_ai/data/models/ai_analysis_result.dart';

void main() {
  late RiskEngine engine;

  setUp(() {
    engine = RiskEngine();
  });

  group('RiskEngine', () {
    test('returns GREEN for mild symptoms', () {
      final result = engine.evaluate('Ozgina bosh og\'riq bor');
      expect(result.riskLevel, RiskLevel.green);
    });

    test('returns YELLOW for high blood pressure', () {
      final result = engine.evaluate('Qon bosimim 150/95 bo\'ldi');
      expect(result.riskLevel, RiskLevel.yellow);
    });

    test('returns YELLOW for fever', () {
      final result = engine.evaluate('Isitma bor, harorat 38 daraja');
      expect(result.riskLevel, RiskLevel.yellow);
    });

    test('returns RED for chest pain', () {
      final result =
          engine.evaluate('Ko\'krak og\'rig\'i bor, nafas olish qiyin');
      expect(result.riskLevel, RiskLevel.red);
    });

    test('returns RED for very high BP', () {
      final result = engine.evaluate('Qon bosimim 180/120 ga ko\'tarildi');
      expect(result.riskLevel, RiskLevel.red);
    });

    test('returns RED for loss of consciousness', () {
      final result = engine.evaluate('Bemor hush ketdi, hushini yo\'qotdi');
      expect(result.riskLevel, RiskLevel.red);
    });

    test('returns RED for breathing difficulty', () {
      final result = engine.evaluate('Nafas ololmayapman, bo\'g\'ilish bor');
      expect(result.riskLevel, RiskLevel.red);
    });

    test('includes warning signs for red risk', () {
      final result = engine.evaluate('Ko\'krak og\'rig\'i bor');
      expect(result.warningSigns, isNotEmpty);
    });
  });
}
