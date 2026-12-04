import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../app/clipboard_controller.dart';
import '../widgets/brand_mark.dart';
import '../widgets/hud_panel.dart';

/// First-run gate: the GPLv3 text must be shown before the user can continue.
class LicenseOnboarding extends StatefulWidget {
  const LicenseOnboarding({super.key});

  @override
  State<LicenseOnboarding> createState() => _LicenseOnboardingState();
}

class _LicenseOnboardingState extends State<LicenseOnboarding> {
  final _scroll = ScrollController();
  String? _licenseText;
  String? _loadError;
  bool _readAndAccept = false;
  bool _accepting = false;

  @override
  void initState() {
    super.initState();
    _loadLicense();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadLicense() async {
    try {
      final text = await rootBundle.loadString('LICENSE');
      if (!mounted) return;
      setState(() => _licenseText = text);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error.toString());
    }
  }

  Future<void> _accept() async {
    if (!_readAndAccept || _accepting) return;
    setState(() => _accepting = true);
    await context.read<ClipboardController>().acceptLicense();
    if (mounted) setState(() => _accepting = false);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ClipboardController>();
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final fill = CupertinoColors.tertiarySystemFill.resolveFrom(context);
    final border = CupertinoColors.separator.resolveFrom(context);
    final warning = CupertinoColors.systemOrange.resolveFrom(context);

    return HudPanel(
      padding: const EdgeInsets.fromLTRB(24, HudPanel.titleBarHeight, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'LICENSE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.0,
              color: primary,
            ),
          ),
          const SizedBox(height: 12),
          const BrandMark(size: 48),
          const SizedBox(height: 12),
          Text(
            'GNU GPLv3',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.6,
              color: label,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ContextClip is free software. Read the license below, then '
            'accept to continue. You can use and share it; if you distribute '
            'a modified build, you must keep it under GPLv3 and provide source.',
            style: TextStyle(
              fontSize: 14,
              color: secondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: border, width: 0.5),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                child: _licenseBody(label, warning),
              ),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => setState(() => _readAndAccept = !_readAndAccept),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _readAndAccept
                      ? CupertinoIcons.checkmark_square_fill
                      : CupertinoIcons.square,
                  size: 18,
                  color: _readAndAccept ? primary : secondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'I have read the GNU General Public License v3 and accept these terms.',
                    style: TextStyle(fontSize: 13, height: 1.35, color: label),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              CupertinoButton.filled(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                onPressed: _readAndAccept && !_accepting ? _accept : null,
                child: Text(_accepting ? 'Saving…' : 'Accept and continue'),
              ),
              const SizedBox(width: 12),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                onPressed: controller.hidePalette,
                child: Text(
                  'Decline',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: secondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _licenseBody(Color label, Color warning) {
    if (_loadError != null) {
      return Center(
        child: Text(
          'Could not load LICENSE.\n$_loadError',
          style: TextStyle(fontSize: 13, color: warning),
        ),
      );
    }
    if (_licenseText == null) {
      return const Center(child: CupertinoActivityIndicator());
    }
    return CupertinoScrollbar(
      controller: _scroll,
      child: SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.only(right: 8),
        child: Text(
          _licenseText!,
          style: TextStyle(
            fontSize: 11,
            fontFamily: 'Menlo',
            color: label,
            height: 1.45,
          ),
        ),
      ),
    );
  }
}
