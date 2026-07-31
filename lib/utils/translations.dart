// Keep translation accessors aligned with the JSON keys used throughout the UI.
// ignore_for_file: non_constant_identifier_names

typedef TranslationMap = Map<String, dynamic>;

class Translations {
  final TranslationMap _data;

  const Translations(this._data);

  factory Translations.empty() => Translations(const {});

  String get title => _readText(_data, 'title');

  BaseTranslations get base => BaseTranslations(_readMap(_data, 'base'));
  HomeTranslations get home => HomeTranslations(_readMap(_data, 'home'));
  SettingsTranslations get settings =>
      SettingsTranslations(_readMap(_data, 'settings'));
  ParseTranslations get parse => ParseTranslations(_readMap(_data, 'parse'));
  OpenTranslations get open => OpenTranslations(_readMap(_data, 'open'));
  FileInfoTranslations get file_info =>
      FileInfoTranslations(_readMap(_data, 'file_info'));
  ApkInfoTranslations get apk_info =>
      ApkInfoTranslations(_readMap(_data, 'apk_info'));
  IconTranslations get icon => IconTranslations(_readMap(_data, 'icon'));
  RenameTranslations get rename =>
      RenameTranslations(_readMap(_data, 'rename'));
  InstallTranslations get install =>
      InstallTranslations(_readMap(_data, 'install'));
}

abstract class TranslationSection {
  final TranslationMap data;

  const TranslationSection(this.data);

  String text(String key) => _readText(data, key);

  String format(String key, Map<String, Object?> arguments) {
    var value = text(key);
    for (final entry in arguments.entries) {
      value = value.replaceAll('{${entry.key}}', '${entry.value ?? ''}');
    }
    return value;
  }
}

class BaseTranslations extends TranslationSection {
  const BaseTranslations(super.data);

  String get select => text('select');
  String get confirm => text('confirm');
  String get cancel => text('cancel');
  String get close => text('close');
  String get reset => text('reset');
  String get ok => text('ok');
}

class HomeTranslations extends TranslationSection {
  const HomeTranslations(super.data);

  String get copy_file_path => text('copy_file_path');
  String get copy_content => text('copy_content');
  String copied_content({required Object? content}) =>
      format('copied_content', {'content': content});
  String get more_actions => text('more_actions');
  String get info_page => text('info_page');
  String get install_page => text('install_page');
  String get page_in_development => text('page_in_development');
}

class SettingsTranslations extends TranslationSection {
  const SettingsTranslations(super.data);

  String get title => text('title');
  String get open_settings => text('open_settings');
  String get aapt_path => text('aapt_path');
  String get adb_path => text('adb_path');
  String get apksigner_path => text('apksigner_path');
  String get download_dependencies => text('download_dependencies');
  String get download_dependencies_desc => text('download_dependencies_desc');
  String get download_dependencies_manage =>
      text('download_dependencies_manage');
  String get download_dependencies_delete =>
      text('download_dependencies_delete');
  String get download_dependencies_start => text('download_dependencies_start');
  String download_dependencies_success({required Object? path}) =>
      format('download_dependencies_success', {'path': path});
  String download_dependencies_failed({required Object? error}) =>
      format('download_dependencies_failed', {'error': error});
  String get download_dependencies_delete_confirm =>
      text('download_dependencies_delete_confirm');
  String get download_dependencies_deleted =>
      text('download_dependencies_deleted');
  String download_dependencies_delete_failed({required Object? error}) =>
      format('download_dependencies_delete_failed', {'error': error});
  String download_dependencies_overwrite({required Object? items}) =>
      format('download_dependencies_overwrite', {'items': items});
  String get download_error_repository => text('download_error_repository');
  String get download_error_platform_tools =>
      text('download_error_platform_tools');
  String get download_error_build_tools => text('download_error_build_tools');
  String get download_error_archive => text('download_error_archive');
  String get download_error_file_missing => text('download_error_file_missing');
  String get download_error_generic => text('download_error_generic');
  String get download_directory => text('download_directory');
  String get open_download_directory => text('open_download_directory');
  String get download_dependencies_title => text('download_dependencies_title');
  String get download_source => text('download_source');
  String get download_source_auto => text('download_source_auto');
  String get download_content => text('download_content');
  String get download_platform_tools => text('download_platform_tools');
  String get download_build_tools => text('download_build_tools');
  String get download_select_empty => text('download_select_empty');
  String get select_download_directory => text('select_download_directory');
  String get tool_source_system => text('tool_source_system');
  String get tool_source_builtin => text('tool_source_builtin');
  String get tool_source_custom => text('tool_source_custom');
  String get path_not_found => text('path_not_found');
  String get path_not_set => text('path_not_set');
  String get auto_detect => text('auto_detect');
  String get download_disabled => text('download_disabled');
  String get select_exe_path => text('select_exe_path');
  String get environment => text('environment');
  String get features => text('features');
  String get file_association => text('file_association');
  String get file_association_register => text('file_association_register');
  String get file_association_unregister => text('file_association_unregister');
  String get file_association_registered => text('file_association_registered');
  String get file_association_unregistered =>
      text('file_association_unregistered');
  String get file_association_registration_failed =>
      text('file_association_registration_failed');
  String get file_association_unregistration_failed =>
      text('file_association_unregistration_failed');
  String get appearance => text('appearance');
  String get about => text('about');
  String get debug => text('debug');
  String get enable_signature => text('enable_signature');
  String get enable_hash => text('enable_hash');
  String get enable_debug => text('enable_debug');
  String get open_debug_log => text('open_debug_log');
  String get open_debug_directory => text('open_debug_directory');
  String get theme_color => text('theme_color');
  String get dark_mode => text('dark_mode');
  String get dark_mode_system => text('dark_mode_system');
  String get dark_mode_light => text('dark_mode_light');
  String get dark_mode_dark => text('dark_mode_dark');
  String get max_lines => text('max_lines');
  String get cannot_open_settings => text('cannot_open_settings');
  String get title_width => text('title_width');
  String get title_width_preview => text('title_width_preview');
  String get reset => text('reset');
  String get language => text('language');
  String get language_auto => text('language_auto');
  String get import_language => text('import_language');
  String get custom_suffix => text('custom_suffix');
  String get icon_row_span => text('icon_row_span');
  String get parser_engine => text('parser_engine');
  String get parser_engine_aapt2 => text('parser_engine_aapt2');
  String get parser_engine_builtin => text('parser_engine_builtin');
}

