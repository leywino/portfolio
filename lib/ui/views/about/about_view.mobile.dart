import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/about/widgets/about_content.dart';
import 'package:stacked/stacked.dart';

import 'about_viewmodel.dart';

class AboutViewMobile extends ViewModelWidget<AboutViewModel> {
  const AboutViewMobile({super.key});

  @override
  Widget build(BuildContext context, AboutViewModel viewModel) {
    return const AboutContent();
  }
}
