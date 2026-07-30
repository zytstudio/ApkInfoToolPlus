import 'dart:io';

import 'package:apk_info_tool/utils/logger.dart';
import 'package:url_launcher/url_launcher.dart';

class FileAssociationManager {
  static const _progId = 'ApkInfoTool.APK';
  static const _appName = 'APK Info Tool';
  static const _extensions = ['.apk', '.xapk', '.apkm', '.apks'];

  static bool get isSupported => Platform.isWindows || Platform.isMacOS;

  static Future<void> openDefaultAppsSettings() async {
    if (!isSupported) {
      throw UnsupportedError(
          'This feature is only supported on Windows and macOS');
    }
    final uri = Uri.parse(Platform.isWindows
        ? 'ms-settings:defaultapps'
        : 'x-apple.systempreferences:com.apple.preferences.extensions');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw UnsupportedError('Cannot launch settings URL');
    }
  }

  static bool get isWindows => Platform.isWindows;

  static Future<bool> registerFileAssociations() async {
    if (!isWindows) return false;
    try {
      final exePath = Platform.resolvedExecutable;
      for (final ext in _extensions) {
        await _regAdd(
            'HKCU\\Software\\Classes\\$ext', '', "$_progId.1");
        await _regAdd(
            'HKCU\\Software\\Classes\\$ext\\OpenWithProgids', _progId, '');
      }
      await _regAdd('HKCU\\Software\\Classes\\$_progId', '', _appName);
      await _regAdd('HKCU\\Software\\Classes\\$_progId\\DefaultIcon',
          '', '"$exePath",0');
      await _regAdd(
          'HKCU\\Software\\Classes\\$_progId\\shell', '', 'open');
      await _regAdd(
          'HKCU\\Software\\Classes\\$_progId\\shell\\open', '', '');
      await _regAdd('HKCU\\Software\\Classes\\$_progId\\shell\\open\\command',
          '', '"$exePath" "%1"');
      return true;
    } catch (e) {
      log.warning('registerFileAssociations failed: $e');
      return false;
    }
  }

  static Future<bool> unregisterFileAssociations() async {
    if (!isWindows) return false;
    try {
      for (final ext in _extensions) {
        await _regDelete('HKCU\\Software\\Classes\\$ext\\OpenWithProgids', _progId);
        final keyExists = await _regKeyExists('HKCU\\Software\\Classes\\$ext');
        if (!keyExists) continue;
        final result = await Process.run('reg', [
          'query',
          'HKCU\\Software\\Classes\\$ext',
          '/ve',
        ]);
        if (result.exitCode == 0 &&
            result.stdout.toString().contains('$_progId.1')) {
          await _regDelete('HKCU\\Software\\Classes\\$ext');
        }
      }
      await _regDelete('HKCU\\Software\\Classes\\$_progId');
      return true;
    } catch (e) {
      log.warning('unregisterFileAssociations failed: $e');
      return false;
    }
  }

  static Future<bool> areFileAssociationsRegistered() async {
    if (!isWindows) return false;
    try {
      final result = await Process.run('reg', [
        'query',
        'HKCU\\Software\\Classes\\.apk\\OpenWithProgids',
        '/v',
        _progId,
      ]);
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _regAdd(
      String key, String valueName, String value) async {
    final args = ['add', key, '/f'];
    if (valueName.isNotEmpty) {
      args.addAll(['/v', valueName]);
    } else {
      args.add('/ve');
    }
    args.addAll(['/d', value, '/t', 'REG_SZ']);
    final result = await Process.run('reg', args);
    if (result.exitCode != 0) {
      throw Exception('reg add failed: ${result.stderr}');
    }
  }

  static Future<void> _regDelete(String key, [String? valueName]) async {
    final args = ['delete', key, '/f'];
    if (valueName != null) {
      args.addAll(['/v', valueName]);
    }
    final result = await Process.run('reg', args);
    if (result.exitCode != 0) {
      throw Exception('reg delete failed: ${result.stderr}');
    }
  }

  static Future<bool> _regKeyExists(String key) async {
    final result =
        await Process.run('reg', ['query', key]);
    return result.exitCode == 0;
  }
}
