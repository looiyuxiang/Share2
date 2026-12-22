import 'package:intl/date_symbol_data_local.dart';

import 'strings_en.dart';
import 'strings_ms.dart';
import 'strings_zh.dart';

export 'strings_en.dart';

/// The languages the app speaks. Stored by [code].
enum Language {
  english('en', 'English', WordsEn()),
  malay('ms', 'Bahasa Melayu', WordsMs()),
  chinese('zh', '中文', WordsZh());

  const Language(this.code, this.ownName, this.words);
  final String code;

  /// The language's name in itself, so anyone can find their own.
  final String ownName;
  final WordsEn words;

  /// English when [code] is not one the app knows.
  static Language of(String? code) =>
      values.firstWhere((l) => l.code == code, orElse: () => Language.english);
}

Language _language = Language.english;

/// The language the app shows now. Widgets don't listen to this: the app
/// changes it through languageProvider, which also redraws every screen.
Language get language => _language;
set language(Language l) {
  if (l != Language.english) initializeDateFormatting(l.code);
  _language = l;
}

/// The words of the language chosen now, as in `S.save`.
// ignore: non_constant_identifier_names
WordsEn get S => _language.words;
