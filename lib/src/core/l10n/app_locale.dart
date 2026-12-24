import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// The app speaks Vietnamese only: Material's own texts (date pickers, the
/// text selection menu, tooltips) follow it.
const Locale appLocale = Locale('vi');

const List<Locale> appSupportedLocales = [appLocale];

const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];
