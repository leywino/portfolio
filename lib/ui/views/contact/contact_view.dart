import 'package:flutter/material.dart';
import 'package:personal_portfolio/ui/views/coming_soon.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:stacked/stacked.dart';

// import 'contact_view.desktop.dart';
// import 'contact_view.tablet.dart';
// import 'contact_view.mobile.dart';
import 'contact_viewmodel.dart';

class ContactView extends StackedView<ContactViewModel> {
  const ContactView({super.key});

  @override
  Widget builder(
    BuildContext context,
    ContactViewModel viewModel,
    Widget? child,
  ) {
    return ScreenTypeLayout.builder(
      // mobile: (_) => const ContactViewMobile(),
      // tablet: (_) => const ContactViewTablet(),
      // desktop: (_) => const ContactViewDesktop(),
      mobile: (_) => const ComingSoon(),
      tablet: (_) => const ComingSoon(),
      desktop: (_) => const ComingSoon(),
    );
  }

  @override
  ContactViewModel viewModelBuilder(BuildContext context) => ContactViewModel();
}
