import 'dart:async';

import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

/// Result of the M0 tab bar spike (docs/plans/kharcha-v1/spike-tab-bar.md).
/// When false, the `KGlass` dock and buttons are used on every platform.
const bool kNativeGlassEnabled = false;

/// Channel for the Reduce Transparency flag: the one iOS accessibility flag
/// Flutter does not expose, registered by `AppDelegate.swift`.
const kA11yChannel = MethodChannel('kharcha/a11y');

/// True when the native iOS 26+ glass widgets should be used.
bool useNativeGlass(BuildContext context) =>
    kNativeGlassEnabled &&
    PlatformInfo.isIOS26OrHigher() &&
    !reduceTransparencyOf(context);

/// Whether the user turned on Reduce Transparency. Needs a
/// [ReduceTransparencyScope] above [context]; false without one.
bool reduceTransparencyOf(BuildContext context) =>
    context
        .dependOnInheritedWidgetOfExactType<_ReduceTransparency>()
        ?.enabled ??
    false;

/// Reads `UIAccessibility.isReduceTransparencyEnabled` over [kA11yChannel] and
/// follows changes. Off where the channel does not exist (tests, other
/// platforms).
class ReduceTransparencyScope extends StatefulWidget {
  /// Creates the scope around [child].
  const new({required this.child, super.key});

  /// The app below.
  final Widget child;

  @override
  State<ReduceTransparencyScope> createState() =>
      _ReduceTransparencyScopeState();
}

class _ReduceTransparencyScopeState extends State<ReduceTransparencyScope> {
  bool _enabled = false;

  @override
  void initState() {
    super.initState();
    kA11yChannel.setMethodCallHandler((call) async {
      if (call.method == 'reduceTransparencyChanged') {
        _set(call.arguments as bool? ?? false);
      }
    });
    unawaited(_read());
  }

  Future<void> _read() async {
    try {
      _set(
        await kA11yChannel.invokeMethod<bool>('reduceTransparency') ?? false,
      );
    } on MissingPluginException {
      // No native side here; keep the default (glass on).
    } on PlatformException {
      // Native side failed; keep the default (glass on).
    }
  }

  void _set(bool value) {
    if (mounted && value != _enabled) setState(() => _enabled = value);
  }

  @override
  void dispose() {
    kA11yChannel.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _ReduceTransparency(enabled: _enabled, child: widget.child);
}

class _ReduceTransparency extends InheritedWidget {
  const new({required this.enabled, required super.child});

  final bool enabled;

  @override
  bool updateShouldNotify(_ReduceTransparency old) => enabled != old.enabled;
}
