import 'dart:io';

import 'package:home/all_apps/apps/app_icon.dart';
import 'package:home/all_apps/apps/apps_rm.dart';
import 'package:home/all_apps/home/home_rm.dart';
import '../../main.dart';

class AppsPage extends UI {
  static const route = '/apps';
  const AppsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Apps'),
        leading: SizedBox(),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Container(
          decoration: _buildBackgroundDecoration(),
          child: _buildAppsList(context),
        ),
      ),
    );
  }

  BoxDecoration _buildBackgroundDecoration() {
    return BoxDecoration(
      image: settingsRM.settings.wallpaperPath != null
          ? DecorationImage(
              image: FileImage(
                File(settingsRM.settings.wallpaperPath!),
              ),
              fit: BoxFit.cover,
            )
          : null,
    );
  }

  Widget _buildAppsList(BuildContext context) {
    if (appsRM.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final bool isGrid = appsRM.viewMode == ViewMode.grid;
    return isGrid ? _buildGridView(context) : _buildListView();
  }

  Widget _buildGridView(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width ~/ 120,
        childAspectRatio: 0.85,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemCount: appsRM.applications.length,
      itemBuilder: (context, index) => _buildAppItem(index, true),
    );
  }

  Widget _buildListView() {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: appsRM.applications.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: _buildAppItem(index, false),
      ),
    );
  }

  Widget _buildAppItem(int index, bool isGrid) {
    final app = appsRM.applications[index];
    return Stack(
      children: [
        AppIcon(
          label: app.name,
          onTap: () => appsRM.launch(app),
          isListTile: !isGrid,
        ),
        Positioned(
          left: 8,
          bottom: 8,
          child: IconButton.filledTonal(
            onPressed: () {
              if (homeRM.isAddedToHome(app)) {
                homeRM.removeApp(app);
              }
              homeRM.addApp(app);
            },
            icon: homeRM.isAddedToHome(app)
                ? Icon(Icons.done, color: Colors.green)
                : Icon(Icons.add_to_photos_sharp, color: Colors.red),
          ),
        )
      ],
    );
  }
}
