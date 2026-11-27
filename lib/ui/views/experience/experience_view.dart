import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/wrapper.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:stacked/stacked.dart';

import 'experience_view.desktop.dart';
import 'experience_view.tablet.dart';
import 'experience_view.mobile.dart';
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
      page: ScreenTypeLayout.builder(
        mobile: (_) => const ExperienceViewMobile(),
        tablet: (_) => const ExperienceViewTablet(),
        desktop: (_) => const ExperienceViewDesktop(),
      ),
    );
  }

  @override
  ExperienceViewModel viewModelBuilder(BuildContext context) =>
      ExperienceViewModel();
}
