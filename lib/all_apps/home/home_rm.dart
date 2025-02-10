import 'package:home/main.dart';

final homeRM = HomeRM();

class HomeRM {
  /// 1
  final appsRM = RM.inject(homeRepository.load);
  List<ApplicationModel> get apps => appsRM.state;

  void addApp(ApplicationModel app) async {
    await homeRepository.save(List.of(apps)..add(app));
    await appsRM.refresh();
  }

  void removeApp(ApplicationModel app) async {
    await homeRepository.save(List.of(apps)..remove(app));
    await appsRM.refresh();
  }

  bool isAddedToHome(ApplicationModel appModel) => apps.contains(appModel);

  /// 2
  final editRM = RM.inject(() => false);
  bool get edit => editRM.state;
  late final toggleEdit = editRM.toggle;
}
