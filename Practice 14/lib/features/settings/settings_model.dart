import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs, this._dark, this._city, this._debugHost);

  final SharedPreferencesAsync _prefs;
  bool _dark;
  String? _city;
  String? _debugHost;

  bool get dark => _dark;
  String? get city => _city;
  String? get debugHost => _debugHost;

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();
    await _prefs.setBool('darkMode', value);
  }

  Future<void> setCity(String? value) async {
    _city = value;
    notifyListeners();
    if (value == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', value);
    }
  }

  Future<void> setDebugHost(String? value) async {
    _debugHost = value;
    notifyListeners();
    if (value == null) {
      await _prefs.remove('debugApiHost');
    } else {
      await _prefs.setString('debugApiHost', value);
    }
  }
}
