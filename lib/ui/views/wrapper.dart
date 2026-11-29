import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.dart';
import 'package:personal_portfolio/app/app.router.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/views/menu.dart';
import 'package:personal_portfolio/ui/widgets/animated_app_bar.dart';
import 'package:personal_portfolio/ui/widgets/custom_page_transition.dart';
import 'package:personal_portfolio/ui/widgets/logo.dart';
import 'package:personal_portfolio/model/route_model.dart';
import 'package:personal_portfolio/ui/widgets/menu_button.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_navigation.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

class Wrapper extends StatefulWidget {
  const Wrapper({super.key, required this.page, this.onCallBack});
  final Widget page;
  final VoidCallback? onCallBack;
  @override
  State<Wrapper> createState() => _WrapperState();
}

class _WrapperState extends State<Wrapper> with TickerProviderStateMixin {
  bool _isDrawerOpen = false;
  int sectors = 10;
  double screenWidth = s0;
  double sectorWidth = s0;

  final GlobalKey _globalKey = GlobalKey();
  late AnimationController _menuController;
  late AnimationController _loadingController;
  late AnimationController _appBarController;
  final List<Interval> _itemSlideIntervals = [];
  final FocusNode _menuButtonFocusNode = FocusNode(debugLabel: 'Menu button');
  final FocusNode _menuFocusNode = FocusNode(debugLabel: 'Main menu');
  String? _pendingRouteName;
  bool? _isWide;
  Duration get staggeredDuration => duration50;
  Duration get itemSlideDuration => duration300;
  Duration get labelDuration => duration1000;
  Duration get slideDuration =>
      staggeredDuration +
      (staggeredDuration * sectors) +
      itemSlideDuration +
      duration100;

  void createStaggeredIntervals() {
    _itemSlideIntervals.clear();
    for (int i = 0; i < sectors; i++) {
      final Duration start = staggeredDuration + (staggeredDuration * i);
      final Duration end = start + itemSlideDuration;
      _itemSlideIntervals.add(
        Interval(
          start.inMilliseconds / slideDuration.inMilliseconds,
          end.inMilliseconds / slideDuration.inMilliseconds,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _menuController = AnimationController(
      vsync: this,
      duration: duration500,
    );
    _loadingController = AnimationController(
      vsync: this,
      duration: slideDuration,
    );
    _appBarController = AnimationController(vsync: this, duration: duration300);
    _loadingController.addStatusListener(_handleLoadingStatus);
    _menuController.addStatusListener(_handleMenuStatus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // The drawer is reachable only below [kInlineNavWidth]; close it when the
    // window grows past that, or it would stay open with no way to dismiss.
    final bool isWide = context.screenWidth >= kInlineNavWidth;
    if (_isWide != isWide) {
      final bool hadWideState = _isWide != null;
      _isWide = isWide;
      if (hadWideState && isWide && _isDrawerOpen) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _closeMenu();
        });
      }
    }

    final double newScreenWidth = context.screenWidth;
    if (newScreenWidth == screenWidth && _itemSlideIntervals.isNotEmpty) return;
    screenWidth = newScreenWidth;
    sectorWidth = screenWidth / sectors;
    createStaggeredIntervals();
  }

  @override
  void dispose() {
    _loadingController.removeStatusListener(_handleLoadingStatus);
    _menuController.removeStatusListener(_handleMenuStatus);
    _menuController.dispose();
    _loadingController.dispose();
    _appBarController.dispose();
    _menuButtonFocusNode.dispose();
    _menuFocusNode.dispose();
    super.dispose();
  }

  // Unmount the closed menu once its slide-out ends.
  void _handleMenuStatus(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.dismissed && !_isDrawerOpen) {
      setState(() {});
    }
  }

  bool get _reduceMotion => context.reduceMotion;

  // Return focus to the menu button instead of dropping it on the body.
  void _closeMenuAndRestoreFocus() {
    if (!_isDrawerOpen) return;
    _closeMenu();
    _menuButtonFocusNode.requestFocus();
  }

  void _handleEscape() {
    if (_isDrawerOpen) _closeMenuAndRestoreFocus();
  }

