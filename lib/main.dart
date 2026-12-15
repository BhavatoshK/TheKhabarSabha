import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'config.dart';
import 'screens/shell.dart';
import 'services/api.dart';
import 'services/notify.dart';
import 'services/settings.dart';
import 'services/tts.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = true;
  final settings = SettingsModel();
  final bookmarks = BookmarksModel();
  await Future.wait([
    settings.load(),
    bookmarks.load(),
    Api.clearStaleCache(),
  ]);

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider.value(value: bookmarks),
      ChangeNotifierProvider(create: (_) => TtsService()),
    ],
    child: const TksApp(),
  ));

  // notifications ka setup UI ke baad (app jaldi khule)
  try {
    await NotifyService.init();
    if (settings.notifications) await NotifyService.setEnabled(true);
  } catch (_) {}
}

class TksApp extends StatelessWidget {
  const TksApp({super.key});

  ThemeData _theme(Brightness b) {
    final dark = b == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppConfig.navy,
      brightness: b,
      primary: dark ? const Color(0xFF8FB0FF) : AppConfig.navy,
      secondary: AppConfig.red,
      surface: dark ? const Color(0xFF111827) : Colors.white,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          dark ? const Color(0xFF0B1220) : const Color(0xFFF4F6FA),
    );
    final text = GoogleFonts.notoSansDevanagariTextTheme(base.textTheme);
    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? const Color(0xFF111827) : Colors.white,
        foregroundColor: dark ? Colors.white : AppConfig.navy,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        systemOverlayStyle:
            dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: dark ? const Color(0xFF111827) : Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: dark ? Colors.white : AppConfig.navy,
        unselectedLabelColor: dark ? Colors.white60 : Colors.black54,
        indicatorColor: AppConfig.red,
        labelStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: text.titleSmall,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dark ? const Color(0xFF111827) : Colors.white,
        indicatorColor: AppConfig.red.withValues(alpha: 0.12),
        labelTextStyle: WidgetStatePropertyAll(text.labelSmall),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsModel>();
    return MaterialApp(
      title: AppConfig.appName,
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      themeMode: s.themeMode,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: Shell(),
    );
  }
}
