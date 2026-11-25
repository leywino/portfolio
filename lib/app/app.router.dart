// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// StackedRouterGenerator
// **************************************************************************

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:material_ui/material_ui.dart' as _i9;
import 'package:stacked/stacked.dart' as _i8;
import 'package:stacked_services/stacked_services.dart' as _i7;

import '../ui/views/about/about_view.dart' as _i3;
import '../ui/views/contact/contact_view.dart' as _i4;
import '../ui/views/experience/experience_view.dart' as _i5;
import '../ui/views/home/home_view.dart' as _i1;
import '../ui/views/projects/projects_view.dart' as _i2;
import '../ui/views/unknown/unknown_view.dart' as _i6;

final stackedRouter =
    StackedRouterWeb(navigatorKey: _i7.StackedService.navigatorKey);

class StackedRouterWeb extends _i8.RootStackRouter {
  StackedRouterWeb({_i9.GlobalKey<_i9.NavigatorState>? navigatorKey})
      : super(navigatorKey);

  @override
  final Map<String, _i8.PageFactory> pagesMap = {
    HomeViewRoute.name: (routeData) {
      final args =
          routeData.argsAs<HomeViewArgs>(orElse: () => const HomeViewArgs());
      return _i8.CustomPage<dynamic>(
        routeData: routeData,
        child: _i1.HomeView(
          key: args.key,
          refresh: args.refresh,
        ),
        opaque: true,
        barrierDismissible: false,
      );
    },
    ProjectsViewRoute.name: (routeData) {
      return _i8.CustomPage<dynamic>(
        routeData: routeData,
        child: const _i2.ProjectsView(),
        opaque: true,
        barrierDismissible: false,
      );
    },
    AboutViewRoute.name: (routeData) {
      return _i8.CustomPage<dynamic>(
        routeData: routeData,
        child: const _i3.AboutView(),
        opaque: true,
        barrierDismissible: false,
      );
    },
    ContactViewRoute.name: (routeData) {
      return _i8.CustomPage<dynamic>(
        routeData: routeData,
        child: const _i4.ContactView(),
        opaque: true,
        barrierDismissible: false,
      );
    },
    ExperienceViewRoute.name: (routeData) {
      return _i8.CustomPage<dynamic>(
        routeData: routeData,
        child: const _i5.ExperienceView(),
        opaque: true,
        barrierDismissible: false,
      );
    },
    UnknownViewRoute.name: (routeData) {
      return _i8.CustomPage<dynamic>(
        routeData: routeData,
        child: const _i6.UnknownView(),
        opaque: true,
        barrierDismissible: false,
      );
    },
  };

  @override
  List<_i8.RouteConfig> get routes => [
        _i8.RouteConfig(
          HomeViewRoute.name,
          path: '/',
        ),
        _i8.RouteConfig(
          ProjectsViewRoute.name,
          path: '/projects',
        ),
        _i8.RouteConfig(
          AboutViewRoute.name,
          path: '/about',
        ),
        _i8.RouteConfig(
          ContactViewRoute.name,
          path: '/contact',
        ),
        _i8.RouteConfig(
          ExperienceViewRoute.name,
          path: '/experience',
        ),
        _i8.RouteConfig(
          UnknownViewRoute.name,
          path: '/404',
        ),
        _i8.RouteConfig(
          '*#redirect',
          path: '*',
          redirectTo: '/404',
          fullMatch: true,
        ),
      ];
}

/// generated route for
/// [_i1.HomeView]
class HomeViewRoute extends _i8.PageRouteInfo<HomeViewArgs> {
  HomeViewRoute({
    _i9.Key? key,
    bool refresh = false,
  }) : super(
          HomeViewRoute.name,
          path: '/',
          args: HomeViewArgs(
            key: key,
            refresh: refresh,
          ),
        );

  static const String name = 'HomeView';
}

class HomeViewArgs {
  const HomeViewArgs({
    this.key,
    this.refresh = false,
  });

  final _i9.Key? key;

  final bool refresh;

  @override
  String toString() {
    return 'HomeViewArgs{key: $key, refresh: $refresh}';
  }
}

