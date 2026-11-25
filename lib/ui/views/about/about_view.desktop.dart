import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/coming_soon.dart';
import 'package:stacked/stacked.dart';

import 'about_viewmodel.dart';

class AboutViewDesktop extends ViewModelWidget<AboutViewModel> {
  const AboutViewDesktop({super.key});

  @override
  Widget build(BuildContext context, AboutViewModel viewModel) {
    return const ComingSoon();
  }
}
