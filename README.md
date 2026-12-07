# Invoice Generator (Flutter)

Personal invoice generator: NGN / USD, auto invoice numbers, saved clients, bank-transfer details, PDF export, saved invoice history. Works on Android, iOS, web and desktop.

## Set up

This folder holds `lib/` and `pubspec.yaml` only. Generate the platform folders, then drop these in:

```bash
flutter create invoice_generator
# copy lib/ and pubspec.yaml from this folder over the new project, then:
cd invoice_generator
flutter pub get
flutter run -d chrome      # or any connected device
```

Needs Flutter 3.22 or newer (Dart 3.3+).

## Notes

- **PDF and the Naira sign:** the PDF downloads Noto Sans the first time so it can draw the naira sign. If the device is offline, it falls back to "NGN 1,000.00" instead of the symbol.
- **Android release builds:** add `<uses-permission android:name="android.permission.INTERNET"/>` to `android/app/src/main/AndroidManifest.xml` so that font download works outside debug mode.
- **Storage:** everything is saved on the device with `shared_preferences` (current draft, saved clients, saved invoices, invoice counter).
- **Invoice numbers:** `INV-<year>-<001...>`. Saving an invoice that uses the suggested number moves the counter on.
