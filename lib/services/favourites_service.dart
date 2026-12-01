import 'package:shared_preferences/shared_preferences.dart';
import 'package:myanime_1/services/auth_service.dart';

/// Favourites store anime IDs, not names: an ID never changes, a name can.
/// Each account has its own list.
class FavouritesService {
  static String? _key() {
    final user = AuthService.instance.currentUser;
    return user == null ? null : 'favourites_$user';
  }

  static Future<List<String>> getIds() async {
    final key = _key();
    if (key == null) return [];
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key) ?? [];
  }

  /// Flips the favourite state. Returns true if it is a favourite now.
  /// The decision is made from storage (the truth), not from a screen's copy.
  static Future<bool> toggle(String animeId) async {
    final ids = await getIds();
    if (ids.contains(animeId)) {
      await _save([...ids]..remove(animeId));
      return false;
    }
    await _save([...ids, animeId]);
    return true;
  }

  static Future<void> remove(String animeId) async {
    final ids = await getIds();
    await _save([...ids]..remove(animeId));
  }

  static Future<void> _save(List<String> ids) async {
    final key = _key();
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, ids);
  }
}
