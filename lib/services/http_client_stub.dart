import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

const _cookieName = 'refresh_token';
const _storageKey = 'invoice.refresh_cookie';

/// Android, iOS and desktop have no browser cookie jar, so this client keeps the
/// refresh-token cookie itself: it reads it from the `Set-Cookie` header of every
/// response, sends it back on every request, and keeps it in secure storage so you
/// stay signed in after the app restarts.
http.Client createCredentialedClient() => _CookieClient(http.Client());

class _CookieClient extends http.BaseClient {
  _CookieClient(this._inner);

  final http.Client _inner;
  final _store = const FlutterSecureStorage();
  String? _token;
  Future<void>? _loading;

  Future<void> _load() => _loading ??= () async {
        try {
          _token = await _store.read(key: _storageKey);
        } catch (_) {
          // no secure storage available: the cookie lives in memory only
        }
      }();

  Future<void> _save(String? value) async {
    _token = value;
    try {
      if (value == null) {
        await _store.delete(key: _storageKey);
      } else {
        await _store.write(key: _storageKey, value: value);
      }
    } catch (_) {}
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    await _load();
    if (_token != null) request.headers['Cookie'] = '$_cookieName=$_token';

    final res = await _inner.send(request);

    final setCookie = res.headers['set-cookie'];
    if (setCookie != null) {
      final m = RegExp('$_cookieName=([^;,\\s]*)').firstMatch(setCookie);
      if (m != null) {
        final value = m.group(1)!;
        // the server clears the cookie on logout by sending it empty
        await _save(value.isEmpty ? null : value);
      }
    }
    return res;
  }

  @override
  void close() => _inner.close();
}