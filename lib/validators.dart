/// Input checks shared by the sign-up form and the "Add New Friend" dialog.
library;

/// Phone numbers must start with `01`, on sign-up and when adding a friend.
bool isValidPhoneNumber(String phone) => phone.startsWith('01');

/// Checks a phone number typed into the "Add New Friend" dialog before it is
/// looked up in the database.
///
/// Returns the message to show the user, or `null` if the number can be
/// looked up. [ownPhone] is the signed-in user's number and [friendPhones]
/// are the numbers of their current friends.
String? validateFriendPhone(
  String phone, {
  required String ownPhone,
  required Iterable<String> friendPhones,
}) {
  if (!isValidPhoneNumber(phone)) {
    return 'Number must start with 01.';
  }
  if (phone == ownPhone) {
    return 'Cannot add yourself.';
  }
  if (friendPhones.contains(phone)) {
    return 'This person is already your friend.';
  }
  return null;
}
