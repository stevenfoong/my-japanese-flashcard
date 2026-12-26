import 'package:flutter/material.dart';

import '../badges.dart';
import '../services/app_state.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets.dart';

/// The Travel pack: achievements shown as Mergelore items.
class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key});

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = AppState.instance;
    final all = TravelBadge.all;
    final got = all.where((b) => b.earned(s)).length;
    final sel = all.firstWhere((b) => b.id == _selected,
        orElse: () => all.firstWhere((b) => !b.earned(s), orElse: () => all.first));
    final groups = <Bilingual, List<TravelBadge>>{};
    for (final b in all) {
      groups.putIfAbsent(b.group, () => []).add(b);
    }
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const BackSquare(),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr('Travel pack', '旅行背包'),
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                        Text(context.tr('$got of ${all.length} items collected', '已收集 $got / ${all.length} 件'),
                            style: TextStyle(fontSize: 12, color: c.muted)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Panel(
                bright: true,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    _ItemImage(badge: sel, size: 84, earned: sel.earned(s)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(sel.name.of(context), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                          Text(sel.how.of(context), style: TextStyle(fontSize: 13, color: c.muted)),
                          const SizedBox(height: 2),
                          Text(
                            sel.earned(s)
                                ? context.tr('Collected', '已獲得')
                                : '${context.tr('In progress', '進行中')} · ${sel.current(s)} / ${sel.target}',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700, color: sel.earned(s) ? c.green : c.amber),
                          ),
                          Text(context.tr('An item from Mergelore', '《合成傳說》的物品'),
                              style: TextStyle(fontSize: 11, color: c.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    for (final g in groups.entries) ...[
                      SectionLabel(g.key.of(context)),
                      GridView.count(
                        crossAxisCount: 4,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 0.82,
                        children: [
                          for (final b in g.value)
                            _BadgeCell(
                                badge: b, selected: b.id == sel.id, onTap: () => setState(() => _selected = b.id)),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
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

class _ItemImage extends StatelessWidget {
  const _ItemImage({required this.badge, required this.size, required this.earned});

  final TravelBadge badge;
  final double size;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final img = ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.17),
      child: Image.asset(badge.image, width: size, height: size, filterQuality: FilterQuality.none),
    );
    if (earned) return img;
    return Opacity(
      opacity: 0.4,
      child: ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]),
        child: img,
      ),
    );
  }
}

class _BadgeCell extends StatelessWidget {
  const _BadgeCell({required this.badge, required this.selected, required this.onTap});

  final TravelBadge badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final earned = badge.earned(AppState.instance);
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${badge.name.of(context)}, ${earned ? context.tr('collected', '已獲得') : context.tr('not collected yet', '尚未獲得')}',
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: selected ? c.rim : c.line, width: 2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ItemImage(badge: badge, size: 52, earned: earned),
              const SizedBox(height: 4),
              Text(badge.short.of(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}
