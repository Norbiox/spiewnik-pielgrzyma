import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GroupedViewProvider extends ChangeNotifier {
  static const _mainKey = 'grouped_view_main';
  static const _favoritesKey = 'grouped_view_favorites';
  static const _collapsedKey = 'collapsed_groups';

  final SharedPreferences _prefs;
  bool _isGroupedMain;
  bool _isGroupedFavorites;
  Set<String> _collapsedKeys;

  GroupedViewProvider(this._prefs)
      : _isGroupedMain = _prefs.getBool(_mainKey) ?? false,
        _isGroupedFavorites = _prefs.getBool(_favoritesKey) ?? false,
        _collapsedKeys =
            (_prefs.getStringList(_collapsedKey) ?? []).toSet();

  bool isGrouped(int tabIndex) {
    return tabIndex == 0 ? _isGroupedMain : _isGroupedFavorites;
  }

  void toggleGroupedView(int tabIndex) {
    if (tabIndex == 0) {
      _isGroupedMain = !_isGroupedMain;
      _prefs.setBool(_mainKey, _isGroupedMain);
    } else {
      _isGroupedFavorites = !_isGroupedFavorites;
      _prefs.setBool(_favoritesKey, _isGroupedFavorites);
    }
    notifyListeners();
  }

  bool isCollapsed(String key) => _collapsedKeys.contains(key);

  void toggleCollapsed(String key) {
    if (_collapsedKeys.contains(key)) {
      _collapsedKeys.remove(key);
    } else {
      _collapsedKeys.add(key);
    }
    _saveCollapsed();
    notifyListeners();
  }

  void collapseAll(List<String> allKeys) {
    _collapsedKeys = allKeys.toSet();
    _saveCollapsed();
    notifyListeners();
  }

  void expandAll() {
    _collapsedKeys.clear();
    _saveCollapsed();
    notifyListeners();
  }

  bool get hasAnyCollapsed => _collapsedKeys.isNotEmpty;

  void _saveCollapsed() {
    _prefs.setStringList(_collapsedKey, _collapsedKeys.toList());
  }

  static String groupKey(String group) => 'g:$group';
  static String subgroupKey(String subgroup) => 's:$subgroup';
}
