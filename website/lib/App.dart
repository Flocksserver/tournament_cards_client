import 'package:material_ui/material_ui.dart';
import 'package:tournament_cards_website/ui/HomePage.dart';

import 'ui/TTTheme.dart';
import 'AppLocalizations.dart';
import 'AppLocalizationsDelegate.dart';
import 'ShellLanguage.dart';

class App extends StatefulWidget {
  @override
  _AppState createState() => _AppState();

  static _AppState? of(BuildContext context) => context.findAncestorStateOfType<_AppState>();
}

class _AppState extends State<App> {
  late Locale _locale = Locale.fromSubtags(languageCode: ShellLanguage.current());

  @override
  void initState() {
    super.initState();
    // The language switch lives in the TT-Hub header outside of Flutter.
    ShellLanguage.listen((code) {
      if (mounted && code != _locale.languageCode) setLocale(Locale.fromSubtags(languageCode: code));
    });
  }

  void setLocale(Locale value) {
    setState(() {
      _locale = value;
    });
  }

  Locale? getLocale() {
    return _locale;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (BuildContext context) => AppLocalizations.of(context).title,
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        ...GlobalMaterialLocalizations.delegates,
      ],
      locale: _locale,
      supportedLocales: const [
        Locale('en', ''),
        Locale('de', ''),
      ],
      title: 'TT(C) Match Generator',
      // TT-Hub design system, light or dark like the system (as the header around the app)
      theme: TTTheme.light(),
      darkTheme: TTTheme.dark(),
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      showPerformanceOverlay: false,
      home: HomePage(),
    );
  }
}


