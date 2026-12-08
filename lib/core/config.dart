/// Base URL of the invoice API, no trailing slash.
///
///   flutter run -d chrome --dart-define=API_BASE=http://localhost:3000
///   flutter build web --dart-define=API_BASE=https://api.yourdomain.com
///
/// Android emulator: use http://10.0.2.2:3000 (the emulator's name for your computer).
const apiBase = String.fromEnvironment('API_BASE', defaultValue: 'http://localhost:3000');