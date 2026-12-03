import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constant_strings.dart';
import 'package:personal_portfolio/ui/views/projects/sections/page_header.dart';
import 'package:personal_portfolio/ui/views/projects/sections/projects_list_section.dart';
import 'package:personal_portfolio/ui/views/wrapper.dart';
import 'package:stacked/stacked.dart';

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
      page: Scaffold(
        body: <Widget>[
          const PageHeader(headingText: ksProjects),
          ProjectsListSection(viewModel: viewModel),
        ]
            .addColumn(mainAxisAlignment: MainAxisAlignment.center)
            .addSizedBox(width: context.screenWidth)
            .addScrollView(
                physics: const ClampingScrollPhysics(),
                controller: viewModel.scrollController),
      ),
    );
  }

  @override
  ProjectsViewModel viewModelBuilder(BuildContext context) =>
      ProjectsViewModel();
}
