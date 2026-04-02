import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/business/apps.dart';
import 'package:home/main.dart';

class ListOfSearchedApps extends StatelessWidget {
  const ListOfSearchedApps({super.key});

  @override
  Widget build(BuildContext context) {
    final AppsCubit appsCubit = context.read();
    final AppsState appsState = context.watch<AppsCubit>().state;
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: appsState.apps.length,
      itemBuilder: (context, index) {
        final app = appsState.apps.elementAt(index);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: ElevatedButton(
            onPressed: () => appsCubit.launchApplication(app),
            child: Text(app.name),
          ),
        );
      },
    );
  }
}
