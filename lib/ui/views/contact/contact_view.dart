import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/contact/widgets/contact_content.dart';
import 'package:personal_portfolio/ui/views/wrapper.dart';
import 'package:stacked/stacked.dart';

import 'contact_viewmodel.dart';

class ContactView extends StackedView<ContactViewModel> {
  const ContactView({super.key});

  @override
  Widget builder(
    BuildContext context,
    ContactViewModel viewModel,
    Widget? child,
  ) {
    return Wrapper(page: ContactContent(viewModel: viewModel));
  }

  @override
  bool get reactive => true;

  @override
  ContactViewModel viewModelBuilder(BuildContext context) => ContactViewModel();
}
