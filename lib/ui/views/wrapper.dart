import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.dart';
import 'package:personal_portfolio/app/app.router.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/views/menu.dart';
import 'package:personal_portfolio/ui/widgets/animated_app_bar.dart';
import 'package:personal_portfolio/ui/widgets/custom_page_transition.dart';
import 'package:personal_portfolio/ui/widgets/logo.dart';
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
            ExcludeFocus(excluding: _isDrawerOpen, child: widget.page),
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
