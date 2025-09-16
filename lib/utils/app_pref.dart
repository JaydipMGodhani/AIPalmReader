import 'package:shared_preferences/shared_preferences.dart';

class AppPreference {
  static final AppPreference _instance = AppPreference._internal();
  static SharedPreferences? _prefs;

  factory AppPreference() {
    return _instance;
  }

  AppPreference._internal();

  /// Call this once in main.dart before runApp()
  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// GETTERS
  String getString(String key, {String defaultValue = ''}) {
    return _prefs?.getString(key) ?? defaultValue;
  }

  bool getBool(String key, {bool defaultValue = false}) {
    return _prefs?.getBool(key) ?? defaultValue;
  }

  int getInt(String key, {int defaultValue = 0}) {
    return _prefs?.getInt(key) ?? defaultValue;
  }

  double getDouble(String key, {double defaultValue = 0.0}) {
    return _prefs?.getDouble(key) ?? defaultValue;
  }

  /// SETTERS
  void setString(String key, String value) {
    _prefs?.setString(key, value);
  }

  void setBool(String key, bool value) {
    _prefs?.setBool(key, value);
  }

  void setInt(String key, int value) {
    _prefs?.setInt(key, value);
  }

  void setDouble(String key, double value) {
    _prefs?.setDouble(key, value);
  }

  /// REMOVE
  void remove(String key) {
    _prefs?.remove(key);
  }

  /// CLEAR
  void clear() {
    _prefs?.clear();
  }
}
