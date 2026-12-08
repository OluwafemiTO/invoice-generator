import 'package:shared_preferences/shared_preferences.dart';

/// The only file that touches shared_preferences. It knows nothing about invoices,
/// just keys and values; the repository decides what to store.
class StorageService {
  StorageService._(this._p);
  final SharedPreferences _p;

  static Future<StorageService> open() async =>
      StorageService._(await SharedPreferences.getInstance());

  String? getString(String key) => _p.getString(key);
  Future<void> setString(String key, String value) => _p.setString(key, value);

  int? getInt(String key) => _p.getInt(key);
  Future<void> setInt(String key, int value) => _p.setInt(key, value);

  Future<void> remove(String key) => _p.remove(key);
}