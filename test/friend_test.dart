import 'package:flutter_test/flutter_test.dart';
import 'package:project/Friend.dart';

void main() {
  test('Friend.fromMap reads the upper-case columns of a User row', () {
    final friend = Friend.fromMap({
      'ID': 123456789,
      'NAME': 'Sara',
      'PREFERENCES': 'Books, coffee',
      'PHONENUMBER': '01012345678',
      'IMAGE': 'aGVsbG8=',
    });

    expect(friend.id, 123456789);
    expect(friend.name, 'Sara');
    expect(friend.preferences, 'Books, coffee');
    expect(friend.phone, '01012345678');
    expect(friend.encodedImage, 'aGVsbG8=');
  });
}
