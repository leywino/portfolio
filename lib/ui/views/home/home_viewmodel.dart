import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:stacked/stacked.dart';

class HomeViewModel extends BaseViewModel {
  ScrollController? _scrollController;
  ScrollController? get scrollController => _scrollController;

  bool _isDisposed = false;

  /// Creates the scroll controller once. Safe to call multiple times.
  void init() {
    if (_isDisposed || _scrollController != null) return;
    log("homeviewmodel init");
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _scrollController?.dispose();
    _scrollController = null;
    log("homeviewmodel disposed");
    super.dispose();
  }
}
