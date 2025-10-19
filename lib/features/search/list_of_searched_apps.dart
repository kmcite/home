import 'package:home/main.dart';

class ListOfSearchedAppsSpark extends Spark {
  List<ApplicationModel> appsToShow = [];
  void onApplicationLaunched(ApplicationModel app) {}
}

class ListOfSearchedApps extends Feature<ListOfSearchedAppsSpark> {
  const ListOfSearchedApps({super.key});

  @override
  ListOfSearchedAppsSpark create() => ListOfSearchedAppsSpark();

  @override
  Widget build(BuildContext context, ListOfSearchedAppsSpark spark) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: spark.appsToShow.length,
      itemBuilder: (context, index) {
        final app = spark.appsToShow.elementAt(index);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: ElevatedButton(
            onPressed: () => spark.onApplicationLaunched(app),
            child: Text(app.name),
          ),
        );
      },
    );
  }
}
