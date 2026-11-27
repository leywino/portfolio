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

  /// Removes the closed menu from the paint/layout tree once its slide-out has
  /// finished (it stays mounted offstage while hidden to keep precached art).
  void _handleMenuStatus(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.dismissed && !_isDrawerOpen) {
      setState(() {});
    }
  }

  bool get _reduceMotion => context.reduceMotion;

  /// Closing with the keyboard (or the menu button) returns focus to the
  /// control that opened the menu instead of dropping it on the body.
  void _closeMenuAndRestoreFocus() {
    if (!_isDrawerOpen) return;
    _closeMenu();
    _menuButtonFocusNode.requestFocus();
  }

  void _handleEscape() {
    if (_isDrawerOpen) _closeMenuAndRestoreFocus();
  }

  void onMenuTapped() {
    // The wipe is already covering the screen; opening the menu underneath it
    // would flash and be discarded by the route swap.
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
      // Focus the menu after the frame that makes it visible, so keyboard
      // users land inside the menu instead of tabbing through the page.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _isDrawerOpen) _menuFocusNode.requestFocus();
      });
    } else {
      _menuButtonFocusNode.requestFocus();
    }
  }

  /// Closes the menu without waiting for it: the wipe runs over the closing
  /// menu, so the outgoing page is never left exposed while it animates away.
  void _closeMenu() {
    if (!_isDrawerOpen) return;
    setState(() => _isDrawerOpen = false);
    if (_reduceMotion) {
      _menuController.value = 0;
    } else {
      _menuController.reverse();
    }
  }

  /// Starts the shared transition to [routeName] from the current page.
  ///
  /// One transition runs at a time, so a second tap cannot queue another
  /// replacement while the wipe or the menu close is in flight.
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

    // The wipe starts on the same frame as the tap. Waiting for
    // `_menuController.reverse()` first left the current page fully visible for
    // ~500ms, which read as snapping back to the previous page before the
    // transition played.
    _loadingController.forward(from: 0);
    _appBarController.forward(from: 0);
  }

  /// Swaps the route while the loading overlay is still fully opaque.
  ///
  /// The overlay is deliberately *not* reset here: the widget that owns it is
  /// disposed as soon as the replacement route is mounted. Resetting it (or
  /// revealing [Wrapper.page] again) before that happens paints the old page
  /// for a frame, which is the flash/snap-back this method prevents.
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
            // Keeps the logo/menu legible when long pages scroll underneath the
            // transparent app bar, without painting a hard opaque bar over heroes.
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
            // Gold leading edge, then the page ground fills it. Ending the wipe
            // on the ground colour means the route swap is invisible instead of
            // flashing a full accent screen before the new page appears.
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
