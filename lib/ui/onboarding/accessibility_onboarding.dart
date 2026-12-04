import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import '../../app/clipboard_controller.dart';
import '../widgets/brand_mark.dart';
import '../widgets/feature_primer.dart';
import '../widgets/hud_panel.dart';

class AccessibilityOnboarding extends StatefulWidget {
  const AccessibilityOnboarding({super.key});

  @override
  State<AccessibilityOnboarding> createState() =>
      _AccessibilityOnboardingState();
}

class _AccessibilityOnboardingState extends State<AccessibilityOnboarding>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  )..forward();

  AppLifecycleListener? _lifecycle;
  String? _statusHint;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        context.read<ClipboardController>().refreshAccessibility();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    _enter.dispose();
    super.dispose();
  }

  Future<void> _recheckPermission() async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _statusHint = null;
    });
    final controller = context.read<ClipboardController>();

    // macOS can lag a beat after the toggle; poll briefly before giving up.
    for (var i = 0; i < 6; i++) {
      await controller.refreshAccessibility();
      if (controller.hasAccessibility) {
        if (mounted) {
          setState(() {
            _checking = false;
            _statusHint = null;
          });
        }
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }

    if (!mounted) return;
    setState(() {
      _checking = false;
      _statusHint =
          'Still not detected — usual after a brew upgrade. '
          'In Accessibility, remove every ContextClip row (−), then add '
          '/Applications/ContextClip.app again, turn it ON, quit from the '
          'menu bar, and reopen.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ClipboardController>();
    final fade = CurvedAnimation(parent: _enter, curve: Curves.easeOutCubic);
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(fade);
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final tertiary = CupertinoColors.tertiaryLabel.resolveFrom(context);
    final fill = CupertinoColors.tertiarySystemFill.resolveFrom(context);
    final border = CupertinoColors.separator.resolveFrom(context);
    final warning = CupertinoColors.systemOrange.resolveFrom(context);

    return HudPanel(
      padding: const EdgeInsets.fromLTRB(24, HudPanel.titleBarHeight, 24, 20),
      child: FadeTransition(
        opacity: fade,
        child: SlideTransition(
          position: slide,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ONE PERMISSION',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.0,
                              color: primary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const BrandMark(size: 56),
                          const SizedBox(height: 12),
                          Text(
                            'ContextClip',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.6,
                              color: label,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'A clipboard desk for developers and agents. '
                            'macOS Accessibility is needed so global shortcuts '
                            'can paste sanitized context into other apps.',
                            style: TextStyle(
                              fontSize: 14,
                              color: secondary,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'WHAT YOU GET',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: tertiary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const FeaturePrimer(),
                          const SizedBox(height: 18),
                          const ShortcutPrimer(),
                          const SizedBox(height: 18),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: fill,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: border, width: 0.5),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    CupertinoIcons.lock_shield,
                                    size: 16,
                                    color: primary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                          Text(
                                            'Enable Accessibility',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: label,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '1. Open Accessibility (button below)\n'
                                            '2. Remove every ContextClip row (−)\n'
                                            '3. Add /Applications/ContextClip.app and turn it ON\n'
                                            '4. Quit from the menu bar, then reopen\n\n'
                                            'macOS forgets this after each Homebrew upgrade.',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontFamily: 'Menlo',
                                              color: secondary,
                                              height: 1.4,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_statusHint != null) ...[
                            const SizedBox(height: 14),
                            Text(
                              _statusHint!,
                              style: TextStyle(
                                fontSize: 13,
                                color: warning,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Row(
                    children: [
                      CupertinoButton.filled(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        onPressed: () async {
                          await controller.requestAccessibility();
                        },
                        child: const Text('Open Accessibility'),
                      ),
                      const SizedBox(width: 12),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        onPressed: _checking ? null : _recheckPermission,
                        child: Text(
                          _checking ? 'Checking…' : 'I’ve Enabled It',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
