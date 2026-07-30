import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

class LanguageInfo {
  final String locale;
  final String name;
  final Map<String, dynamic> data;

  LanguageInfo({
    required String locale,
    required this.name,
    required this.data,
  }) : locale = _normalizeLocale(locale);
}

String _normalizeLocale(String locale) {
  final parts = locale.split(RegExp(r'[-_]'));
  if (parts.length == 1) return parts[0].toLowerCase();
  return '${parts[0].toLowerCase()}-${parts[1].toUpperCase()}';
}

String _localeLangCode(String locale) {
  return locale.split(RegExp(r'[-_]')).first.toLowerCase();
}

class _Translations {
  final Map<String, dynamic> _data;

  const _Translations(this._data);
  factory _Translations.empty() => _Translations(const {});

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.isGetter) {
      final name = _symbolName(invocation.memberName);
      final value = _data[name];
      if (value is Map<String, dynamic>) {
        return _Translations(value);
      }
      return value ?? '';
    }
    if (invocation.isMethod) {
      final name = _symbolName(invocation.memberName);
      final value = _data[name];
      if (value is String) {
        var result = value;
        for (final entry in invocation.namedArguments.entries) {
          final key = _symbolName(entry.key);
          result = result.replaceAll('{$key}', '${entry.value}');
        }
        return result;
      }
      return '';
    }
    return super.noSuchMethod(invocation);
  }

  static String _symbolName(Symbol symbol) {
    final str = symbol.toString();
    return str.replaceAll(RegExp(r'^Symbol\("|"\)$'), '');
  }
}

class I18nManager extends ChangeNotifier {
  static final I18nManager _instance = I18nManager._();
  static I18nManager get instance => _instance;
  I18nManager._();

  List<LanguageInfo> _languages = [];
  int _currentIndex = 0;
  _Translations _current = _Translations.empty();

  _Translations get current => _current;
  List<LanguageInfo> get languages => _languages;
  LanguageInfo get currentLanguage => _languages[_currentIndex];
  int get currentIndex => _currentIndex;
  String get currentLocale => _languages[_currentIndex].locale;

  Future<void> init({int? initialIndex}) async {
    _languages = await _loadLanguages();
    _languages.sort((a, b) => a.locale.compareTo(b.locale));
    if (_languages.isEmpty) return;
    _currentIndex = initialIndex ?? _matchSystemLocale();
    _current = _Translations(_languages[_currentIndex].data);
  }

  int _matchSystemLocale() {
    return _bestMatch(Platform.localeName);
  }

  int _bestMatch(String rawLocale) {
    if (_languages.isEmpty) return 0;
    final locale = _normalizeLocale(rawLocale);
    final exact = _languages.indexWhere((l) => l.locale == locale);
    if (exact >= 0) return exact;
    final langCode = _localeLangCode(locale);
    final partial = _languages.indexWhere(
        (l) => _localeLangCode(l.locale) == langCode);
    if (partial >= 0) return partial;
    final en = _languages.indexWhere((l) => _localeLangCode(l.locale) == 'en');
    return en >= 0 ? en : 0;
  }

  void useDeviceLocale() {
    setLanguage(_matchSystemLocale());
  }

  void setLanguage(int index) {
    if (index < 0 || index >= _languages.length) return;
    _currentIndex = index;
    _current = _Translations(_languages[index].data);
    notifyListeners();
  }

  void setLanguageByLocale(String rawLocale) {
    final locale = _normalizeLocale(rawLocale);
    final index = _languages.indexWhere((l) => l.locale == locale);
    if (index < 0) return;
    setLanguage(index);
  }
}

final _i18nDirName = 'assets${Platform.pathSeparator}i18n';

List<String> _findI18nDirectories() {
  final dirs = <String>[];
  try {
    final exeDir = File(Platform.resolvedExecutable).parent;
    final candidates = [
      '${exeDir.path}${Platform.pathSeparator}data${Platform.pathSeparator}flutter_assets${Platform.pathSeparator}$_i18nDirName',
      '${exeDir.path}${Platform.pathSeparator}$_i18nDirName',
    ];
    for (final candidate in candidates) {
      if (Directory(candidate).existsSync()) {
        dirs.add(candidate);
      }
    }
  } catch (_) {}
  return dirs;
}

Future<List<LanguageInfo>> _loadLanguages() async {
  final languages = <LanguageInfo>[];

  for (final dirPath in _findI18nDirectories()) {
    final dir = Directory(dirPath);
    if (!dir.existsSync()) continue;

    final files = dir.listSync().whereType<File>().where(
        (f) => f.path.toLowerCase().endsWith('.json'));

    for (final file in files) {
      try {
        final content = await file.readAsString();
        final map = jsonDecode(content) as Map<String, dynamic>;
        final name = map['_name'] as String? ?? '';
        final locale = map['_locale'] as String? ?? '';
        if (name.isEmpty || locale.isEmpty) continue;
        map.remove('_name');
        map.remove('_locale');
        languages.add(LanguageInfo(
          locale: locale,
          name: name,
          data: map,
        ));
      } catch (_) {}
    }
  }

  return languages;
}
