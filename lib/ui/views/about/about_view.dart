import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:personal_portfolio/ui/views/wrapper.dart';

import 'about_view.desktop.dart';
import 'about_view.mobile.dart';
import 'about_view.tablet.dart';

/// The about page is static content, so it needs no view model: the shared
/// [Wrapper] provides the chrome and each layout renders the same [AboutContent].
class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrapper(
      page: ScreenTypeLayout.builder(
        mobile: (_) => const AboutViewMobile(),
        tablet: (_) => const AboutViewTablet(),
        desktop: (_) => const AboutViewDesktop(),
      ),
    );
  }
}
