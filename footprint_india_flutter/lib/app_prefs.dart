import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class AppPrefs {
  AppPrefs._(this._preferences);

  final SharedPreferences _preferences;

  static Future<AppPrefs> load() async =>
      AppPrefs._(await SharedPreferences.getInstance());

  String get language => _preferences.getString('language') ?? 'English';
  String get themeMode => _preferences.getString('themeMode') ?? 'dark';
  double get readingScale => _preferences.getDouble('readingScale') ?? 1;
  String? get savedGuestId => _preferences.getString('guestId');
  bool get onboardingComplete =>
      _preferences.getBool('onboardingComplete') ?? false;

  Future<String> getOrCreateGuestId() async {
    final existing = savedGuestId;
    if (existing != null && existing.isNotEmpty) return existing;
    final id = 'guest_${const Uuid().v4()}';
    await _preferences.setString('guestId', id);
    return id;
  }

  Future<void> setLanguage(String value) =>
      _preferences.setString('language', value);

  Future<void> setThemeMode(String value) =>
      _preferences.setString('themeMode', value);

  Future<void> setReadingScale(double value) =>
      _preferences.setDouble('readingScale', value);

  Future<void> setOnboardingComplete() =>
      _preferences.setBool('onboardingComplete', true);

  Future<void> clearLocalPreferences() => _preferences.clear();
}
