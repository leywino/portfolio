import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/home/home_page_content.dart';
import 'package:personal_portfolio/ui/views/wrapper.dart';
import 'package:stacked/stacked.dart';

import 'home_viewmodel.dart';

class HomeView extends StackedView<HomeViewModel> {
  const HomeView({super.key, this.refresh = false});

  final bool refresh;

  @override
  bool get reactive => true;

  @override
  void onViewModelReady(HomeViewModel viewModel) => viewModel.init();

  @override
  Widget builder(BuildContext context, HomeViewModel viewModel, Widget? child) {
    return Wrapper(
      onCallBack: () {},
      page: HomePageContent(viewModel: viewModel),
    );
  }

  @override
  HomeViewModel viewModelBuilder(BuildContext context) => HomeViewModel();
}
