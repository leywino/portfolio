import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/unknown/widgets/unknown_content.dart';
import 'package:stacked/stacked.dart';

import 'unknown_viewmodel.dart';

class UnknownViewDesktop extends ViewModelWidget<UnknownViewModel> {
  const UnknownViewDesktop({super.key});

  @override
  Widget build(BuildContext context, UnknownViewModel viewModel) {
    return const UnknownContent();
  }
}
