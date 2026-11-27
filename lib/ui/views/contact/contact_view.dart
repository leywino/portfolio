import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/wrapper.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:stacked/stacked.dart';

import 'contact_view.desktop.dart';
import 'contact_view.tablet.dart';
import 'contact_view.mobile.dart';
import 'contact_viewmodel.dart';

class ContactView extends StackedView<ContactViewModel> {
  const ContactView({super.key});

  @override
  Widget builder(
    BuildContext context,
    ContactViewModel viewModel,
    Widget? child,
  ) {
    return Wrapper(
      page: ScreenTypeLayout.builder(
        mobile: (_) => const ContactViewMobile(),
        tablet: (_) => const ContactViewTablet(),
        desktop: (_) => const ContactViewDesktop(),
      ),
    );
  }

  @override
  bool get reactive => true;

  @override
  ContactViewModel viewModelBuilder(BuildContext context) => ContactViewModel();
}
