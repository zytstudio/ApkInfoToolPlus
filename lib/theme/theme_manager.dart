import 'dart:io';

import 'package:apk_info_tool/config.dart';
import 'package:apk_info_tool/gen/strings.g.dart';
import 'package:apk_info_tool/utils/i18n_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

String? getFontFamily() {
  if (Platform.isWindows) {
    final locale = I18nManager.instance.currentLocale;
    return switch (locale) {
      'ja' || 'ja-JP' => 'Yu Gothic UI',
      'ko' || 'ko-KR' => 'Malgun Gothic',
      'zh-CN' || 'zh_Hans_CN' => 'Microsoft YaHei UI',
      'zh-HK' || 'zh-TW' => 'Microsoft JhengHei UI',
      _ => 'Segoe UI Variable Display',
    };
  } else {
    return null;
  }
}

ThemeMode _parseThemeMode(String value) {
  return switch (value) {
    Config.kThemeModeLight => ThemeMode.light,
    Config.kThemeModeDark => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}

class ThemeState {
  final int themeColor;
  final String themeMode;

  const ThemeState({
    required this.themeColor,
    required this.themeMode,
  });

  ThemeData get lightTheme => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(themeColor),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: getFontFamily(),
      );

  ThemeData get darkTheme => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(themeColor),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: getFontFamily(),
      );

  ThemeMode get themeModeEnum => _parseThemeMode(themeMode);
}

class ThemeManager extends Notifier<ThemeState> {
  @override
  ThemeState build() => ThemeState(
        themeColor: Config.themeColor.value,
        themeMode: Config.themeMode.value,
      );

  void updateThemeColor(Color color) {
    state = ThemeState(
      themeColor: color.value,
      themeMode: state.themeMode,
    );
    Config.themeColor.updateValue(color.value);
  }

  void updateThemeMode(String mode) {
    state = ThemeState(
      themeColor: state.themeColor,
      themeMode: mode,
    );
    Config.themeMode.updateValue(mode);
  }
}

final themeManagerProvider =
    NotifierProvider<ThemeManager, ThemeState>(ThemeManager.new);
