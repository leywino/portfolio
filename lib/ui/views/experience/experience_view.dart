import 'package:flutter/material.dart';
import 'package:personal_portfolio/ui/views/coming_soon.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:stacked/stacked.dart';

// import 'experience_view.desktop.dart';
// import 'experience_view.tablet.dart';
// import 'experience_view.mobile.dart';
import 'experience_viewmodel.dart';

class ExperienceView extends StackedView<ExperienceViewModel> {
  const ExperienceView({super.key});

  @override
  Widget builder(
    BuildContext context,
    ExperienceViewModel viewModel,
    Widget? child,
  ) {
    return ScreenTypeLayout.builder(
      // mobile: (_) => const ExperienceViewMobile(),
      // tablet: (_) => const ExperienceViewTablet(),
      // desktop: (_) => const ExperienceViewDesktop(),
      mobile: (_) => const ComingSoon(),
      tablet: (_) => const ComingSoon(),
      desktop: (_) => const ComingSoon(),
    );
  }

  @override
  ExperienceViewModel viewModelBuilder(BuildContext context) => ExperienceViewModel();
}
