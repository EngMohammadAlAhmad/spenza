import 'package:shared_preferences/shared_preferences.dart';

abstract class RecentSearchService {
  List<String> getRecentSearches();
  Future<void> addSearchQuery(String query);
  Future<void> removeSearchQuery(String query);
  Future<void> clearRecentSearches();
}

class RecentSearchServiceImpl implements RecentSearchService {
  final SharedPreferences sharedPreferences;
  static const String _recentSearchesKey = 'RECENT_SEARCHES_KEY';
  static const int _maxLimit = 5;

  RecentSearchServiceImpl({required this.sharedPreferences});

  @override
  List<String> getRecentSearches() {
    return sharedPreferences.getStringList(_recentSearchesKey) ?? [];
  }

  @override
  Future<void> addSearchQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final List<String> currentSearches = getRecentSearches();

    // Remove if query already exists (case-insensitive check) to move it to the top
    currentSearches.removeWhere(
      (item) => item.trim().toLowerCase() == trimmed.toLowerCase(),
    );

    // Insert at the front (most recent)
    currentSearches.insert(0, trimmed);

    // Keep only the last 5 searches (if length becomes 6, remove the oldest one at index 5)
    final updatedList = currentSearches.length > _maxLimit
        ? currentSearches.sublist(0, _maxLimit)
        : currentSearches;

    await sharedPreferences.setStringList(_recentSearchesKey, updatedList);
  }

  @override
  Future<void> removeSearchQuery(String query) async {
    final List<String> currentSearches = getRecentSearches();
    currentSearches.removeWhere(
      (item) => item.trim().toLowerCase() == query.trim().toLowerCase(),
    );
    await sharedPreferences.setStringList(_recentSearchesKey, currentSearches);
  }

  @override
  Future<void> clearRecentSearches() async {
    await sharedPreferences.remove(_recentSearchesKey);
  }
}
