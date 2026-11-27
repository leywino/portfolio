import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/wrapper.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:stacked/stacked.dart';

import 'about_view.desktop.dart';
import 'about_view.tablet.dart';
import 'about_view.mobile.dart';
import 'about_viewmodel.dart';

class AboutView extends StackedView<AboutViewModel> {
  const AboutView({super.key});

  @override
  Widget builder(
    BuildContext context,
    AboutViewModel viewModel,
    Widget? child,
  ) {
    return Wrapper(
      page: ScreenTypeLayout.builder(
        mobile: (_) => const AboutViewMobile(),
        tablet: (_) => const AboutViewTablet(),
        desktop: (_) => const AboutViewDesktop(),
      ),
    );
  }

  @override
  AboutViewModel viewModelBuilder(BuildContext context) => AboutViewModel();
}
