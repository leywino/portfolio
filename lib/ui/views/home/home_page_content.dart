import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/home/home_viewmodel.dart';
import 'package:personal_portfolio/ui/views/home/sections/about_me_section.dart';
import 'package:personal_portfolio/ui/views/home/sections/featured_work_section.dart';
import 'package:personal_portfolio/ui/views/home/sections/footer_section.dart';
import 'package:personal_portfolio/ui/views/home/sections/intro_section.dart';

/// Shared home composition for every breakpoint.
///
/// Section internals adapt to width themselves; duplicating the page order per
/// device previously let the variants drift apart.
class HomePageContent extends StatelessWidget {
  const HomePageContent({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        controller: viewModel.scrollController,
        physics: const ClampingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            IntroSection(viewModel: viewModel),
            FeaturedWorkSection(viewModel: viewModel),
            const AboutMeSection(),
            FooterSection(viewModel: viewModel),
          ],
        ),
      ),
    );
  }
}
