import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_portfolio/model/experience_model.dart';
import 'package:personal_portfolio/ui/common/constant_strings.dart';
import 'package:personal_portfolio/ui/views/experience/experience_viewmodel.dart';

import '../helpers/experience_fixtures.dart';

void main() {
  group('ExperienceViewModel', () {
    test('init loads the experience timeline once', () async {
      final Completer<List<ExperienceEntry>> completer =
          Completer<List<ExperienceEntry>>();
      final StubExperienceRepository repository =
          StubExperienceRepository(() => completer.future);
      final ExperienceViewModel viewModel =
          ExperienceViewModel(repository: repository);

      viewModel.init();
      viewModel.init();

      expect(viewModel.isBusy, isTrue);
      expect(repository.fetchCount, 1);

      completer.complete(<ExperienceEntry>[buildExperienceEntry()]);
      await pumpEventQueue();

      expect(viewModel.isBusy, isFalse);
      expect(viewModel.experiences, hasLength(1));
      expect(viewModel.experiences.single.role, 'Test Role');
      expect(viewModel.errorMessage, isNull);
      expect(repository.fetchCount, 1);

      viewModel.dispose();
    });

    test('loadExperiences toggles isBusy and stores the entries', () async {
      final Completer<List<ExperienceEntry>> completer =
          Completer<List<ExperienceEntry>>();
      final ExperienceViewModel viewModel = ExperienceViewModel(
        repository: StubExperienceRepository(() => completer.future),
      );

      expect(viewModel.isBusy, isFalse);

      final Future<void> loading = viewModel.loadExperiences();
      expect(viewModel.isBusy, isTrue);

      completer.complete(<ExperienceEntry>[
        buildExperienceEntry(role: 'First'),
        buildExperienceEntry(role: 'Second'),
      ]);
      await loading;

      expect(viewModel.isBusy, isFalse);
      expect(
        viewModel.experiences.map((ExperienceEntry e) => e.role),
        <String>['First', 'Second'],
      );

      viewModel.dispose();
    });

    test('sets errorMessage when the repository throws', () async {
      final ExperienceViewModel viewModel = ExperienceViewModel(
        repository: StubExperienceRepository(
          () async => throw StateError('boom'),
        ),
      );

      await viewModel.loadExperiences();

      expect(viewModel.isBusy, isFalse);
      expect(viewModel.experiences, isEmpty);
      expect(viewModel.errorMessage, ksExperienceErrorBody);

      viewModel.dispose();
    });

    test('clears a previous error after a successful reload', () async {
      bool shouldFail = true;
      final ExperienceViewModel viewModel = ExperienceViewModel(
        repository: StubExperienceRepository(() async {
          if (shouldFail) throw StateError('temporary failure');
          return <ExperienceEntry>[buildExperienceEntry()];
        }),
      );

      await viewModel.loadExperiences();
      expect(viewModel.errorMessage, ksExperienceErrorBody);

      shouldFail = false;
      await viewModel.loadExperiences();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.experiences, hasLength(1));

      viewModel.dispose();
    });

    test('dispose is safe and loads after disposal are no-ops', () async {
      final ExperienceViewModel viewModel = ExperienceViewModel(
        repository: StubExperienceRepository(
          () async => <ExperienceEntry>[buildExperienceEntry()],
        ),
      );

      viewModel.init();
      await pumpEventQueue();
      expect(viewModel.isBusy, isFalse);

      viewModel.dispose();
      expect(viewModel.dispose, returnsNormally);

      await viewModel.loadExperiences();
      expect(viewModel.isBusy, isFalse);
    });

    test('disposing during an in-flight load does not notify listeners',
        () async {
      final Completer<List<ExperienceEntry>> completer =
          Completer<List<ExperienceEntry>>();
      final ExperienceViewModel viewModel = ExperienceViewModel(
        repository: StubExperienceRepository(() => completer.future),
      );

      final Future<void> loading = viewModel.loadExperiences();
      viewModel.dispose();
      completer.complete(<ExperienceEntry>[buildExperienceEntry()]);

      await expectLater(loading, completes);
      expect(viewModel.experiences, isEmpty);
    });
  });
}
