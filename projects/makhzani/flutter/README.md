# Makhzani | مخزني

Arabic RTL inventory and sales app concept for small shops. The application includes a dashboard, editable products, stock availability, sale registration, automatic stock deduction, profit calculations based on recorded purchase and sale prices, and local data storage. The seed records are fictional demo data.

## Run on Android

This directory contains the Flutter app source and package manifest. Android platform scaffolding must be generated with a Flutter SDK and Android toolchain.

1. Generate a new Android Flutter project: `flutter create --platforms=android makhzani`.
2. Copy this directory's `lib/main.dart` and `pubspec.yaml` into the new project, replacing the templates.
3. From the generated project, run `flutter pub get`.
4. Connect an Android device or start an emulator; run `flutter run` or `flutter build apk --release`.

The current source has not been compiled or tested on Android in this environment. The browser prototype uses JavaScript and localStorage; it is not a compiled Flutter web/Android build.

The application is a single-device demonstration, not a production accounting solution. No backend, login, cloud sync, tax accounting, or real payment processing is included. Amounts are in Egyptian pounds and profit is gross profit before operating expenses.
