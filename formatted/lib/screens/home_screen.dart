import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../badges.dart';
import '../heroes.dart';
import '../models.dart';
import '../services/app_state.dart';
import '../services/decks.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets.dart';
import 'badges_screen.dart';
import 'flip_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, PracticeSet set, {int? limit, bool resume = false}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => FlipScreen(set: set, limit: limit, resume: resume),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final state = AppState.instance;
    return Scaffold(
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final resumeSet = PracticeSet.byKey(state.resumeSetKey);
          return SingleChildScrollView(
            child: Stack(
              children: [
                const Positioned(top: 0, left: 0, right: 0, child: _Landscape()),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Image.asset('assets/brand/logo.webp', width: 46, height: 46),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(context.tr('MERGELORE', '合成傳說'),
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 2.5,
                                          height: 1.25,
                                          color: c.gold)),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(context.tr('Kana Journey', '假名之旅'),
                                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.2)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            _StreakPill(days: state.streak),
                            const SizedBox(width: 8),
                            PlateIcon(
                              icon: Icons.settings_outlined,
                              label: context.tr('Settings', '設定'),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const SettingsScreen()),
                              ),
                            ),
                          ],
                        ),
                        if (state.initError != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: c.redSoft, borderRadius: BorderRadius.circular(14)),
                            child: SelectableText(
                              '${state.initError}\n${context.tr('Progress will not be saved until this is fixed.', '修復之前無法儲存進度。')}',
                              style: TextStyle(fontSize: 12, color: c.redText),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        _HeroBanner(state: state),
                        const SizedBox(height: 14),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _ContinueCard(
                                  set: resumeSet,
                                  cardId: state.resumeCardId,
                                  onTap: () =>
                                      _open(context, resumeSet ?? PracticeSet.hiragana, resume: resumeSet != null),
                                ),
                              ),
                              const SizedBox(width: 10),
                              _QuickFive(onTap: () => _open(context, resumeSet ?? PracticeSet.hiragana, limit: 5)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Panel(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(context.tr('Flips today', '今天翻牌'),
                                        style: TextStyle(fontSize: 12, color: c.muted)),
                                    Text('${state.todayFlips}',
                                        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, height: 1.2)),
                                  ],
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  context.tr('Flip at least one card a day to keep your streak', '每天至少翻一張，連續紀錄就不會中斷'),
                                  textAlign: TextAlign.right,
                                  style: TextStyle(fontSize: 12, color: c.muted),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        _TravelPackTile(state: state),
                        const SizedBox(height: 20),
                        SectionLabel(context.tr('Practice', '練習')),
                        _DeckTile(
                          glyph: 'あ',
                          title: context.tr('Hiragana', '平假名'),
                          sub: context.tr('46 basic + dakuten + combos', '46 個基本音＋濁音＋拗音'),
                          onTap: () => _open(context, PracticeSet.hiragana),
                        ),
                        _DeckTile(
                          glyph: 'ア',
                          title: context.tr('Katakana', '片假名'),
                          sub: context.tr('46 basic + dakuten + combos', '46 個基本音＋濁音＋拗音'),
                          onTap: () => _open(context, PracticeSet.katakana),
                        ),
                        _DeckTile(
                          glyph: 'あア',
                          title: context.tr('Hiragana + Katakana', '平假名＋片假名'),
                          sub: context.tr('Both scripts mixed together', '兩種假名混合練習'),
                          onTap: () => _open(context, PracticeSet.both),
                        ),
                        const SizedBox(height: 20),
                        SectionLabel(context.tr('Read it in Japan', '在日本讀懂它')),
                        Text(context.tr('Words you will see on menus, signs and shops', '菜單、招牌和商店裡常見的字'),
                            style: TextStyle(fontSize: 12, color: c.muted)),
                        const SizedBox(height: 10),
                        _DeckTile(
                          glyph: 'カ',
                          title: context.tr('Katakana words', '片假名單字'),
                          sub: 'コーヒー, ビール, タクシー…',
                          onTap: () => _open(context, PracticeSet.katakanaWords),
                        ),
                        _DeckTile(
                          glyph: '食',
                          title: context.tr('Food menu', '食物菜單'),
                          sub: context.tr('Dishes, drinks and menu words', '菜餚、飲料與菜單用語'),
                          onTap: () => _open(context, PracticeSet.foodMenu),
                        ),
                        _DeckTile(
                          glyph: '品',
                          title: context.tr('Real menus', '真實菜單'),
                          sub: context.tr('Photos of real menu writing', '真實菜單的手寫照片'),
                          onTap: () => _open(context, PracticeSet.realMenus),
                        ),
                        const SizedBox(height: 20),
                        SectionLabel(context.tr('Coming soon', '即將推出')),
                        for (final s in [
                          ('漢', context.tr('Kanji', '漢字'), context.tr('By JLPT level or topic', '依 JLPT 級別或主題')),
                          (
                            '駅',
                            context.tr('Train station', '車站'),
                            context.tr('Exits, gates, platforms, tickets', '出口、剪票口、月台、車票')
                          ),
                          (
                            '口',
                            context.tr('Signs & shops', '招牌與商店'),
                            context.tr('Toilets, doors, open or closed', '洗手間、門、營業中或休息')
                          ),
                        ])
                          _DeckTile(glyph: s.$1, title: s.$2, sub: s.$3, onTap: null),
                        const SizedBox(height: 12),
                        Center(
                          child: TextButton(
                            onPressed: () => launchUrl(Uri.parse(studioUrl), mode: LaunchMode.externalApplication),
                            child: Text(
                                context.tr(
                                    'Made by Barehand · from the world of Mergelore', '由 Barehand 製作 · 來自《合成傳說》的世界'),
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 12, color: c.gold, decoration: TextDecoration.underline)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The lead hero greets the player and reacts to today's progress.
class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final hero = HeroInfo.lead;
    final flips = state.todayFlips;
    final streak = state.streak;
    final late = DateTime.now().hour >= 19;
    final (Mood mood, String line) = switch (flips) {
      0 when late && streak > 0 => (
          Mood.tired,
          context.tr('Long day? One card is enough to keep our $streak-day streak.', '今天很累吧？翻一張就能保住我們連續 $streak 天的紀錄。'),
        ),
      0 when streak > 0 => (
          Mood.neutral,
          context.tr(
              "Ready for today's travel prep? We're on a $streak-day streak.", '準備好今天的行前練習了嗎？我們已經連續 $streak 天了。'),
        ),
      0 => (
          Mood.neutral,
          context.tr(
              "Ready to learn the signs of this realm? Let's start with a few cards.", '準備好認識這個異境的文字了嗎？先從幾張卡開始吧。'),
        ),
      >= 50 => (
          Mood.laugh,
          context.tr("$flips flips today! You're reading faster than I am.", '今天翻了 $flips 張！你讀得比我還快。'),
        ),
      _ => (
          Mood.happy,
          context.tr('$flips flips so far today. Shall we do a few more?', '今天已經翻了 $flips 張。要不要再來幾張？'),
        ),
    };
    return HeroSays(hero: hero, mood: mood, kana: timeGreeting(), text: line);
  }
}

