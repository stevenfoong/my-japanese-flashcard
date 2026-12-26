import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kana_cards/heroes.dart';
import 'package:kana_cards/main.dart';
import 'package:kana_cards/models.dart';
import 'package:kana_cards/screens/badges_screen.dart';
import 'package:kana_cards/screens/flip_screen.dart';
import 'package:kana_cards/screens/hero_pick_screen.dart';
import 'package:kana_cards/screens/settings_screen.dart';
import 'package:kana_cards/services/app_state.dart';
import 'package:kana_cards/services/decks.dart';
import 'package:kana_cards/services/speech.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Opens every screen in Day and Night, English and Chinese, on a normal and
/// a small phone. Text that does not fit fails the test.
/// With SHOTS=folder set, a picture of each screen is saved there as well.
final String? shots = Platform.environment['SHOTS'];
const frame = ValueKey('frame');

Future<void> loadFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final f in manifest) {
    final loader = FontLoader(f['family'] as String);
    for (final a in f['fonts'] as List) {
      loader.addFont(rootBundle.load(a['asset'] as String));
    }
    await loader.load();
  }
}

Future<void> settle(WidgetTester tester, String name) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate().toList()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pump(const Duration(milliseconds: 400));
  expect(tester.takeException(), isNull, reason: name);
  if (shots == null) return;
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(frame));
  await tester.runAsync(() async {
    final image = await box.toImage(pixelRatio: 1.5);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('$shots/$name.png')..parent.createSync(recursive: true);
    file.writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(loadFonts);

  for (final (theme, lang, size) in const [
    ('dark', 'en', Size(390, 844)),
    ('light', 'en', Size(390, 844)),
    ('dark', 'zh', Size(390, 844)),
    ('light', 'zh', Size(390, 844)),
    ('dark', 'en', Size(340, 640)),
    ('light', 'zh', Size(340, 640)),
  ]) {
    final tag = '${theme == 'dark' ? 'night' : 'day'}-$lang-${size.width.toInt()}';
    testWidgets('screens fit: $tag', (tester) async {
      debugDisableShadows = false;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final state = AppState.instance;
      final today = AppState.dayKey(DateTime.now());
      SharedPreferences.setMockInitialValues({
        'theme': theme,
        'language': lang,
        'hero': lang == 'zh' ? 'mira' : 'finn',
        'auto_play': false,
        'daily': jsonEncode({today: 32}),
        'totals': jsonEncode({'hiragana': 642, 'katakana': 210, 'food_menu': 120}),
        'earned':
            jsonEncode({'hira100': today, 'hira500': today, 'kata100': today, 'food100': today, 'streak7': today}),
        'progress': jsonEncode({
          'hira-ne': {
            'b': 2,
            'd': 0,
            'r': ['2026-01-01', '2026-01-02']
          },
        }),
        'resume_set': 'hiragana',
        'resume_card': 'hira-ne',
      });
      await tester.runAsync(() async {
        await Speech.loadIndex();
        await state.init();
        for (final s in PracticeSet.all) {
          await Decks.loadSet(s);
        }
      });
      expect(state.initError, isNull);

      await tester.pumpWidget(const RepaintBoundary(key: frame, child: KanaApp()));
      await settle(tester, '$tag-1home');
      final nav = tester.state<NavigatorState>(find.byType(Navigator));

      Future<void> open(Widget screen, String name) async {
        nav.push(MaterialPageRoute<void>(builder: (_) => screen));
        await settle(tester, '$tag-$name');
      }

      Future<void> close() async {
        nav.popUntil((r) => r.isFirst);
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
      }

      // Kana card: front, back, then a look-alike tip after "Again".
      await open(const FlipScreen(set: PracticeSet.hiragana, resume: true), '2front');
      await tester.tap(find.text('ね').last);
      await settle(tester, '$tag-3back');
      await tester.tap(find.text(lang == 'zh' ? '再來' : 'Again'));
      await settle(tester, '$tag-4tip');
      await tester.pump(const Duration(seconds: 5));
      await close();

      // Word card and photo card.
      for (final (set, id, name) in [
        (PracticeSet.katakanaWords, 'kw-koohii', '5word'),
        (PracticeSet.realMenus, 'photo-menu001-02', '6photo'),
      ]) {
        state.resumeCardId = id;
        await open(FlipScreen(set: set, resume: true), '${name}front');
        await tester.tapAt(Offset(size.width / 2, size.height * 0.24));
        await settle(tester, '$tag-${name}back');
        await close();
      }

      await open(const BadgesScreen(), '7pack');
      showHeroDialog(
        tester.element(find.byType(BadgesScreen)),
        mood: Mood.laugh,
        withPartner: true,
        text: lang == 'zh' ? '完成 5 張，連續紀錄保住了！明天同一時間見？' : '5 down, and the streak lives! Same time tomorrow?',
        itemImage: 'assets/items/honey_cake.webp',
        itemName: lang == 'zh' ? '蜂蜜蛋糕' : 'Honey Cake',
        itemWhy: lang == 'zh' ? '翻 100 張食物菜單卡' : 'Flip 100 food menu cards',
        cta: lang == 'zh' ? '回首頁' : 'Back home',
        secondary: lang == 'zh' ? '再 5 張' : '5 more',
      );
      await settle(tester, '$tag-8dialog');
      await close();
      await open(const SettingsScreen(), '9settings');
      await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
      await settle(tester, '$tag-9settings-end');
      await close();
      await open(const HeroPickScreen(), '10heroes');
      await close();
      await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -2000));
      await settle(tester, '$tag-11home-end');

      await tester.pumpWidget(const SizedBox());
      debugDisableShadows = true;
    });
  }
}