class ParseTranslations extends TranslationSection {
  const ParseTranslations(super.data);

  String get signature_verify_failed => text('signature_verify_failed');
  String please_set_path({required Object? name}) =>
      format('please_set_path', {'name': name});
  String get parsing => text('parsing');
  String get parse_apk => text('parse_apk');
  String get parse_timeout => text('parse_timeout');
  String get parse_apk_info_fail => text('parse_apk_info_fail');
}

class OpenTranslations extends TranslationSection {
  const OpenTranslations(super.data);

  String get open_apk => text('open_apk');
  String get open_file_directory => text('open_file_directory');
  String get select_apk_file => text('select_apk_file');
  String get close_file => text('close_file');
  String get invalid_file_type => text('invalid_file_type');
}

class FileInfoTranslations extends TranslationSection {
  const FileInfoTranslations(super.data);

  String get file => text('file');
  String get size => text('size');
  String get md5 => text('md5');
  String get sha1 => text('sha1');
  String get computing_hash => text('computing_hash');
}

class ApkInfoTranslations extends TranslationSection {
  const ApkInfoTranslations(super.data);

  String get archive_type => text('archive_type');
  String get package_name => text('package_name');
  String get app_name => text('app_name');
  String get switch_label_language => text('switch_label_language');
  String get min_sdk => text('min_sdk');
  String get target_sdk => text('target_sdk');
  String get version_code => text('version_code');
  String get version_name => text('version_name');
  String get split_apks => text('split_apks');
  String get screen_size => text('screen_size');
  String get screen_density => text('screen_density');
  String get abi => text('abi');
  String get languages => text('languages');
  String get obb_files => text('obb_files');
  String get permissions => text('permissions');
  String get signature_info => text('signature_info');
  String get text_info => text('text_info');
}

class IconTranslations extends TranslationSection {
  const IconTranslations(super.data);

  String get switch_icon => text('switch_icon');
  String get export_as_png => text('export_as_png');
  String get export_as_svg => text('export_as_svg');
  String get export_original => text('export_original');
  String get export_icon => text('export_icon');
  String get export_success => text('export_success');
  String export_failed({required Object? error}) =>
      format('export_failed', {'error': error});
  String bitmap_label({required Object? format, required Object? dpi}) =>
      this.format('bitmap_label', {'format': format, 'dpi': dpi});
  String vector_label({required Object? dpi}) =>
      format('vector_label', {'dpi': dpi});
  String get loading => text('loading');
}

class RenameTranslations extends TranslationSection {
  const RenameTranslations(super.data);

  String get rename_file => text('rename_file');
  String get app_name_only => text('app_name_only');
  String get name_with_version => text('name_with_version');
  String get success => text('success');
  String get failed => text('failed');
  String get new_file_name => text('new_file_name');
  String get name_cannot_be_empty => text('name_cannot_be_empty');
  String get must_end_with_apk => text('must_end_with_apk');
  String get default_name => text('default_name');
}

class InstallTranslations extends TranslationSection {
  const InstallTranslations(super.data);

  String get apk => text('apk');
  String get refresh_devices => text('refresh_devices');
  String get installing => text('installing');
  String get success => text('success');
  String get failed => text('failed');
  String get error => text('error');
  String get no_devices => text('no_devices');
  String get please_select_device => text('please_select_device');
  String get allow_downgrade => text('allow_downgrade');
  String get allow_test => text('allow_test');
  String get force_install => text('force_install');
  String get advanced_options => text('advanced_options');
  String get title => text('title');
  String get select_device => text('select_device');
  String get split_options => text('split_options');
  String get select_all => text('select_all');
  String get base_only => text('base_only');
  String get stop => text('stop');
  String get stopped => text('stopped');
  String get stop_confirm_title => text('stop_confirm_title');
  String get stop_confirm_message => text('stop_confirm_message');
  InstallSplitTypeTranslations get split_type =>
      InstallSplitTypeTranslations(_readMap(data, 'split_type'));
}

class InstallSplitTypeTranslations extends TranslationSection {
  const InstallSplitTypeTranslations(super.data);

  String get base => text('base');
  String get language => text('language');
  String get abi => text('abi');
  String get density => text('density');
  String get unknown => text('unknown');
}

TranslationMap _readMap(TranslationMap data, String key) {
  final value = data[key];
  return value is Map<String, dynamic> ? value : const {};
}

String _readText(TranslationMap data, String key) {
  final value = data[key];
  return value is String ? value : '';
}
