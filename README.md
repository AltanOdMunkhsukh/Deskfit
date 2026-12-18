# DeskFit starter

1. `flutter create .` inside this folder (adds android/ and ios/ folders; keeps lib/ and pubspec.yaml).
2. Create a Firebase project, enable Email/Password auth and Firestore.
3. `dart pub global activate flutterfire_cli` then `flutterfire configure` (generates lib/firebase_options.dart).
4. Paste firestore.rules into the Firestore Rules tab and publish.
5. Add sample docs: a few documents in `products`, and `customOptions/pricing`.
   Make yourself admin by editing your own `users/{uid}` doc role to `admin` in the Firebase console.
6. `flutter pub get && flutter test && flutter run`

Still to build: catalog + filters, product detail, customizer (use utils/price_calculator.dart),
checkout + order service, order history, admin screens.
