import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/coming_soon.dart';
import 'package:stacked/stacked.dart';

import 'experience_viewmodel.dart';

class ExperienceViewDesktop extends ViewModelWidget<ExperienceViewModel> {
  const ExperienceViewDesktop({super.key});

  @override
  Widget build(BuildContext context, ExperienceViewModel viewModel) {
    return const ComingSoon();
  }
}
