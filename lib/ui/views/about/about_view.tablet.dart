import 'package:flutter/material.dart';
import 'package:personal_portfolio/ui/views/coming_soon.dart';
import 'package:stacked/stacked.dart';

import 'about_viewmodel.dart';

class AboutViewTablet extends ViewModelWidget<AboutViewModel> {
  const AboutViewTablet({super.key});

  @override
  Widget build(BuildContext context, AboutViewModel viewModel) {
    return const ComingSoon();
  }
}
