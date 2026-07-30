import 'package:apk_info_tool/config.dart';
import 'package:apk_info_tool/gen/strings.g.dart';
import 'package:apk_info_tool/pages/home_page.dart';
import 'package:apk_info_tool/pages/setting_page.dart';
import 'package:apk_info_tool/theme/theme_manager.dart';
import 'package:apk_info_tool/utils/i18n_manager.dart';
import 'package:apk_info_tool/utils/logger.dart';
import 'package:apk_info_tool/utils/tool_paths.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:window_manager/window_manager.dart';

late PackageInfo packageInfo;

String apkByArgs = "";

final _navigatorKey = GlobalKey<NavigatorState>();

void main(List<String> arguments) async {
  WidgetsFlutterBinding.ensureInitialized();

  await ToolPaths.init();
  await Config.init();
  await Config.loadConfig();

  packageInfo = await PackageInfo.fromPlatform();

  await LoggerInit.instance.init();

  log.info("main: arguments=$arguments");
  if (arguments.isNotEmpty) {
    apkByArgs = arguments.first;
  }

  if (isDesktop) {
    await windowManager.ensureInitialized();
  }

  await I18nManager.instance.init();

  final lang = Config.language.value;
  if (lang.isNotEmpty && lang != Config.kLanguageAuto) {
    I18nManager.instance.setLanguageByLocale(lang);
  }

  if (isDesktop) {
    windowManager.waitUntilReadyToShow().then((_) async {
      await windowManager.setMinimumSize(const Size(400, 400));
      await windowManager.setSize(const Size(500, 600));
      await windowManager.setTitle('${t.title} v${packageInfo.version}');
      await windowManager.show();
    });
  }

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();
    I18nManager.instance.addListener(_onLocaleChanged);
  }

  @override
  void dispose() {
    I18nManager.instance.removeListener(_onLocaleChanged);
    super.dispose();
  }

  void _onLocaleChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final localeStr = I18nManager.instance.currentLocale;
    final parts = localeStr.split(RegExp(r'[-_]'));
    final locale = parts.length >= 2
        ? Locale(parts[0], parts[1])
        : Locale(parts[0]);

    final themeManager = ref.watch(themeManagerProvider);
    return MaterialApp(
      navigatorKey: _navigatorKey,
      locale: locale,
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      title: t.title,
      initialRoute: "/",
      theme: themeManager.lightTheme,
      darkTheme: themeManager.darkTheme,
      themeMode: themeManager.themeModeEnum,
      routes: {
        "/": (context) => const HomePage(),
        "setting": (context) => const SettingPage(),
      },
      builder: (context, child) {
        return _GlobalShortcuts(child: child!);
      },
    );
  }
}

class _GlobalShortcuts extends StatelessWidget {
  final Widget child;

  const _GlobalShortcuts({required this.child});

  Future<void> _handleBackOrClose() async {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;
    final didPop = await navigator.maybePop();
    if (!didPop && isDesktop) {
      windowManager.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;

        final isCtrlW = HardwareKeyboard.instance.isControlPressed &&
            event.logicalKey == LogicalKeyboardKey.keyW;
        final isEsc = event.logicalKey == LogicalKeyboardKey.escape;

        if (isCtrlW || isEsc) {
          _handleBackOrClose();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: child,
    );
  }
}

bool get isDesktop {
  if (kIsWeb) return false;
  return [
    TargetPlatform.windows,
    TargetPlatform.linux,
    TargetPlatform.macOS,
  ].contains(defaultTargetPlatform);
}
