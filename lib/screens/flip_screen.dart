import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../badges.dart';
import '../heroes.dart';
import '../models.dart';
import '../services/app_state.dart';
import '../services/decks.dart';
import '../services/speech.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets.dart';
import 'word_card.dart';

/// The endless flip-card session. Tap the front to reveal; on the back,
/// Again / Skip / Got it, or tap empty space for Got it.
class FlipScreen extends StatefulWidget {
  const FlipScreen({super.key, required this.set, this.limit, this.resume = false});

  final PracticeSet set;

  /// Stop after this many answers (Quick 5). Null means endless.
  final int? limit;

  /// Start from the card the player stopped on last time.
  final bool resume;

  @override
  State<FlipScreen> createState() => _FlipScreenState();
}

class _FlipScreenState extends State<FlipScreen> {
  final _rng = math.Random();
  final _state = AppState.instance;

  List<KanaCard> _pool = const [];
  final Map<String, KanaCard> _byId = {};

  /// Cards answered "Again": (card id, show again after this many cards).
  final List<(String, int)> _againQueue = [];

  KanaCard? _card;
  String? _error;
  bool _flipped = false;
  int _shown = 0;
  int _answered = 0;

  /// "Got it" answers in a row this session, for the hero's cheer.
  int _gotRow = 0;

  /// Card number of the last look-alike tip, so tips don't nag.
  int _lastTipAt = -10;

  /// A short hero reaction shown over the bottom of the card.
  (Mood, String)? _reaction;
  Timer? _reactionTimer;
  bool _dialogOpen = false;

  @override
  void dispose() {
    _reactionTimer?.cancel();
    super.dispose();
  }

