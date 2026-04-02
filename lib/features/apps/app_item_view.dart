import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/business/apps.dart';
import 'package:home/business/view_mode.dart';
import 'package:home/features/apps/app_icon.dart';
import 'package:home/main.dart';

class AppItemView extends StatelessWidget {
  final ApplicationModel app;
  const AppItemView({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    final appsCubit = context.read<AppsCubit>();
    // final appsState = context.watch<AppsCubit>().state;

    return Stack(
      children: [
        AppIcon(
          app: app,
          onTap: () => appsRepository.launch(app),
          isListTile: viewModeRM.value == ViewMode.list,
        ),
        Positioned(
          left: 8,
          bottom: 8,
          child: IconButton.filledTonal(
            onPressed: () {
              if (appsCubit.contains(app)) {
                appsCubit.removeApplication(app);
              }
              appsCubit.addApplication(app);
            },
            icon: appsCubit.contains(app)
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
}
