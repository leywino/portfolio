import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/experience/widgets/experience_content.dart';
import 'package:stacked/stacked.dart';

import 'experience_viewmodel.dart';

class ExperienceViewTablet extends ViewModelWidget<ExperienceViewModel> {
  const ExperienceViewTablet({super.key});

  @override
  Widget build(BuildContext context, ExperienceViewModel viewModel) {
    return ExperienceContent(
      experiences: viewModel.experiences,
      isBusy: viewModel.isBusy,
      errorMessage: viewModel.errorMessage,
      onRetry: viewModel.loadExperiences,
    );
  }
}
