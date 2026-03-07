import 'package:flutter/services.dart';

class HapticService {
  bool _enabled = true;

  void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  void onTap() {
    if (!_enabled) return;
    HapticFeedback.lightImpact();
  }

  void onCorrect() {
    if (!_enabled) return;
    HapticFeedback.mediumImpact();
  }

  void onWrong() {
    if (!_enabled) return;
    HapticFeedback.heavyImpact();
  }

  void onComplete() {
    if (!_enabled) return;
    HapticFeedback.vibrate();
  }
}
