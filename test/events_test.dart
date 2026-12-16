import 'package:flutter_test/flutter_test.dart';
import 'package:project/Events.dart';

void main() {
  group('Events.fromMap', () {
    test('reads every column of an Events row', () {
      final event = Events.fromMap({
        'id': 7,
        'name': 'Birthday',
        'date': '2024-12-05 18:30:00.000',
        'location': 'Cairo',
        'description': 'Dinner with friends',
        'userID': 42,
      });

      expect(event.id, 7);
      expect(event.Name, 'Birthday');
      expect(event.date, DateTime(2024, 12, 5, 18, 30));
      expect(event.location, 'Cairo');
      expect(event.description, 'Dinner with friends');
      expect(event.userID, 42);
    });

    test('reads back dates stored with DateTime.toString()', () {
      // AddEvent and updateEvent write the date column as date.toString().
      final date = DateTime(2025, 1, 31, 9, 5);
      final event = Events.fromMap({
        'id': 1,
        'name': 'Graduation',
        'date': date.toString(),
        'location': 'Hall A',
        'description': '',
        'userID': 1,
      });

      expect(event.date, date);
    });
  });

  group('Events.statusLabel', () {
    final party = Events(1, 'Party', DateTime(2024, 12, 5, 20), 'Home', '', 1);

    test('is Upcoming before the event starts', () {
      expect(party.statusLabel(DateTime(2024, 12, 5, 19, 59)), 'Upcoming');
    });

    test('is still Upcoming at the exact start time', () {
      expect(party.statusLabel(DateTime(2024, 12, 5, 20)), 'Upcoming');
    });

    test('is Past once the start time has gone by', () {
      expect(party.statusLabel(DateTime(2024, 12, 5, 20, 1)), 'Past');
    });

    test('compares against the current time by default', () {
      final old = Events(2, 'Old', DateTime(2000), 'Home', '', 1);
      final later = Events(3, 'Later', DateTime(2100), 'Home', '', 1);

      expect(old.statusLabel(), 'Past');
      expect(later.statusLabel(), 'Upcoming');
    });
  });
}