/// generated route for
/// [_i2.ProjectsView]
class ProjectsViewRoute extends _i8.PageRouteInfo<void> {
  const ProjectsViewRoute()
      : super(
          ProjectsViewRoute.name,
          path: '/projects',
        );

  static const String name = 'ProjectsView';
}

/// generated route for
/// [_i3.AboutView]
class AboutViewRoute extends _i8.PageRouteInfo<void> {
  const AboutViewRoute()
      : super(
          AboutViewRoute.name,
          path: '/about',
        );

  static const String name = 'AboutView';
}

/// generated route for
/// [_i4.ContactView]
class ContactViewRoute extends _i8.PageRouteInfo<void> {
  const ContactViewRoute()
      : super(
          ContactViewRoute.name,
          path: '/contact',
        );

  static const String name = 'ContactView';
}

/// generated route for
/// [_i5.ExperienceView]
class ExperienceViewRoute extends _i8.PageRouteInfo<void> {
  const ExperienceViewRoute()
      : super(
          ExperienceViewRoute.name,
          path: '/experience',
        );

  static const String name = 'ExperienceView';
}

/// generated route for
/// [_i6.UnknownView]
class UnknownViewRoute extends _i8.PageRouteInfo<void> {
  const UnknownViewRoute()
      : super(
          UnknownViewRoute.name,
          path: '/404',
        );

  static const String name = 'UnknownView';
}

extension RouterStateExtension on _i7.RouterService {
  Future<dynamic> navigateToHomeView({
    _i9.Key? key,
    bool refresh = false,
    void Function(_i8.NavigationFailure)? onFailure,
  }) async {
    return navigateTo(
      HomeViewRoute(
        key: key,
        refresh: refresh,
      ),
      onFailure: onFailure,
    );
  }

  Future<dynamic> navigateToProjectsView(
      {void Function(_i8.NavigationFailure)? onFailure}) async {
    return navigateTo(
      const ProjectsViewRoute(),
      onFailure: onFailure,
    );
  }

  Future<dynamic> navigateToAboutView(
      {void Function(_i8.NavigationFailure)? onFailure}) async {
    return navigateTo(
      const AboutViewRoute(),
      onFailure: onFailure,
    );
  }

  Future<dynamic> navigateToContactView(
      {void Function(_i8.NavigationFailure)? onFailure}) async {
    return navigateTo(
      const ContactViewRoute(),
      onFailure: onFailure,
    );
  }

  Future<dynamic> navigateToExperienceView(
      {void Function(_i8.NavigationFailure)? onFailure}) async {
    return navigateTo(
      const ExperienceViewRoute(),
      onFailure: onFailure,
    );
  }

  Future<dynamic> navigateToUnknownView(
      {void Function(_i8.NavigationFailure)? onFailure}) async {
    return navigateTo(
      const UnknownViewRoute(),
      onFailure: onFailure,
    );
  }

  Future<dynamic> replaceWithHomeView({
    _i9.Key? key,
    bool refresh = false,
    void Function(_i8.NavigationFailure)? onFailure,
  }) async {
    return replaceWith(
      HomeViewRoute(
        key: key,
        refresh: refresh,
      ),
      onFailure: onFailure,
    );
  }

  Future<dynamic> replaceWithProjectsView(
      {void Function(_i8.NavigationFailure)? onFailure}) async {
    return replaceWith(
      const ProjectsViewRoute(),
      onFailure: onFailure,
    );
  }

  Future<dynamic> replaceWithAboutView(
      {void Function(_i8.NavigationFailure)? onFailure}) async {
    return replaceWith(
      const AboutViewRoute(),
      onFailure: onFailure,
    );
  }

  Future<dynamic> replaceWithContactView(
      {void Function(_i8.NavigationFailure)? onFailure}) async {
    return replaceWith(
      const ContactViewRoute(),
      onFailure: onFailure,
    );
  }

  Future<dynamic> replaceWithExperienceView(
      {void Function(_i8.NavigationFailure)? onFailure}) async {
    return replaceWith(
      const ExperienceViewRoute(),
      onFailure: onFailure,
    );
  }

  Future<dynamic> replaceWithUnknownView(
      {void Function(_i8.NavigationFailure)? onFailure}) async {
    return replaceWith(
      const UnknownViewRoute(),
      onFailure: onFailure,
    );
  }
}
