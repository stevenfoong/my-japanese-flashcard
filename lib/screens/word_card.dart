import 'package:flutter/material.dart';

import '../models.dart';
import '../services/app_state.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets.dart';

/// Look of a word deck's card: parchment, with blue ink for katakana words
/// and red ink for menus.
class _CardLook {
  const _CardLook({
    required this.label,
    required this.bg,
    required this.border,
    required this.text,
    required this.soft,
    required this.accent,
    required this.tip,
  });

  final String label;
  final Color bg;
  final Color border;
  final Color text;
  final Color soft;
  final Color accent;
  final Color tip;

  static const cafe = _CardLook(
    label: 'カタカナ · KATAKANA',
    bg: Parchment.paper,
    border: Parchment.edge,
    text: Parchment.ink,
    soft: Parchment.soft,
    accent: Color(0xFF2B4C7E),
    tip: Parchment.inset,
  );

  static const menu = _CardLook(
    label: 'お品書き · MENU',
    bg: Parchment.paper,
    border: Parchment.edge,
    text: Parchment.ink,
    soft: Parchment.soft,
    accent: Parchment.seal,
    tip: Parchment.inset,
  );

  static _CardLook of(KanaCard card) => card.deck == 'katakana_words' ? cafe : menu;
}

/// Flip card for word decks. Front: the word as written. Back: reading,
/// romaji with speaker, meaning and a tip. Tapping the card flips it, and
/// on the back counts as Got it. Photo cards show the real writing first,
/// with a switch to the typed version.
class WordCard extends StatefulWidget {
  const WordCard({super.key, required this.card, required this.flipped, required this.onTap});

  final KanaCard card;
  final bool flipped;
  final VoidCallback onTap;

  @override
  State<WordCard> createState() => _WordCardState();
}

class _WordCardState extends State<WordCard> {
  bool _typed = false;

  KanaCard get card => widget.card;
  bool get flipped => widget.flipped;
  VoidCallback get onTap => widget.onTap;

  @override
  Widget build(BuildContext context) {
    final look = _CardLook.of(card);
    return Semantics(
      button: true,
      label: flipped
          ? '${card.front}, ${card.romaji}, ${card.meaningIn(context.isZh)}. ${context.tr('Tap for Got it', '點一下表示懂了')}'
          : '${card.front}. ${context.tr('Tap to reveal', '點一下看答案')}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: look.bg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Plate.gold, width: 2),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.22), blurRadius: 20, offset: const Offset(0, 8))
            ],
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: look.border, width: 1.5),
            ),
            child: Column(
              children: [
                Text(look.label, style: TextStyle(fontSize: 12, letterSpacing: 4, color: look.soft)),
                Expanded(child: flipped ? _back(look) : _front(look)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _photo(double maxHeight) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Image.asset('assets/${card.photo}', fit: BoxFit.contain, semanticLabel: card.front),
      ),
    );
  }

  Widget _front(_CardLook look) {
    if (card.photo.isNotEmpty && !_typed) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(context.tr('REAL MENU', '真實菜單'), style: TextStyle(fontSize: 11, letterSpacing: 3, color: look.accent)),
          const SizedBox(height: 12),
          _photo(320),
          const SizedBox(height: 16),
          Text(context.tr('Read it out loud, then tap', '先唸出來，再點一下'), style: TextStyle(fontSize: 14, color: look.soft)),
          const SizedBox(height: 6),
          TextButton(
            onPressed: () => setState(() => _typed = true),
            child: Text(context.tr('Show typed', '看印刷字'), style: TextStyle(color: look.accent)),
          ),
        ],
      );
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            card.front,
            maxLines: 1,
            style: TextStyle(fontFamily: kanaFont, fontSize: 76, height: 1.2, color: look.text),
          ),
        ),
        const SizedBox(height: 14),
        Text(context.tr('Read it out loud, then tap', '先唸出來，再點一下'), style: TextStyle(fontSize: 14, color: look.soft)),
        if (card.photo.isNotEmpty)
          TextButton(
            onPressed: () => setState(() => _typed = false),
            child: Text(context.tr('Show photo', '看照片'), style: TextStyle(color: look.accent)),
          ),
      ],
    );
  }

  Widget _back(_CardLook look) {
    final mastery = AppState.instance.masteryOf(card.id);
    final showKana = card.kana.isNotEmpty && card.kana != card.front;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              if (card.photo.isNotEmpty) ...[
                _photo(110),
                const SizedBox(height: 8),
              ],
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(card.front,
                    maxLines: 1, style: TextStyle(fontFamily: kanaFont, fontSize: 40, color: look.soft)),
              ),
              if (showKana)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(card.kana,
                      maxLines: 1, style: TextStyle(fontFamily: kanaFont, fontSize: 28, color: look.text)),
                ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      card.romaji,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: look.accent, height: 1.15),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SpeakButton(
                    text: card.front,
                    reading: card.reading,
                    background: look.accent,
                    foreground: look.bg,
                    label: '${context.tr('Play', '播放')} ${card.romaji}',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(card.meaningIn(context.isZh),
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: look.text)),
              if (card.note.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: look.tip, borderRadius: BorderRadius.circular(12)),
                  child: Text(card.noteIn(context.isZh).replaceAll('-', '\u2011'), // keeps ko-o-hi-i on one line
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: look.soft)),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < AppState.masteryDays; i++)
                    Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < mastery ? look.accent : Colors.transparent,
                        border: Border.all(color: i < mastery ? look.accent : look.border, width: 2),
                      ),
                    ),
                  const SizedBox(width: 6),
                  Text(
                    mastery >= AppState.masteryDays
                        ? context.tr('Mastered', '已精通')
                        : context.tr('Tap card = Got it', '點卡片 = 懂了'),
                    style: TextStyle(fontSize: 12, color: look.soft),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
