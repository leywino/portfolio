import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/experience/widgets/experience_content.dart';
import 'package:personal_portfolio/ui/views/wrapper.dart';
import 'package:stacked/stacked.dart';

import 'experience_viewmodel.dart';

class ExperienceView extends StackedView<ExperienceViewModel> {
  const ExperienceView({super.key});

  @override
  bool get reactive => true;

  @override
  void onViewModelReady(ExperienceViewModel viewModel) => viewModel.init();

  @override
  Widget builder(
    BuildContext context,
    ExperienceViewModel viewModel,
    Widget? child,
  ) {
    return Wrapper(
      page: ExperienceContent(
        experiences: viewModel.experiences,
        isBusy: viewModel.isBusy,
        errorMessage: viewModel.errorMessage,
        onRetry: viewModel.loadExperiences,
      ),
    );
  }

  @override
  ExperienceViewModel viewModelBuilder(BuildContext context) =>
      ExperienceViewModel();
}
