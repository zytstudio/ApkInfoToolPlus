import 'package:apk_info_tool/utils/translations.dart';
import 'package:test/test.dart';

void main() {
  test('reads nested translations without dynamic symbol lookup', () {
    const translations = Translations({
      'title': 'APK Info Tool',
      'home': {
        'info_page': 'Info Page',
        'copied_content': 'Copied content: {content}',
      },
      'install': {
        'split_type': {
          'base': 'Base Package',
        },
      },
    });

    expect(translations.title, 'APK Info Tool');
    expect(translations.home.info_page, 'Info Page');
    expect(
      translations.home.copied_content(content: 'demo.apk'),
      'Copied content: demo.apk',
    );
    expect(translations.install.split_type.base, 'Base Package');
  });

  test('missing keys return empty text instead of throwing', () {
    final translations = Translations.empty();

    expect(translations.title, isEmpty);
    expect(translations.home.info_page, isEmpty);
    expect(translations.install.split_type.base, isEmpty);
  });
}
