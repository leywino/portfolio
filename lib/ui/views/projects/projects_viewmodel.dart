import 'dart:async';
import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/data/project_repository.dart';
import 'package:personal_portfolio/ui/widgets/project_item.dart';
import 'package:stacked/stacked.dart';

class ProjectsViewModel extends BaseViewModel {
  ProjectsViewModel({ProjectRepository? repository})
      : _repository = repository ?? ProjectRepository();

  final ProjectRepository _repository;

  ScrollController? _scrollController;
  ScrollController? get scrollController => _scrollController;

  bool _isDisposed = false;
  bool _isInitialized = false;

  List<ProjectItemData> _projects = const [];
  List<ProjectItemData> get projects => _projects;

  bool _isBusy = false;
  @override
  bool get isBusy => _isBusy;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Creates the scroll controller and loads the projects once. Safe to call
  /// multiple times.
  void init() {
    if (_isInitialized || _isDisposed) return;
    _isInitialized = true;
    _scrollController = ScrollController();
    unawaited(loadProjects());
  }

  Future<void> loadProjects() async {
    if (_isDisposed) return;

    _isBusy = true;
    notifyListeners();

    try {
      final List<ProjectItemData> projects = await _repository.fetchProjects();
      if (_isDisposed) return;
      _projects = projects;
      _errorMessage = null;
    } catch (e, st) {
      log(
        'ProjectsViewModel: failed to load projects',
        name: 'ProjectsViewModel',
        error: e,
        stackTrace: st,
      );
      _errorMessage = e.toString();
    } finally {
      if (!_isDisposed) {
        _isBusy = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _scrollController?.dispose();
    _scrollController = null;
    super.dispose();
  }
}
