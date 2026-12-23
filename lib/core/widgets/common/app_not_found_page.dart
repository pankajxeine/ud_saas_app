import 'package:material_ui/material_ui.dart';
import 'package:ud_sass_app/core/navigation/app_navigation.dart';
import '../components/page_state_view.dart';
import 'app_page_frame.dart';

class AppNotFoundPage extends StatelessWidget {
  const AppNotFoundPage({super.key, required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => AppPageFrame(
    child: PageStateView(
      type: PageStateType.empty,
      icon: Icons.search_off_outlined,
      title: title,
      action: TextButton(
        onPressed: () => context.go('/'),
        child: const Text('Return to control panel'),
      ),
    ),
  );
}
