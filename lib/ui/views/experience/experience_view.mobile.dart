import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/experience/widgets/experience_content.dart';
import 'package:stacked/stacked.dart';

import 'experience_viewmodel.dart';

class ExperienceViewMobile extends ViewModelWidget<ExperienceViewModel> {
  const ExperienceViewMobile({super.key});

  @override
  Widget build(BuildContext context, ExperienceViewModel viewModel) {
    return ExperienceContent(
      experiences: viewModel.experiences,
      horizontalPadding: screenWidth(context) * 0.05,
      topPadding: s120,
    );
  }
}
