import 'dart:async';
import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/data/project_repository.dart';
import 'package:personal_portfolio/ui/widgets/project_item.dart';
import 'package:stacked/stacked.dart';

class HomeViewModel extends BaseViewModel {
  HomeViewModel({ProjectRepository? projectRepository})
      : _projectRepository = projectRepository ?? ProjectRepository();

  final ProjectRepository _projectRepository;

  /// Anchor for the hero's "Know more" action. Owned once by the home page so
  /// scrolling targets real rendered geometry.
  final GlobalKey aboutSectionKey = GlobalKey();

  ScrollController? _scrollController;
  ScrollController? get scrollController => _scrollController;

  List<ProjectItemData> _featuredProjects = const <ProjectItemData>[];
  List<ProjectItemData> get featuredProjects => _featuredProjects;

  bool _isLoadingFeatured = false;
  bool get isLoadingFeatured => _isLoadingFeatured;

  bool _isDisposed = false;
  bool _isInitialized = false;
  bool _featuredLoaded = false;

  /// Creates the scroll controller and loads the curated work once. Safe to
  /// call multiple times.
  void init() {
    if (_isDisposed || _isInitialized) return;
    _isInitialized = true;
    _scrollController = ScrollController();
    unawaited(loadFeaturedProjects());
  }

  /// Loads the same project source used by the Projects page. The home page
  /// only keeps a curated slice; it never duplicates project content.
  Future<void> loadFeaturedProjects() async {
    if (_isDisposed || _featuredLoaded) return;
    _featuredLoaded = true;
    _isLoadingFeatured = true;
    notifyListeners();

    try {
      final List<ProjectItemData> projects =
          await _projectRepository.fetchProjects();
      if (_isDisposed) return;
      _featuredProjects = List<ProjectItemData>.unmodifiable(projects.take(3));
    } catch (e, st) {
      log(
        'HomeViewModel: failed to load featured projects',
        name: 'HomeViewModel',
        error: e,
        stackTrace: st,
      );
      _featuredProjects = const <ProjectItemData>[];
    } finally {
      if (!_isDisposed) {
        _isLoadingFeatured = false;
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
    log("homeviewmodel disposed");
    super.dispose();
  }
}
