import 'package:flutter_test/flutter_test.dart';
import 'package:gather/providers/database_provider.dart';

void main() {
  group('RecentObservation', () {
    test('serializes and deserializes correctly', () {
      final now = DateTime(2026, 12, 8, 8, 30);
      final entry = RecentObservation(
        paramType: 'RAINFALL',
        stationId: 'CSRF001',
        value: 12.5,
        unit: 'mm',
        timestamp: now,
      );

      final roundTrip = RecentObservation.fromJson(entry.toJson());
      expect(roundTrip.paramType, 'RAINFALL');
      expect(roundTrip.stationId, 'CSRF001');
      expect(roundTrip.value, 12.5);
      expect(roundTrip.unit, 'mm');
      expect(roundTrip.timestamp, now);
    });
  });
}
