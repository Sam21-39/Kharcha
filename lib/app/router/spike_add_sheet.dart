import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/tokens.g.dart';

// ponytail: spike harness, delete in M1-T11 when the real add sheet lands.
/// Stand-in for the M1 add sheet. Also the M0 tab bar spike harness: the
/// buttons show an alert and a toast so a device check can see whether they
/// draw above the tab bar (docs/plans/kharcha-v1/spike-tab-bar.md, check 5).
class SpikeAddSheet extends StatelessWidget {
  /// Creates the sheet.
  const new({super.key});

  void _toast(BuildContext context) {
    final overlay = Overlay.of(context, rootOverlay: true);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Positioned(
        left: KSpace.s4,
        right: KSpace.s4,
        bottom: MediaQuery.paddingOf(context).bottom + KSize.tabbar + KSpace.s8,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: CupertinoDynamicColor.resolve(
              KColors.inverseSurface,
              context,
            ),
            borderRadius: BorderRadius.circular(KRadius.pill),
            boxShadow: [KShadows.toast.of(context)],
          ),
          child: Padding(
            padding: const EdgeInsets.all(KSpace.s4),
            child: Text(
              'Saved ₹1,450 to Groceries',
              textAlign: TextAlign.center,
              style: KText.subhead.copyWith(
                color: CupertinoDynamicColor.resolve(
                  KColors.inverseInk,
                  context,
                ),
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(entry);
    Future<void>.delayed(const Duration(seconds: 4), entry.remove);
  }

  Future<void> _alert(BuildContext context) => showCupertinoDialog<void>(
    context: context,
    builder: (context) => CupertinoAlertDialog(
      title: const Text('Spike alert'),
      content: const Text('Should draw above the tab bar.'),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoDynamicColor.resolve(KColors.surface, context),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(KSpace.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KSpace.s3,
            children: [
              CupertinoButton.filled(
                onPressed: () => _alert(context),
                child: const Text('Show alert'),
              ),
              CupertinoButton.filled(
                onPressed: () => _toast(context),
                child: const Text('Show toast'),
              ),
              CupertinoButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
