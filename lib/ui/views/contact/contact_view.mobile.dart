import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/contact/widgets/contact_content.dart';
import 'package:stacked/stacked.dart';

import 'contact_viewmodel.dart';

class ContactViewMobile extends ViewModelWidget<ContactViewModel> {
  const ContactViewMobile({super.key});

  @override
  Widget build(BuildContext context, ContactViewModel viewModel) {
    return ContactContent(
      viewModel: viewModel,
      horizontalPadding: screenWidth(context) * 0.05,
      topPadding: s120,
    );
  }
}
