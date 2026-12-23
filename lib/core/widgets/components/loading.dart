import 'package:material_ui/material_ui.dart';

import 'page_state_view.dart';

class Loading extends StatelessWidget {
  final String title;
  const Loading({super.key, this.title = 'Loading'});
  @override
  Widget build(BuildContext context) {
    return PageStateView(
      type: PageStateType.loading,
      title: title,
    );
  }
}
