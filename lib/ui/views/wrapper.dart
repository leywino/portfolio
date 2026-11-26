import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.dart';
import 'package:personal_portfolio/app/app.router.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/views/menu.dart';
import 'package:personal_portfolio/ui/widgets/animated_app_bar.dart';
import 'package:personal_portfolio/ui/widgets/custom_page_transition.dart';
import 'package:personal_portfolio/ui/widgets/logo.dart';
import 'package:personal_portfolio/ui/widgets/menu_button.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

class Wrapper extends StatefulWidget {
  const Wrapper({Key? key, required this.page, this.onCallBack})
      : super(key: key);
  final Widget page;
  final VoidCallback? onCallBack;
  @override
  State<Wrapper> createState() => _WrapperState();
}

class _WrapperState extends State<Wrapper> with TickerProviderStateMixin {
  bool _isDrawerOpen = false;
  bool _isTransitioning = false;
  int sectors = 10;
  double screenWidth = s0;
  double sectorWidth = s0;

  final GlobalKey _globalKey = GlobalKey();
  late AnimationController _menuController;
  late AnimationController _loadingController;
  late AnimationController _appBarController;
  final List<Interval> _itemSlideIntervals = [];
  String? _pendingRouteName;
  Duration get staggeredDuration => duration50;
  Duration get itemSlideDuration => duration1000;
  Duration get labelDuration => duration1000;
  Duration get slideDuration =>
      staggeredDuration +
      (staggeredDuration * sectors) +
      itemSlideDuration +
      duration200;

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
    _menuController.dispose();
    _loadingController.dispose();
    _appBarController.dispose();
    super.dispose();
  }

  void onMenuTapped() {
    setState(() {
      _isDrawerOpen = !_isDrawerOpen;
    });
    if (_isDrawerOpen) {
      _menuController.forward();
    } else {
      _menuController.reverse();
    }
  }

  void _handleNavigation(String routeName) {
    _menuController.reverse().then((value) {
      if (_menuController.status == AnimationStatus.dismissed) {
        _loadingController.forward();
        _appBarController.forward();
        navigate(routeName);
      }
    });
  }

  void navigate(String routeName) {
    _pendingRouteName = routeName;

    final String currentRoute = stackedRouter.currentPath;
    if (currentRoute != routeName && !_isTransitioning) {
      setState(() {
        _isTransitioning = true;
      });
    }

    if (_isDrawerOpen) {
      setState(() {
        _isDrawerOpen = false;
      });
    }

    if (_loadingController.isCompleted) {
      _handleLoadingStatus(AnimationStatus.completed);
    } else if (!_loadingController.isAnimating) {
      _loadingController.forward();
    }
  }

  /// Runs the page transition once the loading animation completes.
  void _handleLoadingStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;

    final String? routeName = _pendingRouteName;
    if (routeName == null) return;
    _pendingRouteName = null;

    Future.delayed(const Duration(milliseconds: 16), () {
      if (!mounted) return;

      stackedRouter.replaceNamed(routeName);

      _loadingController.reset();
      _appBarController.reset();
      if (_isTransitioning) {
        setState(() {
          _isTransitioning = false;
        });
      }
    });
  }

  void navigateToHomePage() {
    widget.onCallBack?.call();
    _loadingController.forward();
    navigate(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            ),
            horizontalSpaceLarge,
          ],
        ),
      ),
      body: <Widget>[
        if (!_isTransitioning) widget.page,
        MenuPage(
          onMenuItemTapped: (index) => _handleNavigation(ksMenu[index].route),
          animation: _menuController.view,
        ),
        <Widget>[
          ...List.generate(
            sectors,
            (index) => CustomPageTransition(
              startController: _loadingController,
              height: context.screenHeight,
              width: sectorWidth,
              boxColor: kWhite,
              coverColor: kPrimary,
              index: index,
              slideInterval: _itemSlideIntervals[index],
            ),
          ),
        ].addRow(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        ),
      ].addStack(),
    );
  }
}
