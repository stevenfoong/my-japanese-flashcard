import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../heroes.dart';
import '../services/app_state.dart';
import '../theme.dart';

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
                  Text('MERGELORE · A SIDE JOURNEY',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 2, color: c.amber)),
                  const SizedBox(height: 10),
                  const Text("Who's leading the way?",
                      style: TextStyle(fontSize: 28, height: 1.2, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Text(
                    'Beyond the Veil lies a realm whose signs no one in the party can read. '
                    'Finn and Mira will learn them with you.',
                    style: TextStyle(fontSize: 14, height: 1.55, color: c.muted),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final h in HeroInfo.all) ...[
                        if (h != HeroInfo.all.first) const SizedBox(width: 12),
                        Expanded(child: _HeroCard(hero: h, selected: h.id == _pick, onTap: () => setState(() => _pick = h.id))),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'The other one travels along and cheers you on. You can switch any time in Settings.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, height: 1.5, color: c.muted),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _confirm,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      backgroundColor: c.inverse,
                      foregroundColor: c.onInverse,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'MPlusRounded'),
                    ),
                    child: Text(widget.fromSettings ? 'Travel with ${pick.name}' : 'Set out with ${pick.name}'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => launchUrl(Uri.parse(studioUrl), mode: LaunchMode.externalApplication),
                    child: Text('Made by Barehand · from the world of Mergelore',
                        style: TextStyle(fontSize: 12, color: c.blue, decoration: TextDecoration.underline)),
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
      label: '${hero.name}, ${hero.role}',
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: selected ? accent : c.line, width: 3),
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
                          child: Text(hero.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                        ),
                        if (selected)
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                            child: Icon(Icons.check_rounded, size: 16, color: c.onAccent),
                          ),
                      ],
                    ),
                    Text(hero.role, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accent)),
                    const SizedBox(height: 3),
                    Text(hero.blurb, style: TextStyle(fontSize: 12, height: 1.45, color: c.muted)),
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
