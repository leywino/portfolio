import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'experience_viewmodel.dart';

class ExperienceViewMobile extends ViewModelWidget<ExperienceViewModel> {
  const ExperienceViewMobile({super.key});

  @override
  Widget build(BuildContext context, ExperienceViewModel viewModel) {
    return const Scaffold(
      body: Center(
        child: Text('ExperienceViewMobile'),
      ),
    );
  }
}
