import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constant_strings.dart';
import 'package:personal_portfolio/ui/views/projects/projects_viewmodel.dart';
import 'package:personal_portfolio/ui/views/projects/sections/page_header.dart';
import 'package:personal_portfolio/ui/views/projects/sections/projects_list_section.dart';

class ProjectsViewDesktop extends StatelessWidget {
  const ProjectsViewDesktop({super.key, required this.viewModel});

  final ProjectsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: <Widget>[
        const PageHeader(headingText: ksProjects),
        ProjectsListSection(viewModel: viewModel),
      ]
          .addColumn(mainAxisAlignment: MainAxisAlignment.center)
          .addSizedBox(width: context.screenWidth)
          .addScrollView(
              physics: const ClampingScrollPhysics(),
              controller: viewModel.scrollController),
    );
  }
}
