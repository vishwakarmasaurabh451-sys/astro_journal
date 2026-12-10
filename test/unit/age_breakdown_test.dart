import 'package:astro_journal/features/home/domain/entities/age_breakdown.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AgeBreakdown.between', () {
    test('matches the Figma frame (22y 9m 20d 14h 8m 20s)', () {
      final age = AgeBreakdown.between(
        DateTime(2004, 2, 20, 9, 32),
        DateTime(2026, 12, 10, 23, 40, 20),
      );
      expect(
        age,
        const AgeBreakdown(
          years: 22,
          months: 9,
          days: 20,
          hours: 14,
          minutes: 8,
          seconds: 20,
        ),
      );
    });

    test('borrows correctly across month ends (31 Jan → 1 Mar)', () {
      final age = AgeBreakdown.between(
        DateTime(2023, 1, 31),
        DateTime(2023, 3, 1),
      );
      expect(age.months, 1);
      expect(age.days, 1);
    });

    test('borrows hours, minutes and seconds', () {
      final age = AgeBreakdown.between(
        DateTime(2000, 1, 1, 23, 59, 59),
        DateTime(2000, 1, 2, 0, 0, 0),
      );
      expect(
        age,
        const AgeBreakdown(
          years: 0,
          months: 0,
          days: 0,
          hours: 0,
          minutes: 0,
          seconds: 1,
        ),
      );
    });

    test('treats 28 Feb as the birthday of a 29 Feb birth in common years', () {
      final age = AgeBreakdown.between(
        DateTime(2004, 2, 29),
        DateTime(2025, 2, 28),
      );
      expect(
        age,
        const AgeBreakdown(
          years: 21,
          months: 0,
          days: 0,
          hours: 0,
          minutes: 0,
          seconds: 0,
        ),
      );
    });

    test('rejects a "now" before birth', () {
      expect(
        () => AgeBreakdown.between(DateTime(2020), DateTime(2019)),
        throwsArgumentError,
      );
    });
  });
}
