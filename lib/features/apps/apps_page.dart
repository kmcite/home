import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:home/business/loading.dart';
import 'package:home/business/view_mode.dart';
import 'package:home/business/apps.dart';
import 'package:home/features/apps/app_item_view.dart';
import 'package:home/business/navigator_key.dart';
import '../../main.dart';

class AppsPage extends StatelessWidget {
  static const route = '/apps';
  const AppsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appsState = context.watch<AppsCubit>().state;
    return ListenableBuilder(
      listenable: Listenable.merge([
        viewModeRM,
        wallpaperRM,
        loadingRM,
        // appsRM,
      ]),
      builder: (context, child) => Scaffold(
        appBar: AppBar(
          title: const Text('Apps'),
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: pop,
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(
                switch (viewModeRM.value) {
                  ViewMode.grid => Icons.grid_view,
                  ViewMode.list => Icons.list,
                },
              ),
              onPressed: onToggleViewMode,
            ),
            SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: Container(
            decoration: BoxDecoration(
              image: wallpaperRM.value != null
                  ? DecorationImage(
                      image: FileImage(File(wallpaperRM.value!)),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: appsState.loading
                ? const Center(child: FCircularProgress.loader())
                : switch (viewModeRM.value) {
                    ViewMode.grid => GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                            MediaQuery.of(context).size.width ~/ 120,
                        childAspectRatio: 0.85,
                        mainAxisSpacing: 4,
                        crossAxisSpacing: 4,
                      ),
                      itemCount: appsState.apps.length,
                      itemBuilder: (context, index) => AppItemView(
                        app: appsState.apps.elementAt(index),
                      ),
                    ),
                    ViewMode.list => ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: appsState.apps.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: AppItemView(
                          app: appsState.apps.elementAt(index),
                        ),
                      ),
                    ),
                  },
          ),
        ),
      ),
    );
  }
}
