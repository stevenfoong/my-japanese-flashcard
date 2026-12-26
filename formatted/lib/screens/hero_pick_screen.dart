import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../heroes.dart';
import '../services/app_state.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets.dart';

/// First launch: choose whether Finn or Mira leads the way.
/// Also opened from Settings, where [fromSettings] shows a back button.
class HeroPickScreen extends StatefulWidget {
  const HeroPickScreen({super.key, this.fromSettings = false});

  final bool fromSettings;

  @override
  State<HeroPickScreen> createState() => _HeroPickScreenState();
}

class _HeroPickScreenState extends State<HeroPickScreen> {
  late String _pick = AppState.instance.hero;

  Future<void> _confirm() async {
    await AppState.instance.setHero(_pick);
    if (widget.fromSettings && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final pick = HeroInfo.byId(_pick);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 44),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.fromSettings) ...[
                    const Align(alignment: Alignment.centerLeft, child: BackSquare()),
                    const SizedBox(height: 14),
                  ],
                  Text(context.tr('MERGELORE · KANA JOURNEY', '合成傳說 · 假名之旅'),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 2, color: c.gold)),
                  const SizedBox(height: 10),
                  Text(context.tr("Who's leading the way?", '由誰帶路？'),
                      style: const TextStyle(fontSize: 28, height: 1.2, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Text(
                    context.tr(
                      'Beyond the Veil lies a realm whose signs no one in the party can read. '
                          'Finn and Mira will learn them with you.',
                      '帷幕之外有一個異境，那裡的文字隊伍裡沒有人看得懂。芬恩和米拉會跟你一起學。',
                    ),
                    style: TextStyle(fontSize: 14, height: 1.55, color: c.muted),
                  ),
                  const SizedBox(height: 18),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final h in HeroInfo.all) ...[
                          if (h != HeroInfo.all.first) const SizedBox(width: 12),
                          Expanded(
                              child: _HeroCard(
                                  hero: h, selected: h.id == _pick, onTap: () => setState(() => _pick = h.id))),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    context.tr('The other one travels along and cheers you on. You can switch any time in Settings.',
                        '另一位也會同行，為你加油。隨時可以在設定裡更換。'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, height: 1.5, color: c.muted),
                  ),
                  const SizedBox(height: 24),
                  PlateButton(
                    onTap: _confirm,
                    height: 54,
                    label: widget.fromSettings
                        ? context.tr('Travel with ${pick.name(context)}', '和${pick.name(context)}同行')
                        : context.tr('Set out with ${pick.name(context)}', '和${pick.name(context)}一起出發'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => launchUrl(Uri.parse(studioUrl), mode: LaunchMode.externalApplication),
                    child: Text(
                        context.tr('Made by Barehand · from the world of Mergelore', '由 Barehand 製作 · 來自《合成傳說》的世界'),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: c.gold, decoration: TextDecoration.underline)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.hero, required this.selected, required this.onTap});

  final HeroInfo hero;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final accent = hero.accent(context);
    return Semantics(
      button: true,
      selected: selected,
      label: '${hero.name(context)}, ${hero.role(context)}',
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? c.rim : c.line, width: 3),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: hero.tint(context),
                height: 200,
                child: Image.asset(hero.portrait(Mood.neutral), fit: BoxFit.cover, alignment: Alignment.topCenter),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(hero.name(context),
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                        ),
                        if (selected)
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(color: c.rim, shape: BoxShape.circle),
                            child: Icon(Icons.check_rounded, size: 16, color: Parchment.ink),
                          ),
                      ],
                    ),
                    Text(hero.role(context),
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accent)),
                    const SizedBox(height: 3),
                    Text(hero.blurb(context), style: TextStyle(fontSize: 12, height: 1.45, color: c.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
