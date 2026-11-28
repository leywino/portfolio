import 'package:flutter_test/flutter_test.dart';
import 'package:personal_portfolio/extensions/datetime_ex.dart';

void main() {
  group('DateTime.toMonthAndYear', () {
    test('formats the month name in upper case with the year', () {
      expect(DateTime(2024, 1, 15).toMonthAndYear(), 'JANUARY 2024');
      expect(DateTime(2025, 12, 31).toMonthAndYear(), 'DECEMBER 2025');
    });

    test('does not zero-pad the year', () {
      expect(DateTime(987, 3, 1).toMonthAndYear(), 'MARCH 987');
    });

    test('ignores the day and time parts', () {
      expect(
        DateTime(2023, 6, 1, 23, 59, 59).toMonthAndYear(),
        DateTime(2023, 6, 30).toMonthAndYear(),
      );
    });

    test('handles every month', () {
      const List<String> months = <String>[
        'JANUARY',
        'FEBRUARY',
        'MARCH',
        'APRIL',
        'MAY',
        'JUNE',
        'JULY',
        'AUGUST',
        'SEPTEMBER',
        'OCTOBER',
        'NOVEMBER',
        'DECEMBER',
      ];

      for (int month = 1; month <= 12; month++) {
        expect(
          DateTime(2026, month, 1).toMonthAndYear(),
          '${months[month - 1]} 2026',
        );
      }
    });
  });
}
