import 'package:flutter/widgets.dart';

/// Interface languages. Every piece of interface text is written in place as
/// `context.tr('English', '繁體中文')`, so both versions stay side by side.
///
/// Names and item words follow Mergelore's own Chinese text
/// (芬恩, 米拉, 戰士, 法師, 帷幕, 冒險者的信…).
extension StringsContext on BuildContext {
  bool get isZh => Localizations.localeOf(this).languageCode == 'zh';

  String tr(String en, String zh) => isZh ? zh : en;
}

const Locale localeEn = Locale('en');
const Locale localeZh = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');

const String appNameEn = 'Mergelore: Kana Journey';
const String appNameZh = '合成傳說：假名之旅';
