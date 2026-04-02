import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/main.dart';

class AppsState extends Equatable {
  final Iterable<ApplicationModel> apps;

  final bool loading;
  final String search;
  const AppsState({
    required this.apps,
    required this.loading,
    required this.search,
  });

  Iterable<ApplicationModel> get searchedApps {
    return search.isEmpty
        ? apps
        : apps.where(
            (app) => app.name.toUpperCase().contains(search.toUpperCase()),
          );
  }

  bool get noAppsFound => !apps.any(
    (app) => app.name.toUpperCase().contains(search.toUpperCase()),
  );

  AppsState copyWith({
    List<ApplicationModel>? apps,
    bool? loading,
    String? search,
  }) {
    return AppsState(
      apps: apps ?? this.apps,
      loading: loading ?? this.loading,
      search: search ?? this.search,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'apps': apps.map((x) => x.toJson()).toList(),
      'loading': loading,
      'search': search,
    };
  }

  factory AppsState.fromJson(Map<String, dynamic> json) {
    return AppsState(
      apps: List<ApplicationModel>.from(
        json['apps']?.map((x) => ApplicationModel.fromJson(x)),
      ),
      loading: json['loading'],
      search: json['search'],
    );
  }

  @override
  String toString() =>
      '''AppsState(apps: $apps, loading: $loading, search: $search)''';

  @override
  List<Object?> get props => [apps, loading, search];
}

class AppsCubit extends Cubit<AppsState> {
  final AppsRepository appsRepository;
  AppsCubit(this.appsRepository)
    : super(
        AppsState(
          apps: [],
          loading: false,
          search: '',
        ),
      );
  bool contains(ApplicationModel app) {
    return state.apps.contains(app);
  }

  void addApplication(ApplicationModel app) {}
  Future<void> loadApplications() async {
    emit(state.copyWith(loading: true));
    final apps = await appsRepository.getInstalledApps();
    emit(state.copyWith(apps: apps.toList(), loading: false));
  }

  Future<void> removeApplication(ApplicationModel app) async {
    emit(state.copyWith(loading: true));
    final apps = await appsRepository.getInstalledApps();
    emit(
      state.copyWith(
        apps: apps
            .where((inApp) => inApp.packageName != app.packageName)
            .toList(),
        loading: false,
      ),
    );
  }

  Future<void> launchApplication(ApplicationModel app) async {
    await appsRepository.launch(app);
  }

  void search(String search) {
    emit(state.copyWith(search: search));
  }
}