  void _react(Mood mood, String text) {
    _reactionTimer?.cancel();
    setState(() => _reaction = (mood, text));
    _reactionTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _reaction = null);
    });
  }

  /// Awards any badge just reached and lets the hero present it.
  Future<void> _checkBadges() async {
    final fresh = await TravelBadge.collectNew();
    if (fresh.isEmpty || !mounted || _dialogOpen) return;
    final b = fresh.first;
    final more = fresh.length - 1;
    _dialogOpen = true;
    final name = b.name.of(context);
    await showHeroDialog(
      context,
      mood: Mood.surprised,
      text: more > 0
          ? context.tr(
              'Look, the $name! You earned it. And $more more ${more == 1 ? 'item' : 'items'} in your Travel pack.',
              '你看，是$name！這是你贏得的。旅行背包裡還多了 $more 件物品。')
          : context.tr('Look, the $name! You earned it.', '你看，是$name！這是你贏得的。'),
      itemImage: b.image,
      itemName: name,
      itemWhy: b.how.of(context),
      cta: context.tr('Add to my pack', '放進背包'),
    );
    _dialogOpen = false;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final List<KanaCard> cards;
    try {
      cards = await Decks.loadSet(widget.set);
    } catch (e) {
      if (mounted) setState(() => _error = 'Cards could not be loaded: $e');
      return;
    }
    if (!mounted) return;
    _pool = cards;
    for (final c in cards) {
      _byId[c.id] = c;
    }
    KanaCard? first;
    if (widget.resume) first = _byId[_state.resumeCardId];
    _show(first ?? _pickNext());
  }

  void _show(KanaCard card) {
    setState(() {
      _card = card;
      _flipped = false;
      _shown++;
    });
    _state.saveResume(widget.set, card);
  }

  KanaCard _pickNext() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final currentId = _card?.id;

    // 1. A card answered "Again" whose short wait is over.
    final ready = _againQueue.indexWhere((e) => e.$2 <= _shown && e.$1 != currentId);
    if (ready >= 0) {
      final card = _byId[_againQueue.removeAt(ready).$1];
      if (card != null) return card;
    }

    final others = _pool.where((c) => c.id != currentId).toList();
    if (others.isEmpty) return _pool.first;
    bool waiting(KanaCard c) => _againQueue.any((e) => e.$1 == c.id);

    // 2. Cards that are due for review.
    final due = others.where((c) {
      final p = _state.progressOf(c.id);
      return p != null && p.due <= now && !waiting(c);
    }).toList();
    if (due.isNotEmpty) return due[_rng.nextInt(due.length)];

    // 3. New cards, mostly in chart order (あいうえお…) so beginners build up.
    final fresh = others.where((c) => _state.progressOf(c.id) == null).toList();
    if (fresh.isNotEmpty) {
      final n = widget.set.decks.length > 1 ? fresh.length : math.min(5, fresh.length);
      return fresh[_rng.nextInt(n)];
    }

    // 4. Everything is learned and not yet due: review the ones due soonest.
    others.sort((a, b) => _state.progressOf(a.id)!.due.compareTo(_state.progressOf(b.id)!.due));
    return others[_rng.nextInt(math.min(8, others.length))];
  }

  void _flip() {
    final card = _card;
    if (card == null || _flipped) return;
    setState(() => _flipped = true);
    if (_state.autoPlay) Speech.speak(card.front, reading: card.reading);
    _state.recordFlip(card).then((_) => _checkBadges());
  }

  Future<void> _answer(Answer? a) async {
    final card = _card;
    if (card == null) return;
    if (a != null) {
      await _state.answer(card, a);
      if (!mounted) return;
      if (a == Answer.again) {
        _againQueue.add((card.id, _shown + 4));
        _gotRow = 0;
        if (card.lookAlike.isNotEmpty && _shown - _lastTipAt >= 4) {
          _lastTipAt = _shown;
          _react(
              Mood.thinking,
              context.tr(
                '${card.front} again? It is easy to mix up with ${card.lookAlike.join(' and ')}. Look closely at the shape.',
                '又是「${card.front}」？它很容易和「${card.lookAlike.join('」「')}」搞混。仔細看看字形。',
              ));
        }
      } else {
        _gotRow++;
        if (const [10, 25, 50, 100].contains(_gotRow)) {
          _react(
              Mood.happy, context.tr("$_gotRow in a row! You're reading faster than I am.", '連對 $_gotRow 張！你讀得比我還快。'));
        }
      }
      _answered++;
      final limit = widget.limit;
      if (limit != null && _answered >= limit) {
        if (mounted) _finishQuick();
        return;
      }
    }
    if (mounted) _show(_pickNext());
  }

  Future<void> _finishQuick() async {
    await _state.recordQuickSession();
    await _checkBadges();
    if (!mounted) return;
    _dialogOpen = true;
    final home = await showHeroDialog(
      context,
      mood: Mood.laugh,
      withPartner: true,
      text: context.tr(
          '${widget.limit} down, and the streak lives! Same time tomorrow?', '完成 ${widget.limit} 張，連續紀錄保住了！明天同一時間見？'),
      cta: context.tr('Back home', '回首頁'),
      secondary: context.tr('5 more', '再 5 張'),
    );
    _dialogOpen = false;
    if (!mounted) return;
    if (home) {
      Navigator.of(context).pop();
    } else {
      setState(() => _answered = 0);
      _show(_pickNext());
    }
  }

  Widget _cardArea(KanaCard? card, AppColors c) {
    if (card == null) {
      return Center(
        child: _error == null
            ? const CircularProgressIndicator()
            : SelectableText(_error!, style: TextStyle(color: c.redText)),
      );
    }
    return ParchmentScope(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: ScaleTransition(scale: Tween(begin: 0.96, end: 1.0).animate(anim), child: child),
        ),
        child: card.isWord
            ? WordCard(
                key: ValueKey('${_flipped ? 'b' : 'f'}${card.id}$_shown'),
                card: card,
                flipped: _flipped,
                onTap: _flipped ? () => _answer(Answer.gotIt) : _flip,
              )
            : _flipped
                ? _CardBack(key: ValueKey('b${card.id}$_shown'), card: card, onEmptyTap: () => _answer(Answer.gotIt))
                : _CardFront(key: ValueKey('f${card.id}$_shown'), card: card, onTap: _flip),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final card = _card;
    final limit = widget.limit;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  const BackSquare(),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.set.title(context.isZh),
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                        Text(
                          limit == null
                              ? context.tr('Endless · tap Back to stop', '無限模式 · 按返回停止')
                              : context.tr('Quick $limit · ${math.min(_answered + 1, limit)} of $limit',
                                  '快速 $limit 張 · 第 ${math.min(_answered + 1, limit)} / $limit 張'),
                          style: TextStyle(fontSize: 12, color: c.muted),
                        ),
                      ],
                    ),
                  ),
                  ListenableBuilder(
                    listenable: _state,
                    builder: (context, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${_state.todayFlips}',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.gold)),
                        Text(context.tr('flips today', '今天翻牌'), style: TextStyle(fontSize: 12, color: c.muted)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(child: _cardArea(card, c)),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: _reaction == null
                            ? const SizedBox.shrink()
                            : GestureDetector(
                                key: ValueKey(_reaction),
                                onTap: () => setState(() => _reaction = null),
                                child: HeroSays(
                                  hero: HeroInfo.lead,
                                  mood: _reaction!.$1,
                                  text: _reaction!.$2,
                                  portraitWidth: 82,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    flex: 10,
                    child: _BottomButton(
                      label: context.tr('Again', '再來'),
                      color: Plate.red,
                      shadow: Plate.redShadow,
                      onTap: _flipped ? () => _answer(Answer.again) : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 10,
                    child: _BottomButton(
                      label: context.tr('Skip', '跳過'),
                      onTap: card == null ? null : () => _answer(null),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 13,
                    child: _BottomButton(
                      label: context.tr('Got it', '懂了'),
                      color: Plate.green,
                      shadow: Plate.greenShadow,
                      onTap: _flipped ? () => _answer(Answer.gotIt) : null,
                    ),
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

class _BottomButton extends StatelessWidget {
  const _BottomButton({required this.label, required this.onTap, this.color, this.shadow});

  final String label;
  final VoidCallback? onTap;

  /// Null uses the bronze plate.
  final Color? color;
  final Color? shadow;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: GamePlate(
          color: color,
          shadow: shadow,
          rim: color == null ? null : context.c.rim,
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: Center(
              child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Plate.cream)),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront({super.key, required this.card, required this.onTap});

  final KanaCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      label: context.tr('Card ${card.front}. Tap to reveal', '卡片 ${card.front}。點一下看答案'),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: _CardShell(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                child: Text(
                  card.front,
                  style: TextStyle(fontFamily: kanaFont, fontSize: card.front.length > 1 ? 130 : 170, height: 1.1),
                ),
              ),
              const SizedBox(height: 12),
              Text(context.tr('Say it out loud, then tap to reveal', '先唸出來，再點一下看答案'),
                  style: TextStyle(fontSize: 14, color: c.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Parchment.paper,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Plate.gold, width: 2),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.22), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Parchment.edge, width: 1.5),
        ),
        child: child,
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack({super.key, required this.card, required this.onEmptyTap});

  final KanaCard card;
  final VoidCallback onEmptyTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final mastery = AppState.instance.masteryOf(card.id);
    final partnerScript = card.deck == 'hiragana' ? context.tr('Katakana', '片假名') : context.tr('Hiragana', '平假名');
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onEmptyTap,
      child: _CardShell(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(card.front,
                          style:
                              TextStyle(fontFamily: kanaFont, fontSize: card.front.length > 1 ? 64 : 88, height: 1.1)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    card.romaji,
                                    style:
                                        TextStyle(fontSize: 40, fontWeight: FontWeight.w700, color: c.red, height: 1.1),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SpeakButton(
                                    text: card.front,
                                    background: c.red,
                                    foreground: c.onAccent,
                                    label: '${context.tr('Play', '播放')} ${card.romaji}'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                for (var i = 0; i < AppState.masteryDays; i++)
                                  Container(
                                    width: 12,
                                    height: 12,
                                    margin: const EdgeInsets.only(right: 6),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: i < mastery ? c.green : Colors.transparent,
                                      border: Border.all(color: i < mastery ? c.green : Parchment.edge, width: 2),
                                    ),
                                  ),
                                Flexible(
                                  child: Text(
                                    mastery >= AppState.masteryDays
                                        ? context.tr('Mastered', '已精通')
                                        : context.tr('$mastery of ${AppState.masteryDays} days right',
                                            '${AppState.masteryDays} 天中答對 $mastery 天'),
                                    style: TextStyle(fontSize: 12, color: c.muted),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (card.note.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(card.noteIn(context.isZh), style: TextStyle(fontSize: 13, color: c.muted)),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _InfoBox(
                          bg: c.blueSoft,
                          fg: c.blue,
                          big: card.partner,
                          title: partnerScript,
                          sub: context.tr('same sound', '同一個音'),
                        ),
                      ),
                      if (card.lookAlike.isNotEmpty) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: _InfoBox(
                            bg: c.amberSoft,
                            fg: c.amber,
                            big: card.lookAlike.join(' '),
                            title: context.tr("Don't mix up", '別混淆'),
                            sub: '',
                            icon: Icons.warning_amber_rounded,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (card.examples.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      context.tr('EXAMPLE WORDS · HOLD SPEAKER FOR SLOW', '例詞 · 長按喇叭可放慢'),
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1, color: c.muted),
                    ),
                    const SizedBox(height: 4),
                    for (final e in card.examples) _ExampleRow(example: e, highlight: card.front),
                  ],
                  const SizedBox(height: 12),
                  Text(context.tr('Tap empty space = Got it', '點空白處 = 懂了'),
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: c.muted)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({
    required this.bg,
    required this.fg,
    required this.big,
    required this.title,
    required this.sub,
    this.icon,
  });

  final Color bg;
  final Color fg;
  final String big;
  final String title;
  final String sub;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: fg, size: 20),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
                Text(big, style: TextStyle(fontFamily: kanaFont, fontSize: 24, color: context.c.text)),
                if (sub.isNotEmpty) Text(sub, style: TextStyle(fontSize: 11, color: fg)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExampleRow extends StatelessWidget {
  const _ExampleRow({required this.example, required this.highlight});

  final Example example;
  final String highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (before, hit, after) = splitHighlight(example.word, highlight);
    final base = TextStyle(fontFamily: kanaFont, fontSize: 24, color: c.text);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFD9C596)))),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text.rich(
              TextSpan(style: base, children: [
                TextSpan(text: before),
                TextSpan(text: hit, style: TextStyle(color: c.red, backgroundColor: c.redSoft)),
                TextSpan(text: after),
              ]),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(example.romaji, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                Text(example.meaningIn(context.isZh), style: TextStyle(fontSize: 12, color: c.muted)),
              ],
            ),
          ),
          SpeakButton(
            text: example.word,
            background: c.blueSoft,
            foreground: c.blue,
            label: '${context.tr('Play', '播放')} ${example.romaji}',
          ),
        ],
      ),
    );
  }
}
