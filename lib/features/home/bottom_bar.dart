import 'package:forui/widgets/button.dart';
import 'package:home/features/home/edit_button.dart';
import 'package:home/main.dart';
import 'package:home/business/navigator_key.dart';

class BottomBar extends StatelessWidget {
  const BottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconTheme = theme.iconTheme;
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(width: 2),
          FButton.icon(
            child: Icon(Icons.apps, color: iconTheme.color),
            onPress: () => push(AppsPage()),
          ),
          const SizedBox(width: 2),

          FButton.icon(
            child: Icon(Icons.search, color: iconTheme.color),
            onPress: () => push(SearchPage()),
          ),
          const SizedBox(width: 2),
          FButton.icon(
            child: Icon(Icons.settings, color: iconTheme.color),
            onPress: () => push(SettingsPage()),
          ),
          const Spacer(),
          EditButton(),
        ],
      ),
    );
  }
}
