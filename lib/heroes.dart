import 'package:flutter/material.dart';

import 'services/app_state.dart';
import 'theme.dart';

/// The expressions both heroes have. [down] is Finn's "worried" and Mira's "sad".
enum Mood { neutral, happy, laugh, thinking, surprised, tired, down }

/// Finn and Mira, the two heroes of Mergelore, who travel with the player.
class HeroInfo {
  const HeroInfo({required this.id, required this.name, required this.role, required this.blurb, required this.downFile});

  final String id;
  final String name;
  final String role;
  final String blurb;
  final String downFile;

  static const finn = HeroInfo(
    id: 'finn',
    name: 'Finn',
    role: 'Fighter',
    blurb: 'Brave, warm, a little reckless with new words.',
    downFile: 'worried',
  );
  static const mira = HeroInfo(
    id: 'mira',
    name: 'Mira',
    role: 'Mage',
    blurb: 'Clever and playful. Loves a good puzzle.',
    downFile: 'sad',
  );
  static const all = [finn, mira];

  static HeroInfo byId(String id) => id == 'mira' ? mira : finn;

  /// The hero leading the way, and the one travelling along.
  static HeroInfo get lead => byId(AppState.instance.hero);
  static HeroInfo get partner => lead.id == 'finn' ? mira : finn;

  String portrait(Mood mood) => 'assets/heroes/${id}_${mood == Mood.down ? downFile : mood.name}.webp';

  Color accent(BuildContext context) => id == 'finn' ? context.c.redText : context.c.blue;
  Color tint(BuildContext context) => id == 'finn' ? context.c.redSoft : context.c.blueSoft;
}

/// Link shown in the studio credit.
const String studioUrl = 'https://www.barehandsgame.com/';

/// Head-and-shoulders crop of a hero portrait.
class HeroPortrait extends StatelessWidget {
  const HeroPortrait({super.key, required this.hero, required this.mood, required this.width, required this.height});

  final HeroInfo hero;
  final Mood mood;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        child: Image.asset(
          hero.portrait(mood),
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          semanticLabel: hero.name,
          gaplessPlayback: true,
        ),
      ),
    );
  }
}

/// A hero with a speech bubble beside them. Used on Home and for reactions.
class HeroSays extends StatelessWidget {
  const HeroSays({
    super.key,
    required this.hero,
    required this.mood,
    required this.text,
    this.kana,
    this.child,
    this.portraitWidth = 112,
  });

  final HeroInfo hero;
  final Mood mood;
  final String text;
  final String? kana;
  final Widget? child;
  final double portraitWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 12, 12, 0),
      decoration: BoxDecoration(color: hero.tint(context), borderRadius: BorderRadius.circular(22)),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          HeroPortrait(hero: hero, mood: mood, width: portraitWidth, height: portraitWidth * 1.38),
          const SizedBox(width: 4),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 14, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (kana != null)
                          Text(kana!, style: TextStyle(fontFamily: kanaFont, fontSize: 20, color: hero.accent(context))),
                        Text(text, style: TextStyle(fontSize: 13.5, height: 1.45, color: c.text)),
                        if (child != null) ...[const SizedBox(height: 8), child!],
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(hero.name,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: hero.accent(context))),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A short greeting in Japanese for the time of day, so even hello is practice.
String timeGreeting() {
  final h = DateTime.now().hour;
  if (h < 11) return 'おはよう!';
  if (h < 18) return 'こんにちは!';
  return 'こんばんは!';
}

/// A pop-up with the lead hero reacting, optionally showing an item or the partner.
/// Returns true for the main button, false for [secondary].
Future<bool> showHeroDialog(
  BuildContext context, {
  required Mood mood,
  required String text,
  String? itemImage,
  String? itemName,
  String? itemWhy,
  bool withPartner = false,
  String cta = 'OK',
  String? secondary,
}) async {
  final hero = HeroInfo.lead;
  final partner = HeroInfo.partner;
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final c = ctx.c;
      return Dialog(
        backgroundColor: c.card,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      HeroPortrait(hero: hero, mood: mood, width: 140, height: 193),
                      if (withPartner)
                        Positioned(
                          right: -18,
                          top: 0,
                          child: HeroPortrait(hero: partner, mood: Mood.happy, width: 70, height: 80),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 18, bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(hero.name,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: hero.accent(ctx))),
                          const SizedBox(height: 4),
                          Text(text, style: TextStyle(fontSize: 16, height: 1.45, color: c.text)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (itemImage != null)
                Container(
                  margin: const EdgeInsets.only(left: 16, top: 4, bottom: 4),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(itemImage, width: 52, height: 52),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(itemName ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                            if (itemWhy != null) Text(itemWhy, style: TextStyle(fontSize: 12, color: c.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Row(
                  children: [
                    if (secondary != null) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                          child: Text(secondary),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: c.inverse,
                          foregroundColor: c.onInverse,
                        ),
                        child: Text(cta),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? true;
}
