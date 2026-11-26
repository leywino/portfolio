import 'dart:async';
import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/data/project_repository.dart';
import 'package:personal_portfolio/ui/widgets/project_item.dart';
import 'package:stacked/stacked.dart';

class ProjectsViewModel extends BaseViewModel {
  final ProjectRepository _repository = ProjectRepository();

  ScrollController? scrollController;
  bool _isDisposed = false;

  List<ProjectItemData> _projects = const [];
  List<ProjectItemData> get projects => _projects;

  bool _isBusy = false;
  @override
  bool get isBusy => _isBusy;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void init() {
    print("projectsviewmodel init");
    _isDisposed = false;
    scrollController = ScrollController();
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
    scrollController?.dispose();
    _isDisposed = true;
    print("projectsviewmodel disposed");
    super.dispose();
  }
}
