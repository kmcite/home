import 'package:home/all_apps/home/home_rm.dart';
import 'package:home/main.dart';

class BottomBar extends StatelessWidget {
  const BottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconTheme = theme.iconTheme;
    return BottomAppBar(
      color: settingsRM.settings.color,
      elevation: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          IconButton(
            icon: Icon(
              Icons.apps,
              color: iconTheme.color,
            ),
            onPressed: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, animation, __) {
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
          IconButton(
            icon: Icon(
              Icons.search,
              color: iconTheme.color,
            ),
            onPressed: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, animation, __) {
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
          IconButton(
            icon: Icon(
              Icons.settings,
              color: iconTheme.color,
            ),
            onPressed: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, animation, __) {
                    return FadeTransition(
                      opacity: animation,
                      child: SettingsPage(),
                    );
                  },
                  transitionDuration: const Duration(milliseconds: 500),
                ),
              );
            },
          ),
          Spacer(),
          IconButton(
            onPressed: homeRM.toggleEdit,
            icon: Icon(homeRM.edit ? Icons.done : Icons.edit_square),
          )
        ],
      ),
    );
  }
}