/// Shortcut to the Travel pack, showing the newest item earned.
class _TravelPackTile extends StatelessWidget {
  const _TravelPackTile({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final earned = TravelBadge.all.where((b) => b.earned(state)).toList();
    final next = TravelBadge.all.where((b) => !b.earned(state)).toList()
      ..sort((a, b) => (b.current(state) / b.target).compareTo(a.current(state) / a.target));
    final show = earned.isNotEmpty ? earned.last : TravelBadge.all.first;
    final sub = next.isEmpty
        ? context.tr('Every item collected!', '全部收集完成！')
        : '${context.tr('Next: ', '下一件：')}${next.first.name.of(context)} · ${next.first.current(state)} / ${next.first.target}';
    return Material(
      color: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.plateRim, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BadgesScreen())),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Opacity(
                  opacity: earned.isEmpty ? 0.4 : 1,
                  child: Image.asset(show.image, width: 48, height: 48, filterQuality: FilterQuality.none),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        context.tr('Travel pack · ${earned.length} of ${TravelBadge.all.length} items',
                            '旅行背包 · ${earned.length} / ${TravelBadge.all.length} 件'),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    Text(sub, style: TextStyle(fontSize: 12, color: c.muted)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mergelore's landscape, fading into the page colour.
class _Landscape extends StatelessWidget {
  const _Landscape();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final night = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: night ? 694 : 380,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: night
                ? [c.bg.withValues(alpha: 0.55), c.bg.withValues(alpha: 0.70), c.bg]
                : [c.bg.withValues(alpha: 0.62), c.bg.withValues(alpha: 0.75), c.bg],
            stops: const [0, 0.4, 0.92],
          ),
        ),
        child: Image.asset(
          'assets/brand/landscape.webp',
          fit: BoxFit.cover,
          alignment: const Alignment(0, -0.6),
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

class _StreakPill extends StatelessWidget {
  const _StreakPill({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      label: context.tr('$days day streak', '連續 $days 天'),
      excludeSemantics: true,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: c.plate,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.plateRim, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.local_fire_department_outlined, size: 18, color: Plate.gold),
            const SizedBox(width: 4),
            Text('$days', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Plate.cream)),
          ],
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.set, required this.cardId, required this.onTap});

  final PracticeSet? set;
  final String? cardId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = set;
    return GamePlate(
      color: Plate.red,
      rim: context.c.rim,
      shadow: Plate.redShadow,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            if (s == null)
              const GlyphTile('あ')
            else
              FutureBuilder<String?>(
                future: _frontOf(s, cardId),
                builder: (context, snap) => GlyphTile(snap.data ?? ''),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s == null ? context.tr('Start here', '從這裡開始') : context.tr('Where you left off', '上次停在這裡'),
                      style: const TextStyle(fontSize: 12, color: Plate.creamSoft)),
                  Text(
                    s == null
                        ? context.tr('Hiragana', '平假名')
                        : context.tr('Continue ${s.title(false)}', '繼續${s.title(true)}'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, height: 1.3, fontWeight: FontWeight.w700, color: Plate.cream),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<String?> _frontOf(PracticeSet set, String? id) async {
    final cards = await Decks.loadSet(set);
    for (final card in cards) {
      if (card.id == id) return card.front;
    }
    return cards.isEmpty ? null : cards.first.front;
  }
}

class _QuickFive extends StatelessWidget {
  const _QuickFive({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GamePlate(
      onTap: onTap,
      child: SizedBox(
        width: 92,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.bolt_rounded, color: Plate.gold),
              Text(context.tr('Quick 5', '快速 5 張'),
                  style: const TextStyle(fontSize: 14, height: 1.3, fontWeight: FontWeight.w700, color: Plate.cream)),
              Text(context.tr('~1 min', '約 1 分鐘'),
                  style: const TextStyle(fontSize: 11, height: 1.3, color: Plate.creamSoft)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeckTile extends StatelessWidget {
  const _DeckTile({required this.glyph, required this.title, required this.sub, required this.onTap});

  final String glyph;
  final String title;
  final String sub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final enabled = onTap != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Panel(
        padding: EdgeInsets.zero,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                GlyphTile(glyph, dim: !enabled),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style:
                              TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: enabled ? c.text : c.muted)),
                      Text(sub, style: TextStyle(fontSize: 12, color: c.muted)),
                    ],
                  ),
                ),
                if (enabled)
                  Icon(Icons.chevron_right_rounded, color: c.muted)
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: c.track, borderRadius: BorderRadius.circular(999)),
                    child: Text(context.tr('Soon', '即將'),
                        style: TextStyle(fontSize: 11, color: c.muted, fontWeight: FontWeight.w700)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
