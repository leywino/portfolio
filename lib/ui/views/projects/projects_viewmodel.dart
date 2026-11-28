import 'dart:async';
import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/data/asset_json_repository.dart';
import 'package:personal_portfolio/data/project_repository.dart';
import 'package:personal_portfolio/model/project_item_data.dart';
import 'package:personal_portfolio/ui/common/constant_strings.dart';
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

  /// Project categories actually present in the loaded data, sorted. Recomputed
  /// only when the source list changes, never during [build].
  List<String> _categories = const <String>[];
  List<String> get categories => _categories;

  /// `null` means "All".
  String? _selectedCategory;
  String? get selectedCategory => _selectedCategory;

  List<ProjectItemData> _visibleProjects = const <ProjectItemData>[];

  /// The filtered list, cached so cards are not re-filtered on every rebuild.
  List<ProjectItemData> get visibleProjects => _visibleProjects;

  bool _isBusy = false;
  @override
  bool get isBusy => _isBusy;

  String? _errorMessage;

  /// Visitor-facing copy for a failed load. Internal failure details are logged
  /// instead of shown; a valid empty file is a separate state handled by the
  /// view through [projects].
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
      _rebuildFacets();
    } catch (e, st) {
      log(
        'ProjectsViewModel: failed to load projects',
        name: 'ProjectsViewModel',
        error: e,
        stackTrace: st,
      );
      _projects = const <ProjectItemData>[];
      _visibleProjects = const <ProjectItemData>[];
      _errorMessage = e is ContentLoadException
          ? ksProjectsErrorBody
          : ksProjectsErrorFallbackBody;
    } finally {
      if (!_isDisposed) {
        _isBusy = false;
        notifyListeners();
      }
    }
  }

  /// Selects a category, or `null` for "All". A no-op when unchanged so taps do
  /// not rebuild the project grid.
  void selectCategory(String? category) {
    if (_selectedCategory == category) return;
    if (category != null && !_categories.contains(category)) return;
    _selectedCategory = category;
    _applyFilter();
    notifyListeners();
  }

  void _rebuildFacets() {
    final Set<String> categories = <String>{};
    for (final ProjectItemData project in _projects) {
      final String label = _facetOf(project);
      if (label.isNotEmpty) categories.add(label);
    }
    _categories = categories.toList(growable: false)..sort();
    if (_selectedCategory != null && !_categories.contains(_selectedCategory)) {
      _selectedCategory = null;
    }
    _applyFilter();
  }

  void _applyFilter() {
    final String? selected = _selectedCategory;
    _visibleProjects = selected == null
        ? List<ProjectItemData>.unmodifiable(_projects)
        : List<ProjectItemData>.unmodifiable(
            _projects.where(
                (ProjectItemData project) => _facetOf(project) == selected),
          );
  }

  static String _facetOf(ProjectItemData project) =>
      project.category.isNotEmpty ? project.category : project.platform;

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _scrollController?.dispose();
    _scrollController = null;
    super.dispose();
  }
}
