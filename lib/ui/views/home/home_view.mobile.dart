import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/home/home_page_content.dart';

import 'home_viewmodel.dart';

class HomeViewMobile extends StatelessWidget {
  const HomeViewMobile({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return HomePageContent(viewModel: viewModel);
  }
}
