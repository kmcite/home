import 'package:home/all_apps/apps/apps_rm.dart';
import 'package:home/all_apps/home/bottom_bar.dart';
import 'package:home/all_apps/home/home_rm.dart';
import 'package:home/main.dart';

class HomePage extends UI {
  static const route = '/';

  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        centerTitle: true,
      ),
      body: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 1.1,
        ),
        itemCount: homeRM.apps.length,
        itemBuilder: (context, index) {
          final app = homeRM.apps.elementAt(index);
          return GestureDetector(
            onTap: () => appsRM.launch(app),
            child: Stack(
              children: [
                Container(
                  height: 120,
                  width: 150,
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: settingsRM.settings.color.shade300,
                    borderRadius: BorderRadius.circular(0),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      app.name.toString(),
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                ),
                if (homeRM.edit)
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: IconButton.filled(
                      onPressed: () => homeRM.removeApp(app),
                      icon: Icon(Icons.remove),
                    ),
                  )
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomBar(),
    );
  }
}
