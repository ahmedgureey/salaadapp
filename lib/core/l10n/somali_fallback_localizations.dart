import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Flutter ships no Material/Cupertino/Widgets localizations for Somali
/// (`so`), confirmed for Flutter 3.47 (REQUIREMENTS.md R-T1). Without these
/// delegates any Material widget would throw under the Somali locale.
///
/// They load the English built-in strings (tooltips such as "Back") for `so`.
/// All app text still comes from our own Somali ARB file.
const List<LocalizationsDelegate<dynamic>>
somaliFallbackDelegates = <LocalizationsDelegate<dynamic>>[
  _SomaliFallback<MaterialLocalizations>(GlobalMaterialLocalizations.delegate),
  _SomaliFallback<CupertinoLocalizations>(
    GlobalCupertinoLocalizations.delegate,
  ),
  _SomaliFallback<WidgetsLocalizations>(GlobalWidgetsLocalizations.delegate),
];

class _SomaliFallback<T> extends LocalizationsDelegate<T> {
  const _SomaliFallback(this._english);

  final LocalizationsDelegate<T> _english;

  static const Locale _en = Locale('en');

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'so';

  @override
  Future<T> load(Locale locale) => _english.load(_en);

  @override
  bool shouldReload(covariant LocalizationsDelegate<T> old) => false;

  @override
  Type get type => T;

  @override
  String toString() => 'SomaliFallback<${objectRuntimeType(T, 'T')}>';
}
