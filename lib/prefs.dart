import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Favourites, history and settings, saved on the phone. Load once in main() before use.
late final Prefs prefs;

class Prefs extends ChangeNotifier {
  Prefs._(this._sp);

  static Future<void> load() async => prefs = Prefs._(await SharedPreferences.getInstance());

  final SharedPreferences _sp;
  static const historyLimit = 50;

  List<int> _ints(String key) => (_sp.getStringList(key) ?? []).map(int.parse).toList();
  Future<void> _setInts(String key, List<int> v) async {
    await _sp.setStringList(key, v.map((n) => '$n').toList());
    notifyListeners();
  }

  /// Song numbers, most recently added first.
  List<int> get favourites => _ints('favourites');
  bool isFavourite(int song) => favourites.contains(song);
  Future<void> toggleFavourite(int song) {
    final list = favourites;
    if (!list.remove(song)) list.insert(0, song);
    return _setInts('favourites', list);
  }

  /// Song numbers, most recently opened first, no repeats.
  List<int> get history => _ints('history');
  Future<void> addToHistory(int song) {
    final list = history..remove(song)..insert(0, song);
    return _setInts('history', list.take(historyLimit).toList());
  }

  Future<void> clearHistory() => _setInts('history', []);

  static const minFontSize = 14.0, maxFontSize = 34.0;
  double get fontSize => _sp.getDouble('fontSize') ?? 19;
  Future<void> setFontSize(double v) async {
    await _sp.setDouble('fontSize', v.clamp(minFontSize, maxFontSize));
    notifyListeners();
  }

  ThemeMode get themeMode => ThemeMode.values.asNameMap()[_sp.getString('themeMode')] ?? ThemeMode.system;
  Future<void> setThemeMode(ThemeMode m) async {
    await _sp.setString('themeMode', m.name);
    notifyListeners();
  }
}
