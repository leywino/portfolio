import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/projects/projects_viewmodel.dart';
import 'package:personal_portfolio/ui/views/projects/widgets/project_detail_dialog.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';
import 'package:personal_portfolio/ui/widgets/content_container.dart';
import 'package:personal_portfolio/ui/widgets/project_item.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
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
  static const Duration _staggerDuration = Duration(milliseconds: 70);
  static const Duration _itemSlideDuration = Duration(milliseconds: 420);
  static const Duration _tailDuration = Duration(milliseconds: 120);

  late final AnimationController _controller;
  List<Animation<double>> _itemFadeAnimations = const <Animation<double>>[];
  List<Animation<Offset>> _itemSlideAnimations = const <Animation<Offset>>[];
  bool _isDisposed = false;
  bool _isVisible = false;
  int _lastCount = -1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: duration1000,
    );
    _syncIntervals(widget._viewModel.visibleProjects.length);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // If the OS reduced-motion setting flips on while mounted, finish the
    // reveal immediately instead of leaving zero-opacity cards behind.
    if ((MediaQuery.maybeDisableAnimationsOf(context) ?? false) &&
        !_controller.isCompleted) {
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant ProjectsListSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncIntervals(widget._viewModel.visibleProjects.length);
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _controller.dispose();
    super.dispose();
  }

  /// Keeps interval math out of [build]; projects load asynchronously, so the
  /// count can change after the first frame.
  void _syncIntervals(int count) {
    if (count == _lastCount) return;
    _lastCount = count;

    final Duration total =
        _staggerDuration * count + _itemSlideDuration + _tailDuration;
    _controller.duration = total;

    final List<Interval> intervals =
        List<Interval>.generate(count, (int index) {
      final Duration start = _staggerDuration + (_staggerDuration * index);
      final Duration end = start + _itemSlideDuration;
      return Interval(
        start.inMilliseconds / total.inMilliseconds,
        end.inMilliseconds / total.inMilliseconds,
      );
    }, growable: false);

    // Precompute the per-item animations once per project-count change. The
    // previous build-time construction allocated a CurveTween, CurvedAnimation
    // and Tween for every card on every parent rebuild.
    _itemFadeAnimations = List<Animation<double>>.generate(
      count,
      (int index) => _controller.drive(CurveTween(curve: intervals[index])),
      growable: false,
    );
    _itemSlideAnimations = List<Animation<Offset>>.generate(
      count,
      (int index) => Tween<Offset>(
        begin: const Offset(0, 0.05),
        end: Offset.zero,
      ).animate(_itemFadeAnimations[index]),
      growable: false,
    );

    // Never rewind a completed reveal: hiding part of the list while scrolling
    // used to reset the controller and replay the whole stagger on the way
    // back. Filtering keeps the finished state, so results swap instantly.
    if (!_isVisible || _controller.isCompleted) return;
    _controller.forward(from: 0);
  }

  void _handleVisibility(VisibilityInfo info) {
    if (!mounted || _isDisposed) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;

    // The section is intentionally taller than the viewport on mobile, so a
    // large fraction can never be visible at once. Start as soon as a
    // meaningful slice enters the screen, once.
    if (info.visibleFraction > 0.15 && !_controller.isAnimating) {
      _isVisible = true;
      if (!_controller.isCompleted) _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final bool isMobile =
        getDeviceType(MediaQuery.sizeOf(context)) == DeviceScreenType.mobile;

    return VisibilityDetector(
      key: const ValueKey('projects_list'),
      onVisibilityChanged: _handleVisibility,
      child: ContentContainer(
        padding: EdgeInsets.only(
          top: s0,
          bottom: isMobile ? s56 : s80,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildHeader(
              context,
              reduceMotion: reduceMotion,
            ),
            verticalSpaceLarge,
            _buildContent(
              context,
              reduceMotion: reduceMotion,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context, {
    required bool reduceMotion,
  }) {
    final ProjectsViewModel viewModel = widget._viewModel;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isMobile =
        getDeviceType(MediaQuery.sizeOf(context)) == DeviceScreenType.mobile;
    final TextStyle titleStyle =
        (isMobile ? textTheme.headlineMedium : textTheme.displaySmall)!
            .copyWith(color: kInk);
    final int visibleCount = viewModel.visibleProjects.length;
    final int totalCount = viewModel.projects.length;
    final String countLabel = viewModel.selectedCategory == null
        ? '${totalCount.toString().padLeft(2, '0')} $ksProjectCountSuffix'
        : '${visibleCount.toString().padLeft(2, '0')} / '
            '${totalCount.toString().padLeft(2, '0')}';

    final Widget title = reduceMotion
        ? Text(ksFeaturedProjects, style: titleStyle)
        : AnimatedTextSlideBoxTransition(
            controller: _controller,
            text: ksFeaturedProjects,
            boxColor: kGold,
            coverColor: kGround,
            textStyle: titleStyle,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Wrap instead of Row: on very narrow screens the eyebrow and the
        // count stack instead of overflowing.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: s12,
          runSpacing: s4,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(width: s16, height: s2, color: kGold),
                const SizedBox(width: s8),
                Text(
                  ksSelectedWork,
                  style: textTheme.bodySmall!.copyWith(
                    color: kGold,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Text(
              countLabel.toUpperCase(),
              style: textTheme.bodySmall!.copyWith(
                color: kInkMuted,
                letterSpacing: 2,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: s12),
        title,
        const SizedBox(height: s10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 660),
          child: Text(
            ksProjectsIntro,
            style: textTheme.bodyMedium!.copyWith(
              color: kInkMuted,
              height: 1.7,
              fontSize: isMobile ? 13.5 : 14.5,
            ),
          ),
        ),
        if (viewModel.categories.length > 1) ...<Widget>[
          const SizedBox(height: s24),
          _buildFilters(context, viewModel),
        ],
      ],
    );
  }

  Widget _buildFilters(BuildContext context, ProjectsViewModel viewModel) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String? selected = viewModel.selectedCategory;

    return Wrap(
      spacing: s8,
      runSpacing: s8,
      children: <Widget>[
        _FilterChip(
          label: ksAllProjects,
          selected: selected == null,
          onTap: () => viewModel.selectCategory(null),
          textTheme: textTheme,
        ),
        for (final String category in viewModel.categories)
          _FilterChip(
            label: category,
            selected: selected == category,
            onTap: () => viewModel.selectCategory(category),
            textTheme: textTheme,
          ),
      ],
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required bool reduceMotion,
  }) {
    final ProjectsViewModel viewModel = widget._viewModel;

    if (viewModel.isBusy) {
      return const _StatusPanel(
        icon: Icons.hourglass_top_rounded,
        title: ksLoadingProjects,
        showProgress: true,
      );
    }

    if (viewModel.errorMessage != null) {
      return _StatusPanel(
        icon: Icons.error_outline_rounded,
        title: ksProjectsErrorTitle,
        message: viewModel.errorMessage!,
        actionLabel: ksRetry,
        onAction: () => viewModel.loadProjects(),
      );
    }

    if (viewModel.projects.isEmpty) {
      return const _StatusPanel(
        icon: Icons.terminal_rounded,
        title: ksNoProjects,
        message: ksNoProjectsBody,
      );
    }

    if (viewModel.visibleProjects.isEmpty) {
      return _StatusPanel(
        icon: Icons.filter_alt_off_outlined,
        title: ksNoFilteredProjects,
        message: ksNoFilteredProjectsBody,
        actionLabel: ksAllProjects,
        onAction: () => viewModel.selectCategory(null),
      );
    }

    return _buildProjectsGrid(
      context,
      viewModel.visibleProjects,
      reduceMotion: reduceMotion,
    );
  }

  Widget _buildProjectsGrid(
    BuildContext context,
    List<ProjectItemData> projects, {
    required bool reduceMotion,
  }) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final bool compact = width < 600;
        final bool wideLead = !compact && projects.length > 2 && width >= 760;
        final double gap = s24;
        final double itemWidth = compact ? width : (width - gap) / 2;

        if (wideLead) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                width: width,
                child: _buildProjectItem(
                  context,
                  projects.first,
                  0,
                  isLarge: true,
                  reduceMotion: reduceMotion,
                  wide: true,
                ),
              ),
              SizedBox(height: gap),
              <Widget>[
                for (int index = 1; index < projects.length; index++)
                  SizedBox(
                    width: itemWidth,
                    child: _buildProjectItem(
                      context,
                      projects[index],
                      index,
                      isLarge: true,
                      reduceMotion: reduceMotion,
                    ),
                  ),
              ].addWrap(spacing: gap, vSpacing: gap),
            ],
          );
        }

        final List<Widget> items = <Widget>[
          for (int index = 0; index < projects.length; index++)
            SizedBox(
              width: itemWidth,
              child: _buildProjectItem(
                context,
                projects[index],
                index,
                isLarge: !compact,
                reduceMotion: reduceMotion,
              ),
            ),
        ];

        if (compact) {
          return <Widget>[
            for (int index = 0; index < items.length; index++) ...<Widget>[
              items[index],
              if (index != items.length - 1) SizedBox(height: gap),
            ],
          ].addColumn(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
          );
        }

        return items.addWrap(spacing: gap, vSpacing: gap);
      },
    );
  }

  Widget _buildProjectItem(
    BuildContext context,
    ProjectItemData project,
    int index, {
    required bool isLarge,
    required bool reduceMotion,
    bool wide = false,
  }) {
    final String projectNumber = (index + 1).toString().padLeft(2, '0');
    final VoidCallback? onLiveDemo = project.isLive && project.webUrl.isNotEmpty
        ? () => project.webUrl.launchWebsite()
        : null;
    final VoidCallback? onSource =
        project.isPublic && project.gitHubUrl.isNotEmpty
            ? () => project.gitHubUrl.launchWebsite()
            : null;

    final Widget card = isLarge
        ? ProjectItemLg(
            projectNumber: projectNumber,
            title: project.title,
            subtitle: project.subtitle,
            description: project.portfolioDescription,
            imageUrl: project.image,
            containerColor: project.primaryColor,
            category: project.category,
            technologies: project.technologyTags,
            onLiveDemo: onLiveDemo,
            onSource: onSource,
            onTap: () => _handleProjectTap(project),
            wide: wide,
          )
        : ProjectItemSm(
            projectNumber: projectNumber,
            title: project.title,
            subtitle: project.subtitle,
            description: project.portfolioDescription,
            imageUrl: project.image,
            containerColor: project.primaryColor,
            category: project.category,
            technologies: project.technologyTags,
            onLiveDemo: onLiveDemo,
            onSource: onSource,
            onTap: () => _handleProjectTap(project),
          );

    return _buildAnimatedItem(
      index: index,
      reduceMotion: reduceMotion,
      child: RepaintBoundary(child: card),
    );
  }

  void _handleProjectTap(ProjectItemData project) {
    ProjectDetailDialog.show(context, project);
  }

  Widget _buildAnimatedItem({
    required int index,
    required bool reduceMotion,
    required Widget child,
  }) {
    if (reduceMotion) return child;

    if (index < 0 ||
        index >= _itemFadeAnimations.length ||
        index >= _itemSlideAnimations.length) {
      return child;
    }

    return FadeTransition(
      opacity: _itemFadeAnimations[index],
      child: SlideTransition(
        position: _itemSlideAnimations[index],
        child: child,
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.textTheme,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        mouseCursor: SystemMouseCursors.click,
        canRequestFocus: true,
        focusColor: kGold.withValues(alpha: 0.14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: s44),
          padding: const EdgeInsets.symmetric(horizontal: s14, vertical: s8),
          decoration: BoxDecoration(
            color: selected ? kGold : kSurfaceElevated,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: selected ? kGold : kBorder,
            ),
          ),
          child: Text(
            label.toUpperCase(),
            style: textTheme.bodySmall!.copyWith(
              color: selected ? kGround : kInkMuted,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: 1.4,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.showProgress = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(s24),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, color: kGold, size: 20),
                const SizedBox(width: s10),
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.bodyLarge!.copyWith(
                      color: kInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (message != null) ...<Widget>[
              const SizedBox(height: s10),
              Text(
                message!,
                style: textTheme.bodyMedium!.copyWith(
                  color: kInkMuted,
                  height: 1.6,
                ),
              ),
            ],
            if (showProgress) ...<Widget>[
              const SizedBox(height: s16),
              SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  minHeight: 2,
                  color: kGold,
                  backgroundColor: kBlack26,
                  semanticsLabel: title,
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: s16),
              InkWell(
                onTap: onAction,
                borderRadius: BorderRadius.circular(4),
                mouseCursor: SystemMouseCursors.click,
                focusColor: kGold.withValues(alpha: 0.14),
                child: Container(
                  constraints: const BoxConstraints(minHeight: s44),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: s16,
                    vertical: s10,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: kGold),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    actionLabel!,
                    style: textTheme.bodySmall!.copyWith(
                      color: kGold,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
