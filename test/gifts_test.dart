import 'package:flutter_test/flutter_test.dart';
import 'package:project/Gifts.dart';

Map<String, dynamic> giftRow({
  int status = 0,
  int published = 0,
  int pledgedID = 0,
}) {
  return {
    'id': 3,
    'name': 'Headphones',
    'description': 'Wireless, over-ear',
    'category': 'Electronics',
    'price': 1500,
    'status': status,
    'published': published,
    'eventID': 7,
    'pledgedID': pledgedID,
    'img': 'aGVsbG8=',
  };
}

void main() {
  group('Gifts.fromMap', () {
    test('reads every column of a Gifts row', () {
      final gift = Gifts.fromMap(giftRow());

      expect(gift.id, 3);
      expect(gift.Name, 'Headphones');
      expect(gift.description, 'Wireless, over-ear');
      expect(gift.Category, 'Electronics');
      expect(gift.price, 1500);
      expect(gift.eventID, 7);
      expect(gift.pledgerID, 0);
      expect(gift.img, 'aGVsbG8=');
    });

    test('maps the integer status column to the pledged flag', () {
      expect(Gifts.fromMap(giftRow(status: 1)).status, isTrue);
      expect(Gifts.fromMap(giftRow(status: 0)).status, isFalse);
    });

    test('maps the integer published column to a bool', () {
      expect(Gifts.fromMap(giftRow(published: 1)).published, isTrue);
      expect(Gifts.fromMap(giftRow(published: 0)).published, isFalse);
    });

    test('reads the pledgedID column into pledgerID', () {
      final gift = Gifts.fromMap(giftRow(status: 1, pledgedID: 42));

      expect(gift.status, isTrue);
      expect(gift.pledgerID, 42);
    });
  });
}
