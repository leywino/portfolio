import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/wrapper.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:stacked/stacked.dart';

import 'projects_view.desktop.dart';
import 'projects_view.tablet.dart';
import 'projects_view.mobile.dart';
import 'projects_viewmodel.dart';

class ProjectsView extends StackedView<ProjectsViewModel> {
  const ProjectsView({super.key});

  @override
  bool get reactive => true;

  @override
  void onViewModelReady(ProjectsViewModel viewModel) => viewModel.init();

  @override
  Widget builder(
    BuildContext context,
    ProjectsViewModel viewModel,
    Widget? child,
  ) {
    return Wrapper(
      page: ScreenTypeLayout.builder(
        mobile: (_) => ProjectsViewMobile(viewModel: viewModel),
        tablet: (_) => ProjectsViewTablet(viewModel: viewModel),
        desktop: (_) => ProjectsViewDesktop(viewModel: viewModel),
      ),
    );
  }

  @override
  ProjectsViewModel viewModelBuilder(BuildContext context) =>
      ProjectsViewModel();
}
