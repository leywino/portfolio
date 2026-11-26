import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/data/project_repository.dart';
import 'package:personal_portfolio/ui/widgets/project_item.dart';
import 'package:stacked/stacked.dart';

class ProjectsViewModel extends BaseViewModel {
  final ProjectRepository _repository = ProjectRepository();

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
    print("projectsviewmodel init");
    _scrollController = ScrollController();
    unawaited(loadProjects());
  }

  Future<void> loadProjects() async {
    print('loadProjects start, _isDisposed=$_isDisposed');
    if (_isDisposed) return;

    _isBusy = true;
    notifyListeners();

    try {
      final List<ProjectItemData> projects = await _repository.fetchProjects();
      if (_isDisposed) return;
      _projects = projects;
      _errorMessage = null;
      print('loadProjects got ${_projects.length} projects');
    } catch (e, st) {
      print('loadProjects error: $e');
      print('projectsviewmodel loadProjects failed: $e\n$st');
      _errorMessage = e.toString();
    } finally {
      if (!_isDisposed) {
        _isBusy = false;
        print('loadProjects done, isBusy=$_isBusy, error=$_errorMessage');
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
    print("projectsviewmodel disposed");
    super.dispose();
  }
}
