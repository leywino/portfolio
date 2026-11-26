import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/home/sections/about_me_section.dart';
import 'package:personal_portfolio/ui/views/home/sections/footer_section.dart';
import 'package:personal_portfolio/ui/views/home/sections/intro_section.dart';

import 'home_viewmodel.dart';

class HomeViewDesktop extends StatelessWidget {
  const HomeViewDesktop({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: <Widget>[
        IntroSection(viewModel: viewModel),
        Divider(
          color: kBorder,
          height: 1,
        ),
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
