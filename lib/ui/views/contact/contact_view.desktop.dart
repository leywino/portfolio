import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/coming_soon.dart';
import 'package:stacked/stacked.dart';

import 'contact_viewmodel.dart';

class ContactViewDesktop extends ViewModelWidget<ContactViewModel> {
  const ContactViewDesktop({super.key});

  @override
  Widget build(BuildContext context, ContactViewModel viewModel) {
    return const ComingSoon();
  }
}
