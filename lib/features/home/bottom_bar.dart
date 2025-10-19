import 'package:forui/widgets/button.dart';
import 'package:home/features/home/edit_button.dart';
import 'package:home/main.dart';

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
            onPress: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, animation, _) {
                    return FadeTransition(
                      opacity: animation,
                      child: AppsPage(),
                    );
                  },
                  transitionDuration: const Duration(milliseconds: 500),
                ),
              );
            },
          ),
          const SizedBox(width: 2),

          FButton.icon(
            child: Icon(Icons.search, color: iconTheme.color),
            onPress: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, animation, _) {
                    return FadeTransition(
                      opacity: animation,
                      child: SearchPage(),
                    );
                  },
                  transitionDuration: const Duration(milliseconds: 500),
                ),
              );
            },
          ),
          const SizedBox(width: 2),
          FButton.icon(
            child: Icon(Icons.settings, color: iconTheme.color),
            onPress: () {
              // Navigator.push(
              //   context,
              //   PageRouteBuilder(
              //     pageBuilder: (_, animation, _) {
              //       return FadeTransition(
              //         opacity: animation,
              //         child: SettingsPage(),
              //       );
              //     },
              //     transitionDuration: const Duration(milliseconds: 500),
              //   ),
              // );
              navigator.to(SettingsPage());
            },
          ),
          const Spacer(),
          EditButton(),
        ],
      ),
    );
  }
}
