import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/about/widgets/about_content.dart';
import 'package:stacked/stacked.dart';

import 'about_viewmodel.dart';

class AboutViewDesktop extends ViewModelWidget<AboutViewModel> {
  const AboutViewDesktop({super.key});

  @override
  Widget build(BuildContext context, AboutViewModel viewModel) {
    return const AboutContent(
      horizontalPadding: s32,
      topPadding: s120,
    );
  }
}
