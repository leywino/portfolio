import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/views/home/sections/about_me_section.dart';
import 'package:personal_portfolio/ui/views/home/sections/footer_section.dart';
import 'package:personal_portfolio/ui/views/home/sections/intro_section.dart';

import 'home_viewmodel.dart';

class HomeViewTablet extends StatelessWidget {
  const HomeViewTablet({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: <Widget>[
        IntroSection(viewModel: viewModel),
        const AboutMeSection(),
        FooterSection(
          viewModel: viewModel,
        ),
      ]
          .addColumn(mainAxisAlignment: MainAxisAlignment.center)
          .addSizedBox(width: context.screenWidth)
          .addScrollView(
              physics: const ClampingScrollPhysics(),
              controller: viewModel.scrollController),
    );
  }
}
