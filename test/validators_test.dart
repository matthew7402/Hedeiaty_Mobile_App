import 'package:flutter_test/flutter_test.dart';
import 'package:project/validators.dart';

void main() {
  group('isValidPhoneNumber', () {
    test('accepts numbers that start with 01', () {
      expect(isValidPhoneNumber('01012345678'), isTrue);
      expect(isValidPhoneNumber('01'), isTrue);
    });

    test('rejects any other prefix', () {
      expect(isValidPhoneNumber('+201012345678'), isFalse);
      expect(isValidPhoneNumber('1012345678'), isFalse);
      expect(isValidPhoneNumber(''), isFalse);
    });
  });

  group('validateFriendPhone', () {
    const ownPhone = '01000000000';
    const friendPhones = ['01111111111', '01222222222'];

    String? validate(String phone) {
      return validateFriendPhone(
        phone,
        ownPhone: ownPhone,
        friendPhones: friendPhones,
      );
    }

    test('allows a well-formed number that is not yet a friend', () {
      expect(validate('01555555555'), isNull);
    });

    test('rejects a number without the 01 prefix', () {
      expect(validate('0255555555'), 'Number must start with 01.');
    });

    test("rejects the user's own number", () {
      expect(validate(ownPhone), 'Cannot add yourself.');
    });

    test('rejects a number that is already a friend', () {
      expect(validate('01222222222'), 'This person is already your friend.');
    });
  });
}
