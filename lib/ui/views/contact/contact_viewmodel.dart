import 'dart:async';

import 'package:flutter/services.dart';
import 'package:stacked/stacked.dart';

class ContactViewModel extends BaseViewModel {
  String? _copiedValue;
  Timer? _resetTimer;

  /// The value most recently copied, used to show brief "copied" feedback.
  String? get copiedValue => _copiedValue;

  bool isCopied(String value) => _copiedValue == value;

  /// Copies [value] to the clipboard and exposes it as [copiedValue] for a
  /// short feedback window. Returns whether the copy succeeded.
  Future<bool> copyToClipboard(String value) async {
    try {
      await Clipboard.setData(ClipboardData(text: value));
    } catch (_) {
      return false;
    }

    _copiedValue = value;
    notifyListeners();

    _resetTimer?.cancel();
    _resetTimer = Timer(const Duration(seconds: 2), () {
      if (_copiedValue != value) return;
      _copiedValue = null;
      notifyListeners();
    });

    return true;
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }
}
