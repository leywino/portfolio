import 'dart:async';
import 'dart:developer';

import 'package:personal_portfolio/data/experience_repository.dart';
import 'package:personal_portfolio/model/experience_model.dart';
import 'package:personal_portfolio/ui/common/constant_strings.dart';
import 'package:stacked/stacked.dart';

class ExperienceViewModel extends BaseViewModel {
  ExperienceViewModel({ExperienceRepository? repository})
      : _repository = repository ?? ExperienceRepository();

  final ExperienceRepository _repository;

  bool _isDisposed = false;
  bool _isInitialized = false;

  List<ExperienceEntry> _experiences = const <ExperienceEntry>[];
  List<ExperienceEntry> get experiences => _experiences;

  bool _isBusy = false;
  @override
  bool get isBusy => _isBusy;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Loads the experience timeline once. Safe to call multiple times.
  void init() {
    if (_isInitialized || _isDisposed) return;
    _isInitialized = true;
    unawaited(loadExperiences());
  }

  Future<void> loadExperiences() async {
    if (_isDisposed) return;

    _isBusy = true;
    notifyListeners();

    try {
      final List<ExperienceEntry> experiences =
          await _repository.fetchExperiences();
      if (_isDisposed) return;
      _experiences = experiences;
      _errorMessage = null;
    } catch (e, st) {
      log(
        'ExperienceViewModel: failed to load experience',
        name: 'ExperienceViewModel',
        error: e,
        stackTrace: st,
      );
      _errorMessage = ksExperienceErrorBody;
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
    super.dispose();
  }
}
