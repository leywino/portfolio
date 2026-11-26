import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/projects/projects_viewmodel.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';
import 'package:personal_portfolio/ui/widgets/project_item.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:visibility_detector/visibility_detector.dart';

class ProjectsListSection extends StatefulWidget {
  const ProjectsListSection({
    super.key,
    required ProjectsViewModel viewModel,
  }) : _viewModel = viewModel;

  final ProjectsViewModel _viewModel;

  @override
  State<ProjectsListSection> createState() => _ProjectsListSectionState();
}

class _ProjectsListSectionState extends State<ProjectsListSection>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  List<Interval> _itemIntervals = const [];
  bool _isDisposed = false;
  int _lastCount = -1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: duration1000,
    );
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _controller.dispose();
    super.dispose();
  }

  List<Interval> _computeIntervals(int count) {
    final Duration staggerDuration = duration50;
    final Duration itemSlideDuration = duration1000;
    final Duration totalDuration =
        staggerDuration + (staggerDuration * count) + itemSlideDuration + duration200;

    return List<Interval>.generate(count, (int index) {
      final Duration start = staggerDuration + (staggerDuration * index);
      final Duration end = start + itemSlideDuration;
      return Interval(
        start.inMilliseconds / totalDuration.inMilliseconds,
        end.inMilliseconds / totalDuration.inMilliseconds,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    print('ProjectsListSection build: isBusy=${widget._viewModel.isBusy}, '
        'err=${widget._viewModel.errorMessage}, '
        'count=${widget._viewModel.projects.length}, '
        '_lastCount=$_lastCount, ctrl.value=${_controller.value}, '
        'intervals=${_itemIntervals.length}');
    final ProjectsViewModel viewModel = widget._viewModel;
    final TextTheme textTheme = Theme.of(context).textTheme;

    if (_lastCount != viewModel.projects.length) {
      _lastCount = viewModel.projects.length;
      _itemIntervals = _computeIntervals(_lastCount);
      _controller.reset();
    }

    return VisibilityDetector(
      key: const ValueKey('projects_list'),
      onVisibilityChanged: (VisibilityInfo info) {
        print('visibility fraction=${info.visibleFraction}, '
            'ctrl.value=${_controller.value}');
        if (!context.mounted || _isDisposed) return;
        if (info.visibleFraction > 0.5) {
          _controller.forward();
        } else if (_controller.isCompleted) {
          _controller.reset();
        }
      },
      child: <Widget>[
        AnimatedTextSlideBoxTransition(
          controller: _controller,
          text: ksFeaturedProjects,
          boxColor: kWhite,
          coverColor: kPrimary,
          textStyle: getValueForScreenType<TextStyle>(
            context: context,
            desktop: textTheme.titleLarge!.copyWith(color: kCoralPink),
            mobile: textTheme.titleMedium!.copyWith(color: kCoralPink),
            tablet: textTheme.titleMedium!.copyWith(color: kCoralPink),
          ),
        ),
        verticalSpaceLarge,
        _buildContent(context, viewModel),
        verticalSpaceEnormous,
      ]
          .addColumn(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
          )
          .addSizedBox(
            width: getDeviceType(MediaQuery.of(context).size) ==
                    DeviceScreenType.desktop
                ? kdDesktopMaxContentWidth
                : screenWidth(context),
          )
          .addCenter(),
    );
  }

  Widget _buildContent(BuildContext context, ProjectsViewModel viewModel) {
    if (viewModel.isBusy) {
      return Container(
        height: 200,
        color: Colors.blue,
        child: const Center(child: Text('LOADING')),
      );
    }

    if (viewModel.errorMessage != null) {
      return Container(
        height: 200,
        color: Colors.red,
        child: Center(child: Text('ERROR: ${viewModel.errorMessage}')),
      );
    }

    if (viewModel.projects.isEmpty) {
      return Container(
        height: 200,
        color: Colors.orange,
        child: const Center(child: Text('EMPTY')),
      );
    }

    return _buildProjectsGrid(context, viewModel.projects);
  }

  Widget _buildProjectsGrid(
    BuildContext context,
    List<ProjectItemData> projects,
  ) {
    final DeviceScreenType deviceType =
        getDeviceType(MediaQuery.of(context).size);

    if (deviceType == DeviceScreenType.mobile) {
      return <Widget>[
        for (int index = 0; index < projects.length; index++)
          _buildProjectItem(
            projects[index],
            index,
            isLarge: false,
          ),
      ].addColumn(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
      );
    }

    final double itemWidth = deviceType == DeviceScreenType.desktop
        ? (kdDesktopMaxContentWidth - s24) / 2
        : (screenWidth(context) - s64) / 2;

    return <Widget>[
      for (int index = 0; index < projects.length; index++)
        SizedBox(
          width: itemWidth,
          child: _buildProjectItem(
            projects[index],
            index,
            isLarge: true,
          ),
        ),
    ].addWrap(spacing: s24, vSpacing: s24);
  }

  Widget _buildProjectItem(
    ProjectItemData project,
    int index, {
    required bool isLarge,
  }) {
    final String projectNumber = (index + 1).toString().padLeft(2, '0');

    final Widget item = isLarge
        ? Container(
            color: Colors.green.withValues(alpha: 0.2),
            child: ProjectItemLg(
              projectNumber: projectNumber,
              title: project.title,
              subtitle: project.subtitle,
              imageUrl: project.image,
              containerColor: project.primaryColor,
            ),
          )
        : ProjectItemSm(
            projectNumber: projectNumber,
            title: project.title,
            subtitle: project.subtitle,
            imageUrl: project.image,
            containerColor: project.primaryColor,
          );

    return _buildAnimatedItem(index: index, child: item);
  }

  Widget _buildAnimatedItem({required int index, required Widget child}) {
    final Interval interval = index < _itemIntervals.length
        ? _itemIntervals[index]
        : const Interval(0, 1);
    final CurvedAnimation curve = CurvedAnimation(
      parent: _controller,
      curve: interval,
    );

    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.15),
          end: Offset.zero,
        ).animate(curve),
        child: child,
      ),
    );
  }
}
