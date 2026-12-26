import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/hero_pick_screen.dart';
import 'screens/home_screen.dart';
import 'services/app_state.dart';
import 'services/speech.dart';
import 'strings.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicenses();
  // Draw the app straight away; saved data loads in the background.
  runApp(const KanaApp());
  Speech.loadIndex();
  await AppState.instance.init();
}

void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      const ['Klee One font'],
      await rootBundle.loadString('assets/fonts/OFL-KleeOne.txt'),
    );
    yield LicenseEntryWithLineBreaks(
      const ['Noto Sans TC font'],
      await rootBundle.loadString('assets/fonts/OFL-NotoSansTC.txt'),
    );
  });
}

class KanaApp extends StatelessWidget {
  const KanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) => MaterialApp(
        onGenerateTitle: (context) => context.tr(appNameEn, appNameZh),
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        locale: AppState.instance.locale,
        supportedLocales: const [localeEn, localeZh],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: Theme.of(context).brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: child!,
        ),
        themeMode: AppState.instance.themeMode,
        home: !AppState.instance.loaded
            ? const Scaffold(body: SizedBox.shrink())
            : AppState.instance.heroChosen
                ? const HomeScreen()
                : const HeroPickScreen(),
      ),
    );
  }
}
