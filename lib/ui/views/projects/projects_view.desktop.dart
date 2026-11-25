import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constant_strings.dart';
import 'package:personal_portfolio/ui/views/coming_soon.dart';
import 'package:personal_portfolio/ui/views/home/home_viewmodel.dart';
import 'package:personal_portfolio/ui/views/projects/projects_view.dart';
import 'package:personal_portfolio/ui/views/projects/projects_viewmodel.dart';
import 'package:personal_portfolio/ui/views/projects/sections/page_header.dart';
import 'package:stacked/stacked.dart';

class ProjectsViewDesktop extends StatefulWidget {
  const ProjectsViewDesktop({super.key});

  @override
  State<ProjectsViewDesktop> createState() => _ProjectsViewDesktopState();
}

class _ProjectsViewDesktopState extends State<ProjectsViewDesktop> {
  late final ProjectsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ProjectsViewModel();
    _viewModel.init();
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ProjectsViewModel>.reactive(
      viewModelBuilder: () => ProjectsViewModel(),
      builder: (context, viewModel, child) {
        return Scaffold(
          body: <Widget>[const PageHeader(headingText: ksProjects)]
              .addColumn(mainAxisAlignment: MainAxisAlignment.center)
              .addSizedBox(width: context.screenWidth)
              .addScrollView(
                  physics: const ClampingScrollPhysics(),
                  controller: _viewModel.scrollController),
        );
      },
    );
  }
}
