import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AvatarModel extends ChangeNotifier {
  AvatarModel(this._prefs, this._path);

  final SharedPreferencesAsync _prefs;
  String? _path;

  String? get path => _path;

  Future<void> setPath(String path) async {
    _path = path;
    notifyListeners();
    await _prefs.setString('avatarPath', path);
  }
}
