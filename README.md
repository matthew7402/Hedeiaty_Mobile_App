# Hedeiaty

[![CI](https://github.com/matthew7402/Hedeiaty_Mobile_App/actions/workflows/ci.yml/badge.svg)](https://github.com/matthew7402/Hedeiaty_Mobile_App/actions/workflows/ci.yml)

Hedeiaty is a Flutter gift-list app built on Firebase. The name comes from
*hedeya* (هدية), Arabic for "gift". You create events, add the gifts you'd like
for each one, and publish them to your friends. Friends browse your published
gifts and pledge the one they'll bring. Once a gift is pledged, nobody else can
pledge it, and you get a notification.

It was built between October and December 2024, with Flutter, SQLite and
Firebase (Authentication and Realtime Database).

## Features

**Accounts**
- Email and password sign-up and sign-in with Firebase Authentication.
- Sign-up asks for a name, phone number, gift preferences and a profile photo
  from the gallery. The phone number must start with `01` and must not belong
  to another registered user.
- A profile page where you can edit your name, phone number and preferences,
  change your photo, and see the gifts you've pledged.

**Friends**
- Add a friend by phone number. The friendship is stored in both directions.
- The home screen lists your friends with their photo and their number of
  upcoming events, and you can search the list by name.

**Events and gifts**
- Create, edit and delete your events, each with a name, date and time,
  location and description. Each event is labelled *Upcoming* or *Past*, and
  the list can be sorted by date, name or location.
- Add, edit and delete gifts for each event, each with a name, description,
  category, price and photo. You can sort gifts by price, name or category.
- Gifts stay private until you publish them (the share button). Friends only
  see published gifts.
- Pledged gifts are highlighted and can no longer be edited or deleted.
  Deleting an event also deletes its gifts, through an `ON DELETE CASCADE`
  foreign key.

**Pledging**
- Open a friend's events, then an event's published gifts, then a gift, and
  pledge it. Whoever pledged a gift can also unpledge it.

**Notifications**
- When someone pledges or unpledges one of your gifts, you get a local
  notification. This only works while the app is running (see
  [Notifications](#notifications)).

## Architecture

```mermaid
flowchart LR
  V[Views] --> C[Controllers] --> M[Models]
  M -- SQL --> DB[(SQLite)]
  M -- push table after each write --> RTDB[(Firebase Realtime Database)]
  RTDB -- full pull on launch, then child listeners --> DB
  RTDB -- gift status changes --> L[GiftsListenerService] --> N[Local notification]
  A[Firebase Auth] -.-> V
```

### MVC layout

`lib/` is a flat folder. Its files split into MVC roles like this:

| Role | Files | What they do |
| --- | --- | --- |
| Model | `Events.dart`, `Gifts.dart`, `Friend.dart` | Data classes that hold their own persistence. They build SQL for the local database, map rows back into objects (`fromMap`) and push changes to Firebase after each write. `Friend` is the user model: the signed-in user and their friends are all `Friend` rows from the `User` table. |
| Controller | `EventsController.dart`, `GiftsController.dart`, `FriendController.dart` | Called by the views to load, add, edit and delete. They also filter a friend's gifts down to the published ones. |
| View | `main.dart` (home), `Sign in.dart`, `SignUp.dart`, `event_page.dart`, `Gift_page.dart`, `GiftDetails.dart`, `Profile_page.dart`, `PledgedGifts.dart` | Screens. The `_f` / `F` variants (`event_page_f.dart`, `Gift_page_f.dart`, `GiftdetailsF.dart`) are read-only versions for browsing a friend's lists. |
| Services | `DatabaseClass.dart`, `GiftsListenerService.dart`, `NotificationService.dart`, `validators.dart` | Local database access and Firebase sync, the pledge listener, notifications, and input checks. |

The controllers are thin, and a few views still call model methods directly.
For example, publishing and pledging call `Gifts.updateGift()`.

### Local database and Firebase sync

SQLite ([sqflite](https://pub.dev/packages/sqflite)) is the app's working
store, and every screen reads from it. It has four tables: `User`, `Friend`,
`Events` and `Gifts`. Firebase Realtime Database holds a mirror of the same
four tables, as top-level nodes keyed by row ID, and that mirror is how data
gets from one user's device to another's. `FirebaseSync` in
`DatabaseClass.dart` keeps the two in step:

- **On launch** (`main.dart`), `syncFirebaseToLocal()` copies every node into
  SQLite with `INSERT OR REPLACE`. Then `initializeFirebaseListeners()`
  attaches `onChildAdded`, `onChildChanged` and `onChildRemoved` listeners to
  each node, so remote changes keep reaching SQLite while the app is open.
- **On write**, the model updates SQLite and then pushes the whole affected
  table. `uploadTable` sets every row under its ID. `deleteandupload` first
  removes the node, so that deleted rows also disappear remotely; deletes and
  the `User` and `Friend` tables use it. Sign-up calls `syncLocalToFirebase()`,
  which uploads all four tables.

This design is simple, and screens read from SQLite, so they never wait on
the network. The cost is that each write sends a full table. Writes from two devices can also overwrite each
other, because `deleteandupload` replaces the remote node with whatever this
device has.

### Authentication

Accounts use Firebase Authentication with email and password. On sign-up, the
app creates the Firebase account and then stores the profile (name,
preferences, phone number and base64-encoded photo) in the `User` table. The
row's integer ID comes from the Firebase UID (`uid.hashCode`), and the table
then syncs to the Realtime Database. On sign-in, the app authenticates with
Firebase and loads the matching profile row from SQLite. Sign-out calls
`FirebaseAuth.signOut()`.

### Notifications

`NotificationService` wraps
[flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications).
It uses an Android channel named `gift_channel` and the `logo` drawable as the
icon. After sign-in, `GiftsListenerService` looks up your events in the
Realtime Database and subscribes to changes on each event's gifts. When a
gift's pledge status changes, it shows *"<gift> has been pledged for your
event!"* or *"…has been unpledged…"*. These listeners run inside the app
process, and there is no push (FCM), so notifications only arrive while the
app is running.

## Tech stack

The versions below are the ones pinned in `pubspec.lock`.

| | |
| --- | --- |
| Framework | Flutter 3.24, Dart ≥ 3.5.3 |
| Auth | `firebase_auth` 5.3.4 |
| Cloud data | `firebase_database` 11.2.0 (Realtime Database), `firebase_core` 3.8.1 |
| Local data | `sqflite` 2.4.1 |
| Notifications | `flutter_local_notifications` 18.0.1 |
| Other | `image_picker` 1.1.2 (photos), `intl` 0.20.1 (date formatting), `cupertino_icons` |
| Dev | `flutter_test`, `integration_test`, `flutter_lints` 4.0.0 |

`cloud_firestore` is listed in `pubspec.yaml`, but no code uses it. All cloud
data goes through the Realtime Database.

## Project structure

```
lib/
  main.dart                  Entry point (Firebase init, initial sync) and home screen
  Sign in.dart, SignUp.dart  Authentication screens
  event_page.dart            Your events
  event_page_f.dart          A friend's events (read-only)
  Gift_page.dart             Gifts for one of your events, including publishing
  Gift_page_f.dart           A friend's published gifts for an event
  GiftDetails.dart           One of your gifts
  GiftdetailsF.dart          A friend's gift, with pledge and unpledge
  Profile_page.dart          Your profile
  PledgedGifts.dart          Gifts you have pledged
  Events.dart, Gifts.dart, Friend.dart                          Models
  EventsController.dart, GiftsController.dart, FriendController.dart  Controllers
  DatabaseClass.dart         SQLite access (DatabaseClass) and Firebase sync (FirebaseSync)
  GiftsListenerService.dart  Watches your gifts for pledge changes
  NotificationService.dart   Local notifications
  validators.dart            Phone-number checks
  firebase_options.dart      Generated by the FlutterFire CLI
  User.dart, MyPledgedGifts.dart  Unused (an early model, a commented-out screen)
test/                        Unit tests (run in CI)
integration_test/            End-to-end test against the live Firebase project
test_driver/                 App-launch smoke test
my_integration_plugin/       Unused `flutter create -t plugin` scaffold
android/, ios/, web/, ...    Platform runners. Android is the configured target.
```

## Running it

You need:

- **Flutter 3.24.** `pubspec.yaml` requires Dart `^3.5.3`, which first shipped
  with Flutter 3.24.3, and `pubspec.lock` was resolved against Flutter 3.24. CI
  uses 3.24.5. A newer Flutter will re-resolve the SDK-pinned packages.
- **An Android device or emulator**, API 23 or later. Android is the only
  platform with Firebase config. iOS has no `GoogleService-Info.plist`, and the
  notification setup only covers Android.

```bash
git clone https://github.com/matthew7402/Hedeiaty_Mobile_App.git
cd Hedeiaty_Mobile_App
flutter pub get
flutter run
```

The repo includes the Firebase client config for the original project
(`android/app/google-services.json` and `lib/firebase_options.dart`).
`main.dart` calls `Firebase.initializeApp()` without options, so on Android
the config comes from `google-services.json` through the Google Services
Gradle plugin.

### Using your own Firebase project

1. Create a Firebase project. Enable **Email/Password** sign-in under
   Authentication, and create a **Realtime Database**.
2. Install the FlutterFire CLI and run it from the repo root. This regenerates
   `lib/firebase_options.dart` and `android/app/google-services.json`:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
3. Replace the Realtime Database URL, which is hard-coded in
   `lib/DatabaseClass.dart` (`FirebaseSync`) and
   `lib/GiftsListenerService.dart`.
4. Write Realtime Database security rules (see below).

### A note on security

The Firebase config in this repo is not a secret. Firebase client API keys
identify the project and are meant to ship inside the app. Access control has
to come from **Firebase Realtime Database Security Rules**, together with
Firebase Authentication. Those rules are not stored in this repo. Because the
app currently syncs whole tables, rules that limit each user to their own data
would also require the per-record sync listed under
[What I'd do next](#what-id-do-next).

## Testing

### Unit tests

```bash
flutter test
```

`test/` covers logic that needs neither Firebase nor a device:

- **Row mapping** (`Events.fromMap`, `Gifts.fromMap`, `Friend.fromMap`): the
  column names of each SQLite table, the integer-to-bool conversion of the
  gift `status` and `published` columns, and reading back event dates in the
  `DateTime.toString()` format they're stored in.
- **Event status** (`Events.statusLabel`): when an event counts as *Upcoming*
  and when as *Past*, including the boundary at the start time.
- **Phone validation** (`validators.dart`): the `01` prefix rule, and the
  checks in the add-friend dialog (you can't add yourself or an existing
  friend).

### Integration test

`integration_test/apptest.dart` drives the real app against the live Firebase
project. It initializes Firebase, pulls the data into SQLite, and signs in with
a test account. It then opens a friend's events, one of their
events, and a gift, and taps **Pledge Gift**, checking for the expected screen
at each step.

```bash
flutter test integration_test/apptest.dart -d <device-id>
```

The test needs a device or emulator and the seeded test account, friend, event
and gift in Firebase. It also pledges a real gift, so a second run fails until
that gift is unpledged. For these reasons it doesn't run in CI.
`integration_test/test.bat` is a Windows helper that records the device screen
with `adb screenrecord` while the test runs. `test_driver/apptest_test.dart`
launches the app and waits for it to settle.

### CI

[GitHub Actions](.github/workflows/ci.yml) runs on every push and pull request
to `main`, using Flutter 3.24.5. It runs `flutter pub get`, then
`dart format --set-exit-if-changed` on `test/`, then `flutter analyze`, then
`flutter test`. Analyzer errors and warnings fail the build. Infos are style
lints, such as naming and const constructors, and are reported but don't fail
the build.

## What I'd do next

- **Parameterized SQL.** Most queries interpolate values straight into SQL
  strings, so a name containing an apostrophe breaks the query and the input
  is never escaped. sqflite's `?` arguments would fix both problems.
- **Per-record sync and stable IDs.** I'd write single records instead of
  re-uploading whole tables, and key users by their Firebase UID rather than
  `uid.hashCode`. That would avoid lost concurrent writes and make
  per-user security rules possible.
- **Photos in Firebase Storage.** Photos are currently base64 strings inside
  SQLite rows and the Realtime Database.
- **Integration test on the Firebase Emulator Suite**, with seeded data, so it
  can run in CI.
- **Push notifications (FCM)**, so that pledges notify you while the app is
  closed.
- **Cleanup.** Use Dart naming conventions (`Sign in.dart` has a space in its
  name, and some fields are capitalized), fix the remaining analyzer infos such
  as `use_build_context_synchronously`, and remove the unused `cloud_firestore`
  dependency, `User.dart`, `MyPledgedGifts.dart` and `my_integration_plugin/`.

## License

[MIT](LICENSE) © 2024 Matthew Sherif
