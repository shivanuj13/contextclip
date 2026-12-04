import 'package:cupertino_ui/cupertino_ui.dart';

/// Shared chrome that fills the native window with system background.
class HudPanel extends StatelessWidget {
  const HudPanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  /// Clearance for macOS traffic lights under `fullSizeContentView`.
  static const double trafficLightInset = 78;

  /// Height reserved at the top so traffic lights don't overlap content.
  static const double titleBarHeight = 28;

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: ColoredBox(
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class HudDivider extends StatelessWidget {
  const HudDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: CupertinoColors.separator.resolveFrom(context),
      child: const SizedBox(height: 0.5, width: double.infinity),
    );
  }
}

class HudChip extends StatelessWidget {
  const HudChip({
    super.key,
    required this.label,
    this.tone = HudChipTone.neutral,
  });

  final String label;
  final HudChipTone tone;

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    late Color bg;
    late Color fg;
    switch (tone) {
      case HudChipTone.accent:
        bg = primary.withValues(alpha: 0.12);
        fg = primary;
      case HudChipTone.warning:
        bg = CupertinoColors.systemOrange.resolveFrom(context).withValues(alpha: 0.16);
        fg = CupertinoColors.systemOrange.resolveFrom(context);
      case HudChipTone.success:
        bg = CupertinoColors.systemGreen.resolveFrom(context).withValues(alpha: 0.12);
        fg = CupertinoColors.systemGreen.resolveFrom(context);
      case HudChipTone.neutral:
        bg = CupertinoColors.tertiarySystemFill.resolveFrom(context);
        fg = CupertinoColors.secondaryLabel.resolveFrom(context);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: fg.withValues(alpha: 0.28),
          width: 0.5,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

enum HudChipTone { accent, warning, success, neutral }
