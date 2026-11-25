import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:stacked/stacked.dart';

class ProjectsViewModel extends BaseViewModel {

  ScrollController? scrollController;
  bool _isDisposed = false;

  void init() {
    log("projectsviewmodel init");
    _isDisposed = false;
    scrollController = ScrollController();
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    scrollController?.dispose();
    _isDisposed = true;
    log("projectsviewmodel disposed");
    super.dispose();
  }
}
