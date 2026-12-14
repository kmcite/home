import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/api/application_model.dart';
import 'package:home/api/apps_repository.dart';
import 'package:home/business/launcher_identity.dart';
import 'package:home/business/pinned_apps_store.dart';

class AppsState extends Equatable {
  final List<ApplicationModel> installed;
  final List<String> pinnedPackageNames;
  final bool loading;
  final String search;
  final bool isDefaultHome;
  final Set<String> runningAppIds;
  final bool runningAppsAccessGranted;

  const AppsState({
    required this.installed,
    required this.pinnedPackageNames,
    required this.loading,
    required this.search,
    required this.isDefaultHome,
    required this.runningAppIds,
    required this.runningAppsAccessGranted,
  });

  List<ApplicationModel> get pinnedApps {
    final byPackage = {for (final app in installed) app.packageName: app};
    return [
      for (final pkg in pinnedPackageNames)
        if (byPackage.containsKey(pkg)) byPackage[pkg]!,
    ];
  }

  List<ApplicationModel> get installedExcludingLauncher => installed
      .where((app) => !isLauncherApp(app.packageName))
      .toList();

  List<ApplicationModel> get filteredInstalled {
    final source = installedExcludingLauncher;
    if (search.isEmpty) return source;
    final query = search.toUpperCase();
    return source
        .where((app) => app.name.toUpperCase().contains(query))
        .toList();
  }

  bool get noAppsFound => search.isNotEmpty && filteredInstalled.isEmpty;

  bool isPinned(ApplicationModel app) =>
      pinnedPackageNames.contains(app.packageName);

  bool isRunning(ApplicationModel app) =>
      runningAppIds.contains(app.packageName);

  AppsState copyWith({
    List<ApplicationModel>? installed,
    List<String>? pinnedPackageNames,
    bool? loading,
    String? search,
    bool? isDefaultHome,
    Set<String>? runningAppIds,
    bool? runningAppsAccessGranted,
  }) {
    return AppsState(
      installed: installed ?? this.installed,
      pinnedPackageNames: pinnedPackageNames ?? this.pinnedPackageNames,
      loading: loading ?? this.loading,
      search: search ?? this.search,
      isDefaultHome: isDefaultHome ?? this.isDefaultHome,
      runningAppIds: runningAppIds ?? this.runningAppIds,
      runningAppsAccessGranted:
          runningAppsAccessGranted ?? this.runningAppsAccessGranted,
    );
  }

  @override
  List<Object?> get props => [
        installed,
        pinnedPackageNames,
        loading,
        search,
        isDefaultHome,
        runningAppIds,
        runningAppsAccessGranted,
      ];
}

class AppsCubit extends Cubit<AppsState> {
  AppsCubit(this.appsRepository)
      : super(
          const AppsState(
            installed: [],
            pinnedPackageNames: [],
            loading: false,
            search: '',
            isDefaultHome: false,
            runningAppIds: {},
            runningAppsAccessGranted: true,
          ),
        );

  final AppsRepository appsRepository;

  Future<void> bootstrap() async {
    emit(state.copyWith(loading: true));
    final pinned = await loadPinnedPackageNames();
    final installed = await appsRepository.getInstalledApps();
    final isHome = await appsRepository.isDefaultHome();
    emit(
      state.copyWith(
        installed: installed,
        pinnedPackageNames: pinned,
        loading: false,
        isDefaultHome: isHome,
      ),
    );
    await refreshRunningApps();
  }

  Future<void> refreshRunningApps() async {
    final access = await appsRepository.hasRunningAppsAccess();
    final running = await appsRepository.getRunningAppIds();
    emit(
      state.copyWith(
        runningAppIds: running.toSet(),
        runningAppsAccessGranted: access,
      ),
    );
  }

  Future<void> openRunningAppsAccessSettings() async {
    await appsRepository.openRunningAppsAccessSettings();
    await refreshRunningApps();
  }

  Future<void> openDefaultHomeSettings() async {
    await appsRepository.openDefaultHomeSettings();
    final isHome = await appsRepository.isDefaultHome();
    emit(state.copyWith(isDefaultHome: isHome));
  }

  Future<void> togglePin(ApplicationModel app) async {
    final packages = List<String>.from(state.pinnedPackageNames);
    if (packages.contains(app.packageName)) {
      packages.remove(app.packageName);
    } else {
      packages.add(app.packageName);
    }
    await savePinnedPackageNames(packages);
    emit(state.copyWith(pinnedPackageNames: packages));
  }

  Future<void> launchApplication(ApplicationModel app) async {
    await appsRepository.launch(app);
    await refreshRunningApps();
  }

  void search(String value) {
    emit(state.copyWith(search: value));
  }
}