import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/about/widgets/about_content.dart';
import 'package:personal_portfolio/ui/views/wrapper.dart';

/// The about page is static content, so it needs no view model: the shared
/// [Wrapper] provides the chrome and renders the shared [AboutContent].
class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrapper(page: AboutContent());
  }
}
