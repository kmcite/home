import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:home/business/apps.dart';
import 'package:home/business/editing.dart';
import 'package:home/features/home/bottom_bar.dart';
import 'package:home/main.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final AppsCubit appsCubit = context.read();
    final AppsState appsState = context.watch<AppsCubit>().state;
    return ListenableBuilder(
      listenable: Listenable.merge([editingRM]),
      builder: (context, child) {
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
            itemCount: appsState.apps.length,
            itemBuilder: (context, index) {
              final app = appsState.apps.elementAt(index);
              return GestureDetector(
                onTap: () => appsCubit.launchApplication(app),
                child: Stack(
                  children: [
                    Container(
                      height: 120,
                      width: 150,
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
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
                    if (editingRM.value)
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: IconButton.filled(
                          onPressed: () => appsCubit.removeApplication(app),
                          icon: Icon(Icons.remove),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
