import 'package:forui/forui.dart';
import 'package:home/features/home/bottom_bar.dart';
import 'package:home/main.dart';

class HomeSpark extends Spark {
  late final appsRepository = of<AppsRepository>();
  List<ApplicationModel> apps = [];
  bool loading = true;
  bool edit = false;

  Future<void> onApplicationRemoved(ApplicationModel app) async {
    apps.remove(app);
    notifyListeners();
  }

  Future<void> loadApps() async {
    loading = true;
    notifyListeners();
    apps = await appsRepository.getInstalledApps();
    loading = false;
    notifyListeners();
  }

  Future<void> launch(ApplicationModel app) async {
    await appsRepository.launch(app);
    notifyListeners();
  }

  MaterialColor color = Colors.blue;
}

class HomeView extends Feature<HomeSpark> {
  static const route = '/';

  const HomeView({super.key});
  @override
  HomeSpark create() {
    return HomeSpark()..loadApps();
  }

  @override
  Widget build(BuildContext context, HomeSpark spark) {
    return FScaffold(
      header: FHeader.nested(
        title: const Text('Home'),
      ),
      footer: BottomBar(),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 1.1,
        ),
        itemCount: spark.apps.length,
        itemBuilder: (context, index) {
          final app = spark.apps.elementAt(index);
          return GestureDetector(
            onTap: () => spark.launch(app),
            child: Stack(
              children: [
                Container(
                  height: 120,
                  width: 150,
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: spark.color.shade300,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      app.name.toString(),
                      style: TextStyle(color: Theme.of(context).primaryColor),
                    ),
                  ),
                ),
                if (spark.edit)
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: IconButton.filled(
                      onPressed: () => spark.onApplicationRemoved(app),
                      icon: Icon(Icons.remove),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
