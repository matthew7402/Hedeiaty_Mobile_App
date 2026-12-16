// FriendsController.dart

import 'DatabaseClass.dart';
import 'Friend.dart';

class FriendsController {
  Future<List<Friend>> getFriends(Friend friend) async {
    List<Friend> FriendList = [];

    DatabaseClass databaseee=DatabaseClass();
    List<int> friendsIDs = await friend.getFriendIds(databaseee) as List<
        int>;
    for (int friendId in friendsIDs) {
      print(friendId);
      // Create the Friend object for each friendId
      Friend? friendObject = await Friend.CreateByID(friendId, databaseee);
      if (friendObject != null) {
        FriendList.add(friendObject);
      } else {
        print("Friend with ID $friendId is null and will be skipped.");
      }

    }
    return FriendList;
  }
  Future<void> addFriendship(int id1,String number) async {
    DatabaseClass databaseee=DatabaseClass();

    int id2 = await Friend.GetByPhone(number, databaseee);

    await Friend.AddFriend(id1, id2, databaseee);


  }
  Future<int> getnumber(Friend f){
    DatabaseClass databaseee=DatabaseClass();

    return f.GetNumberEvents(databaseee);
  }
  Future<bool> CheckFriends(String Phone1,String Phone2) async {
   return await Friend.CheckFriend(Phone1, Phone2);
  }
}
