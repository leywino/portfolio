import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/unknown/widgets/unknown_content.dart';
import 'package:personal_portfolio/ui/views/wrapper.dart';
import 'package:stacked/stacked.dart';

import 'unknown_viewmodel.dart';

class UnknownView extends StackedView<UnknownViewModel> {
  const UnknownView({super.key});

  @override
  Widget builder(
    BuildContext context,
    UnknownViewModel viewModel,
    Widget? child,
  ) {
    return const Wrapper(page: UnknownContent());
  }

  @override
  UnknownViewModel viewModelBuilder(BuildContext context) => UnknownViewModel();
}
