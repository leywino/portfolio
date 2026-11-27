import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/wrapper.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:stacked/stacked.dart';

import 'unknown_view.desktop.dart';
import 'unknown_view.tablet.dart';
import 'unknown_view.mobile.dart';
import 'unknown_viewmodel.dart';

class UnknownView extends StackedView<UnknownViewModel> {
  const UnknownView({super.key});

  @override
  Widget builder(
    BuildContext context,
    UnknownViewModel viewModel,
    Widget? child,
  ) {
    return Wrapper(
      page: ScreenTypeLayout.builder(
        mobile: (_) => const UnknownViewMobile(),
        tablet: (_) => const UnknownViewTablet(),
        desktop: (_) => const UnknownViewDesktop(),
      ),
    );
  }

  @override
  UnknownViewModel viewModelBuilder(BuildContext context) => UnknownViewModel();
}
