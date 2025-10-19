import 'dart:io';

import 'package:forui/forui.dart';
import 'package:home/features/apps/app_icon.dart';
import '../../main.dart';

class AppsSpark extends Spark {
  late AppsRepository appsRepository = of();
  List<ApplicationModel> applications = [];
  bool loading = false;
  ViewMode viewMode = ViewMode.grid;

  Future<void> onLoad() async {
    loading = true;
    notifyListeners();
    applications = await appsRepository.getInstalledApps();
    loading = false;
    notifyListeners();
  }

  late final launch = appsRepository.launch;

  void toggleViewMode() {
    viewMode = viewMode == ViewMode.grid ? ViewMode.list : ViewMode.grid;
    notifyListeners();
  }

  bool contains(ApplicationModel app) {
    return applications.contains(app);
  }

  void onAppRemoved(ApplicationModel app) {
    applications.remove(app);
    notifyListeners();
  }

  void onAppAdded(ApplicationModel app) {
    applications.add(app);
    notifyListeners();
  }

  String? wallpaperPath;
}

enum ViewMode { grid, list }

class AppsPage extends Feature<AppsSpark> {
  static const route = '/apps';
  const AppsPage({super.key});

  @override
  AppsSpark create() => AppsSpark();

  @override
  Widget build(BuildContext context, spark) {
    return FScaffold(
      header: FHeader(
        title: const Text('Apps'),
        // leading: IconButton(
        //   icon: Icon(Icons.arrow_back),
        //   onPressed: navigator.back,
        // ),
        // centerTitle: true,
        suffixes: [
          IconButton(
            icon: Icon(
              spark.viewMode == ViewMode.grid ? Icons.grid_view : Icons.list,
            ),
            onPressed: spark.toggleViewMode,
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            image: spark.wallpaperPath != null
                ? DecorationImage(
                    image: FileImage(File(spark.wallpaperPath!)),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: spark.loading
              ? const Center(child: FCircularProgress.loader())
              : switch (spark.viewMode) {
                  ViewMode.grid => GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: MediaQuery.of(context).size.width ~/ 120,
                      childAspectRatio: 0.85,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                    ),
                    itemCount: spark.applications.length,
                    itemBuilder: (context, index) => AppItemView(
                      app: spark.applications[index],
                      mode: spark.viewMode,
                    ),
                  ),
                  ViewMode.list => ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: spark.applications.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: AppItemView(
                        app: spark.applications[index],
                        mode: spark.viewMode,
                      ),
                    ),
                  ),
                },
        ),
      ),
    );
  }
}

class AppItemSpark extends Spark {
  late AppsRepository appsRepository = of();
  List<ApplicationModel> apps = [];
  final ApplicationModel app;
  final ViewMode mode;

  AppItemSpark({required this.app, required this.mode});
  bool contains() {
    return apps.contains(app);
  }

  void onAppLaunched() {}

  void removeApp() {
    apps.remove(app);
    notifyListeners();
  }

  void addApp() {
    apps.add(app);
    notifyListeners();
  }
}

class AppItemView extends Feature<AppItemSpark> {
  final ApplicationModel app;
  final ViewMode mode;
  const AppItemView({super.key, required this.app, required this.mode});

  @override
  Widget build(BuildContext context, spark) {
    return Stack(
      children: [
        AppIcon(
          app: spark.app,
          onTap: spark.onAppLaunched,
          isListTile: spark.mode == ViewMode.list,
        ),
        Positioned(
          left: 8,
          bottom: 8,
          child: IconButton.filledTonal(
            onPressed: () {
              if (spark.contains()) {
                spark.removeApp();
              }
              spark.addApp();
            },
            icon: spark.contains()
                ? Icon(Icons.done, color: Colors.green)
                : Icon(
                    Icons.add_to_photos_sharp,
                    color: Colors.red,
                  ),
          ),
        ),
      ],
    );
  }

  @override
  AppItemSpark create() => AppItemSpark(
    app: app,
    mode: mode,
  );
}
