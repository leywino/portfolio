import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/model/route_model.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/menu_item.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({
    super.key,
    required this.onMenuItemTapped,
    required this.animation,
    this.activeRoute,
    this.focusNode,
    this.onDismiss,
  });
  final Function(int) onMenuItemTapped;
  final Animation<double> animation;
  final String? activeRoute;
  final FocusNode? focusNode;
  final VoidCallback? onDismiss;

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  bool _reduceMotion = false;
  // Created once in initState so rebuilds don't leak curves.
  late CurvedAnimation _slideCurve;
  late Animation<Offset> _slideDownAnimation;

  /// One entrance curve per row, so the items cascade in behind the slide.
  List<CurvedAnimation> _itemCurves = <CurvedAnimation>[];

  List<bool> _menuItemHover = List.filled(ksMenu.length, false);

  late EdgeInsets _padding;
  late double _menuItemHeight;
  Size? _lastSize;
  int currentHoverIndex = -2;

  void _addSizeConfig() {
    final double screenHeight = context.screenHeight;
    // Tighter padding on short windows keeps a comfortable touch target.
    _padding = screenHeight < 480
        ? const EdgeInsets.symmetric(horizontal: s16, vertical: s8)
        : context.symmetricPercentPadding(
            hPercent: context.adaptive<double>(s2, s10),
            vPercent: context.adaptive<double>(s20, s12),
          );
    double top = _padding.top;
    double bottom = _padding.bottom;
    double menuHeight = max(screenHeight - (top + bottom), 0);
    _menuItemHeight = menuHeight / ksMenu.length;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = context.reduceMotion;
    // Metrics depend only on the viewport, so recompute on resize.
    final Size size = MediaQuery.sizeOf(context);
    if (_lastSize == size) return;
    _lastSize = size;
    _addSizeConfig();
  }

  @override
  void initState() {
    super.initState();
    _slideCurve = CurvedAnimation(
      parent: widget.animation,
      curve: Curves.easeOutQuad,
    );
    _slideDownAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1),
      end: Offset.zero,
    ).animate(_slideCurve);
    _buildItemCurves();
    widget.animation.addStatusListener(_handleMenuAnimationStatus);
  }

  @override
  void didUpdateWidget(covariant MenuPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation == widget.animation) return;
    oldWidget.animation.removeStatusListener(_handleMenuAnimationStatus);
    widget.animation.addStatusListener(_handleMenuAnimationStatus);
    _slideCurve.dispose();
    _slideCurve = CurvedAnimation(
      parent: widget.animation,
      curve: Curves.easeOutQuad,
    );
    _slideDownAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1),
      end: Offset.zero,
    ).animate(_slideCurve);
    _buildItemCurves();
  }

  // Rows share the menu timeline but start at staggered offsets.
  void _buildItemCurves() {
    for (final CurvedAnimation curve in _itemCurves) {
      curve.dispose();
    }
    _itemCurves = List<CurvedAnimation>.generate(ksMenu.length, (int index) {
      final double start = 0.1 + (0.05 * index);
      return CurvedAnimation(
        parent: widget.animation,
        curve: Interval(start, start + 0.45, curve: Curves.easeOutCubic),
      );
    });
  }

  // Clear hover on close so no item stays highlighted.
  void _handleMenuAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.dismissed || !mounted) return;
    if (!_menuItemHover.contains(true) && currentHoverIndex == -2) return;
    setState(() {
      _menuItemHover = List.filled(ksMenu.length, false);
      currentHoverIndex = -2;
    });
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_handleMenuAnimationStatus);
    for (final CurvedAnimation curve in _itemCurves) {
      curve.dispose();
    }
    _itemCurves = <CurvedAnimation>[];
    _slideCurve.dispose();
    super.dispose();
  }

  // Rows report their own hover, so the highlight follows the real box.
  void _setItemHover(int index, bool hovered) {
    if (hovered) {
      if (currentHoverIndex == index && _menuItemHover[index]) return;
      currentHoverIndex = index;
      _menuItemHover = List.filled(ksMenu.length, false);
      _menuItemHover[index] = true;
      setState(() {});
      return;
    }
    if (currentHoverIndex != index) return;
    _menuItemHover = List.filled(ksMenu.length, false);
    currentHoverIndex = -2;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final menu = SlideTransition(
      position: _slideDownAnimation,
      child: <Widget>[
        ...createMenuItems(context),
      ].addColumn().addCenter(),
    ).addContainer(
      height: context.screenHeight,
      padding: _padding,
      color: kPrimary,
    );

    return Focus(
      focusNode: widget.focusNode,
      canRequestFocus: widget.focusNode != null,
      onKeyEvent: (FocusNode node, KeyEvent event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          widget.onDismiss?.call();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: menu,
    );
  }

  List<Widget> createMenuItems(BuildContext context) {
    return List<Widget>.generate(ksMenu.length, (int index) {
      final RouteModel menuItem = ksMenu[index];
      final Widget item = MenuItem(
        label: menuItem.label,
        index: index,
        height: _menuItemHeight,
        isHovered: _menuItemHover[index],
        isActive: menuItem.route == widget.activeRoute,
        onHoverChanged: (bool hovered) => _setItemHover(index, hovered),
        onTap: () => widget.onMenuItemTapped(index),
      );

      // Reduced motion keeps the rows static; the panel slide covers them.
      if (_reduceMotion || _itemCurves.length != ksMenu.length) {
        return item.addExpanded();
      }

      return AnimatedBuilder(
        animation: _itemCurves[index],
        child: item,
        builder: (BuildContext context, Widget? child) {
          final double t = _itemCurves[index].value;
          if (t >= 1) return child!;
          return Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(s40 * (1 - t), 0),
              child: child,
            ),
          );
        },
      ).addExpanded();
    }, growable: false);
  }
}
