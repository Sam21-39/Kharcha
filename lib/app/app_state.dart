import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Flags the router redirects on. Changing either refreshes the router.
@lazySingleton
class AppState extends ChangeNotifier {
  bool _onboarded = true;
  bool _locked = false;

  /// Whether first-run setup is finished.
  bool get onboarded => _onboarded;

  /// Whether the Face ID lock is showing.
  bool get locked => _locked;

  /// Sets [onboarded] and refreshes the router.
  set onboarded(bool value) {
    if (value == _onboarded) return;
    _onboarded = value;
    notifyListeners();
  }

  /// Sets [locked] and refreshes the router.
  set locked(bool value) {
    if (value == _locked) return;
    _locked = value;
    notifyListeners();
  }
}