  void onMenuTapped() {
    // The wipe already covers the screen; opening the menu would flash.
    if (_pendingRouteName != null || _loadingController.isAnimating) return;
    final bool opening = !_isDrawerOpen;
    setState(() {
      _isDrawerOpen = opening;
    });
    if (_reduceMotion) {
      _menuController.value = opening ? 1 : 0;
    } else if (opening) {
      _menuController.forward();
    } else {
      _menuController.reverse();
    }
    if (opening) {
      // Focus once visible so keyboard users land inside the menu.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _isDrawerOpen) _menuFocusNode.requestFocus();
      });
    } else {
      _menuButtonFocusNode.requestFocus();
    }
  }

  // Don't wait for the close: the wipe covers it.
  void _closeMenu() {
    if (!_isDrawerOpen) return;
    setState(() => _isDrawerOpen = false);
    if (_reduceMotion) {
      _menuController.value = 0;
    } else {
      _menuController.reverse();
    }
  }

  /// Starts the shared wipe to [routeName]. One transition at a time.
  void navigate(String routeName) {
    if (!mounted ||
        _pendingRouteName != null ||
        _loadingController.isAnimating) {
      return;
    }

    if (stackedRouter.currentPath == routeName) {
      _closeMenu();
      return;
    }

    _closeMenu();
    _pendingRouteName = routeName;

    // Reduced-motion users get an immediate, flicker-free swap.
    if (_reduceMotion) {
      _pendingRouteName = null;
      _menuController.value = 0;
      stackedRouter.replaceNamed(routeName);
      return;
    }

    // Start on the same frame as the tap; waiting read as a snap-back.
    _loadingController.forward(from: 0);
    _appBarController.forward(from: 0);
  }

  // Swap while the overlay is opaque. Never reset it here: resetting paints
  // the old page for a frame.
  void _handleLoadingStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;

    final String? routeName = _pendingRouteName;
    if (routeName == null) return;
    _pendingRouteName = null;

    stackedRouter.replaceNamed(routeName);
  }

  void navigateToHomePage() {
    widget.onCallBack?.call();
    navigate(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    return PortfolioNavigation(
      navigate: navigate,
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.escape): _handleEscape,
        },
        child: Scaffold(
          key: _globalKey,
          extendBodyBehindAppBar: true,
          appBar: AnimatedAppBar(
            animation: _appBarController.view,
            appBar: AppBar(
              iconTheme: const IconThemeData(size: 25),
              leadingWidth: context.adaptive(s40, s70),
              automaticallyImplyLeading: false,
              title: Logo(onTap: navigateToHomePage),
              actions: [
                // Wide enough for the destinations to sit in the bar, where a
                // lone hamburger made no sense.
                if (MediaQuery.sizeOf(context).width >= kInlineNavWidth)
                  _InlineNav(
                    activeRoute: stackedRouter.currentPath,
                    onSelect: navigate,
                  )
                else
                  MenuButton(
                    onPressed: onMenuTapped,
                    hasMenuTapped: _isDrawerOpen,
                    focusNode: _menuButtonFocusNode,
                  ),
                horizontalSpaceLarge,
              ],
            ),
          ),
          body: <Widget>[
            ExcludeFocus(
              excluding: _isDrawerOpen,
              child: _PageEntrance(child: widget.page),
            ),
            // Keeps the app bar legible over long pages without a hard bar.
            Align(
              alignment: Alignment.topCenter,
              child: IgnorePointer(
                child: Container(
                  height: s120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        kGround,
                        kGround.withValues(alpha: 0.94),
                        kGround.withValues(alpha: 0),
                      ],
                      stops: const <double>[0, 0.45, 1],
                    ),
                  ),
                ),
              ),
            ),
            Visibility(
              visible: _isDrawerOpen || _menuController.value > 0,
              maintainState: true,
              child: MenuPage(
                onMenuItemTapped: (index) => navigate(ksMenu[index].route),
                animation: _menuController.view,
                activeRoute: stackedRouter.currentPath,
                focusNode: _menuFocusNode,
                onDismiss: _closeMenuAndRestoreFocus,
              ),
            ),
            // End the wipe on the ground colour so the swap is invisible.
            <Widget>[
              ...List.generate(
                sectors,
                (index) => CustomPageTransition(
                  startController: _loadingController,
                  height: context.screenHeight,
                  width: sectorWidth,
                  boxColor: kGold,
                  coverColor: kGround,
                  index: index,
                  slideInterval: _itemSlideIntervals[index],
                ),
              ),
            ].addRow(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            ),
          ].addStack(),
        ),
      ),
    );
  }
}

/// Width from which the destinations live in the app bar instead of a drawer.
const double kInlineNavWidth = 950;

/// App-bar destinations, hidden behind the drawer below [kInlineNavWidth].
class _InlineNav extends StatelessWidget {
  const _InlineNav({required this.activeRoute, required this.onSelect});

  final String? activeRoute;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final RouteModel item in ksMenu)
          if (item.route != Routes.home)
            _NavLink(
              label: item.label,
              active: item.route == activeRoute,
              onTap: () => onSelect(item.route),
            ),
      ],
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = context.reduceMotion;
    final Color color = widget.active || _hovered ? kGold : kInkMuted;

    return Semantics(
      button: true,
      selected: widget.active,
      label: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(s4),
          focusColor: kGold.withValues(alpha: 0.18),
          child: AnimatedContainer(
            duration: reduceMotion ? Duration.zero : durationHover,
            curve: kStandardCurve,
            padding: const EdgeInsets.symmetric(
              horizontal: s10,
              vertical: s14,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: widget.active
                      ? kGold
                      : (_hovered ? kBorderStrong : kTransparent),
                  width: s2,
                ),
              ),
            ),
            child: Text(
              widget.label.toUpperCase(),
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: color,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lets a freshly swapped route settle in instead of popping into place.
class _PageEntrance extends StatefulWidget {
  const _PageEntrance({required this.child});

  final Widget child;

  @override
  State<_PageEntrance> createState() => _PageEntranceState();
}

class _PageEntranceState extends State<_PageEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curve;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: durationTransition,
    );
    _curve = CurvedAnimation(parent: _controller, curve: kStandardCurve);
    // Start after the first frame so the route's own reveals lead the motion.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.forward();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduceMotion = context.reduceMotion;
    if (reduceMotion == _reduceMotion) return;
    _reduceMotion = reduceMotion;
    if (_reduceMotion) _controller.value = 1;
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.012),
          end: Offset.zero,
        ).animate(_curve),
        child: widget.child,
      ),
    );
  }
}
