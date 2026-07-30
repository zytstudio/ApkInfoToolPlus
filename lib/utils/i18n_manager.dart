import 'dart:convert';
import 'dart:io';

import 'package:apk_info_tool/utils/tool_paths.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

class LanguageInfo {
  final String locale;
  final String name;
  final Map<String, dynamic> data;
  final bool isCustom;

  LanguageInfo({
    required String locale,
    required this.name,
    required this.data,
    this.isCustom = false,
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
    await _reload();
    if (_languages.isEmpty) return;
    _currentIndex = initialIndex ?? _matchSystemLocale();
    _current = _Translations(_languages[_currentIndex].data);
  }

  Future<void> importLanguage(String sourcePath) async {
    final content = await File(sourcePath).readAsString();
    final map = jsonDecode(content) as Map<String, dynamic>;
    final locale = map['_locale'] as String?;
    final name = map['_name'] as String?;
    if (locale == null || name == null || locale.trim().isEmpty || name.trim().isEmpty) {
      throw Exception('Invalid language file: missing or empty _locale or _name');
    }

    final dir = Directory(customDir);
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }

    final destPath = p.join(dir.path, '${locale}.json');
    await File(sourcePath).copy(destPath);

    await _reload();
    final idx = _languages.indexWhere((l) => l.locale == _normalizeLocale(locale));
    if (idx >= 0) {
      setLanguage(idx);
    }
  }

  Future<void> removeLanguage(int index) async {
    if (!_languages[index].isCustom) return;
    final locale = _languages[index].locale;
    final filePath = p.join(customDir, '${locale}.json');
    await File(filePath).delete();
    await _reload();
  }

  Future<void> _reload() async {
    final oldLocale = _languages.isNotEmpty ? _languages[_currentIndex].locale : null;
    _languages = await _loadLanguages(extraDirs: [customDir]);
    _languages.sort((a, b) => a.locale.compareTo(b.locale));
    if (_languages.isEmpty) {
      _current = _Translations.empty();
      _currentIndex = 0;
    } else {
      _currentIndex = oldLocale != null ? _bestMatch(oldLocale) : 0;
      _current = _Translations(_languages[_currentIndex].data);
    }
    notifyListeners();
  }

  static String get customDir =>
      '${ToolPaths.appSupportDir}${Platform.pathSeparator}custom_i18n';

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

dynamic get t => I18nManager.instance.current;

List<Locale> supportedLocales() =>
    I18nManager.instance.languages.map((l) {
      final parts = l.locale.split(RegExp(r'[-_]'));
      return parts.length >= 2
          ? Locale(parts[0], parts[1])
          : Locale(parts[0]);
    }).toList();

Future<List<LanguageInfo>> _loadLanguages({List<String>? extraDirs}) async {
  final localeMap = <String, LanguageInfo>{};

  // Scan built-in dirs first
  for (final dirPath in _findI18nDirectories()) {
    await _scanDir(dirPath, localeMap, isCustom: false);
  }

  // Scan extra dirs (e.g. custom imports) — override built-in entries
  if (extraDirs != null) {
    for (final dirPath in extraDirs) {
      await _scanDir(dirPath, localeMap, isCustom: true);
    }
  }

  return localeMap.values.toList();
}

Future<void> _scanDir(
    String dirPath, Map<String, LanguageInfo> map,
    {required bool isCustom}) async {
  final dir = Directory(dirPath);
  if (!dir.existsSync()) return;

  final files = dir.listSync().whereType<File>().where(
      (f) => f.path.toLowerCase().endsWith('.json'));

  for (final file in files) {
    try {
      final content = await file.readAsString();
      final mapData = jsonDecode(content) as Map<String, dynamic>;
      final name = mapData['_name'] as String? ?? '';
      final locale = mapData['_locale'] as String? ?? '';
      if (name.isEmpty || locale.isEmpty) continue;
      mapData.remove('_name');
      mapData.remove('_locale');
      map[_normalizeLocale(locale)] = LanguageInfo(
        locale: locale,
        name: name,
        data: mapData,
        isCustom: isCustom,
      );
    } catch (_) {}
  }
}
