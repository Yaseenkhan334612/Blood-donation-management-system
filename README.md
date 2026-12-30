# Blood Donation Management System: Lab 14 (Firebase version)

Mobile Application Development Lab (CS-314), UET Peshawar. Instructor: Moeen Ahmad.

| Member | Reg. No. |
|---|---|
| Yaseen Khan (Group Leader) | 24PWBCS1391 |
| Khayyam Majid | 24PWBCS1394 |
| Amin ul Haq | 24PEBCS1395 |

Backend: Firebase Authentication (email/password) and Cloud Firestore.

## Set up and run
1. In Firebase Console (project blood-donor-management-s), enable Authentication > Email/Password, create the Firestore database and publish `firestore.rules`.
2. `flutterfire configure --project=blood-donor-management-s` (replaces the placeholder `lib/firebase_options.dart`).
3. `flutter pub get` then `flutter run`.
4. First admin: register in the app, then in Firestore > users set `role = admin` and `status = approved`.

## Screens
Welcome, Login, Register, Waiting / Not approved / Removed screens, Home, Search donors, Donor details (Call, Email, Report), Post blood request, Requests (All open / My requests), Map of donors, Profile, Admin (Overview, Users, Reports, Requests).

## Where the backend code is
`lib/services.dart` holds the Firebase sign-in, read and write calls. `lib/auth_gate.dart` listens to the sign-in state.
