import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';

const double _glyphCircle = 24;
const double _glyph = 16;

/// Draws the cubit's toast over [child], above the tab bar and above sheets.
class KToastHost extends StatelessWidget {
  /// Creates the host. [toasts] is provided explicitly: the host sits above
  /// the router, where no `BlocProvider` of the app is in scope.
  const new({required this.toasts, required this.child, super.key});

  /// Source of the toast.
  final ToastCubit toasts;

  /// The app below.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final dock = (media.padding.bottom > 0 ? media.padding.bottom : KSpace.s4);
    return Stack(
      children: [
        child,
        Positioned(
          left: KSpace.s4,
          right: KSpace.s4,
          bottom: dock + KSize.tabbar + KSpace.s6,
          child: BlocBuilder<ToastCubit, Toast?>(
            bloc: toasts,
            builder: (context, toast) => AnimatedSwitcher(
              duration: media.disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              child: toast == null
                  ? const SizedBox.shrink()
                  : _ToastPill(
                      key: ObjectKey(toast),
                      toast: toast,
                      onAction: toasts.runAction,
                      onShown: () => toasts.hold(toast),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ToastPill extends StatefulWidget {
  const new({
    required this.toast,
    required this.onAction,
    required this.onShown,
    super.key,
  });

  final Toast toast;
  final VoidCallback onAction;

  /// Called once the toast is up and a screen reader is on.
  final VoidCallback onShown;

  @override
  State<_ToastPill> createState() => _ToastPillState();
}

class _ToastPillState extends State<_ToastPill> {
  @override
  void initState() {
    super.initState();
    // Tell VoiceOver; the toast is gone before a user could swipe to it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // VoiceOver users need longer than the normal 4 to 6 seconds.
      if (MediaQuery.of(context).accessibleNavigation) widget.onShown();
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          widget.toast.message,
          Directionality.of(context),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final toast = widget.toast;
    final (glyph, fill) = switch (toast.kind) {
      ToastKind.done => (KIcons.check, KColors.positive),
      ToastKind.info => (KIcons.arrowPath, KColors.accent),
      ToastKind.failed => (KIcons.xMark, KColors.negative),
    };
    final ink = KColors.inverseInk.resolveFrom(context);
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: KColors.inverseSurface.resolveFrom(context),
          borderRadius: BorderRadius.circular(KRadius.pill),
          boxShadow: [KShadows.toast.of(context)],
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            KSpace.s4,
            KSpace.s3,
            toast.actionLabel == null ? KSpace.s4 : KSpace.s3,
            KSpace.s3,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: KSpace.s3,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: fill.resolveFrom(context),
                ),
                child: SizedBox.square(
                  dimension: _glyphCircle,
                  child: Center(
                    child: KIcon(glyph, size: _glyph, color: KColors.onAccent),
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  toast.message,
                  style: KText.subhead.copyWith(
                    fontWeight: FontWeight.w500,
                    color: ink,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
              if (toast.actionLabel != null)
                CupertinoButton(
                  onPressed: widget.onAction,
                  padding: const EdgeInsets.symmetric(horizontal: KSpace.s1),
                  minimumSize: const Size(KSize.tap, KSize.tap),
                  child: Text(
                    toast.actionLabel!,
                    style: KText.subhead.copyWith(
                      fontWeight: FontWeight.w600,
                      color: ink,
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
