import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'experience_viewmodel.dart';

class ExperienceViewTablet extends ViewModelWidget<ExperienceViewModel> {
  const ExperienceViewTablet({super.key});

  @override
  Widget build(BuildContext context, ExperienceViewModel viewModel) {
    return const Scaffold(
      body: Center(
        child: Text('ExperienceViewTablet'),
      ),
    );
  }
}
