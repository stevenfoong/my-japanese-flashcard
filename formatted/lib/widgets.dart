import 'package:flutter/material.dart';

import 'services/speech.dart';
import 'strings.dart';
import 'theme.dart';

/// Rounded square button with a speaker icon. Tap plays, long-press plays slowly.
class SpeakButton extends StatelessWidget {
  const SpeakButton({
    super.key,
    required this.text,
    this.reading,
    required this.background,
    required this.foreground,
    this.size = 44,
    this.label,
  });

  final String text;
  final String? reading;
  final Color background;
  final Color foreground;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${label ?? context.tr('Play sound', '播放')}. ${context.tr('Hold for slow', '長按可放慢')}',
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Speech.speak(text, reading: reading),
          onLongPress: () => Speech.speak(text, reading: reading, slow: true),
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(Icons.volume_up_rounded, color: foreground, size: size * 0.5),
          ),
        ),
      ),
    );
  }
}

/// A Mergelore button plate: coloured face, gold rim and a darker edge below.
class GamePlate extends StatelessWidget {
  const GamePlate({
    super.key,
    required this.child,
    required this.onTap,
    this.color,
    this.rim,
    this.shadow,
    this.radius = 16,
    this.depth = 4,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// Defaults to the bronze plate of the current theme.
  final Color? color;
  final Color? rim;
  final Color? shadow;
  final double radius;

  /// Height of the darker edge under the plate.
  final double depth;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final r = BorderRadius.circular(radius);
    return Container(
      margin: EdgeInsets.only(bottom: depth),
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: depth == 0 ? null : [BoxShadow(color: shadow ?? c.plateShadow, offset: Offset(0, depth))],
      ),
      child: Material(
        color: color ?? c.plate,
        shape: RoundedRectangleBorder(borderRadius: r, side: BorderSide(color: rim ?? c.plateRim, width: 2)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: child),
      ),
    );
  }
}

/// A wide text button on a [GamePlate]. Red is the main action of a screen.
class PlateButton extends StatelessWidget {
  const PlateButton({super.key, required this.label, required this.onTap, this.main = true, this.height = 52});

  final String label;
  final VoidCallback? onTap;
  final bool main;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GamePlate(
        onTap: onTap,
        color: main ? Plate.red : null,
        rim: main ? context.c.rim : null,
        shadow: main ? Plate.redShadow : null,
        child: Container(
          constraints: BoxConstraints(minHeight: height),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Plate.cream),
          ),
        ),
      ),
    );
  }
}

/// Small bronze square with an icon, for Back and Settings.
class PlateIcon extends StatelessWidget {
  const PlateIcon({super.key, required this.icon, required this.label, required this.onTap, this.iconSize = 24});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GamePlate(
        radius: 12,
        depth: 0,
        onTap: onTap,
        child: SizedBox(width: 44, height: 44, child: Icon(icon, color: Plate.cream, size: iconSize)),
      ),
    );
  }
}

/// The square back button used at the top of inner screens.
class BackSquare extends StatelessWidget {
  const BackSquare({super.key});

  @override
  Widget build(BuildContext context) {
    return PlateIcon(
      icon: Icons.chevron_left_rounded,
      iconSize: 28,
      label: context.tr('Back', '返回'),
      onTap: () => Navigator.of(context).maybePop(),
    );
  }
}

/// Framed panel. [bright] uses the gold rim, for the main panel of a screen.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.bright = false});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool bright;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Material(
      color: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: bright ? c.rim : c.line, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Small square of parchment with a kana or kanji on it.
class GlyphTile extends StatelessWidget {
  const GlyphTile(this.glyph, {super.key, this.dim = false});

  final String glyph;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: dim ? 0.55 : 1,
      child: Container(
        width: 46,
        height: 46,
        padding: const EdgeInsets.all(4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Parchment.paper,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: context.c.plateRim, width: 2),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(glyph,
              style: TextStyle(
                  fontFamily: kanaFont, fontSize: glyph.length > 1 ? 18 : 25, height: 1.15, color: Parchment.ink)),
        ),
      ),
    );
  }
}

/// Small gold section heading like "APPEARANCE".
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
            fontSize: context.isZh ? 14 : 12, fontWeight: FontWeight.w700, letterSpacing: 1.5, color: context.c.gold),
      ),
    );
  }
}
