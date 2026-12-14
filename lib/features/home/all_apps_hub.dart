import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/business/apps.dart';
import 'package:home/features/launcher/launcher_app_icon.dart';
import 'package:home/features/launcher/launcher_app_row.dart';
import 'package:home/features/home/launcher_settings_button.dart';
import 'package:home/features/search/search_field.dart';

class AllAppsHub extends StatefulWidget {
  const AllAppsHub({super.key, required this.isVisible});

  final bool isVisible;

  @override
  AllAppsHubState createState() => AllAppsHubState();
}

class AllAppsHubState extends State<AllAppsHub> with WidgetsBindingObserver {
  Timer? _refreshTimer;
  final FocusNode _searchFocus = FocusNode();
  late final TextEditingController _searchController;

  AppsCubit get _cubit => context.read<AppsCubit>();

  void focusSearch() {
    _searchFocus.requestFocus();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _searchController = TextEditingController(text: _cubit.state.search);
    if (widget.isVisible) {
      _startPolling();
    }
  }

  @override
  void didUpdateWidget(covariant AllAppsHub oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !oldWidget.isVisible) {
      _startPolling();
    } else if (!widget.isVisible && oldWidget.isVisible) {
      _stopPolling();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopPolling();
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.isVisible) {
      _cubit.refreshRunningApps();
    }
  }

  void _startPolling() {
    _cubit.refreshRunningApps();
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _cubit.refreshRunningApps(),
    );
  }

  void _stopPolling() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  void _syncSearchField(String query) {
    if (_searchController.text != query) {
      _searchController.text = query;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AppsCubit, AppsState>(
      listenWhen: (previous, current) => previous.search != current.search,
      listener: (context, state) => _syncSearchField(state.search),
      builder: (context, state) {
        if (state.loading) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }

        final apps = state.search.isEmpty
            ? state.installedExcludingLauncher
            : state.filteredInstalled;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      'All apps',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  const Spacer(),
                  const LauncherSettingsButton(),
                ],
              ),
            ),
            AppsSearchField(
              controller: _searchController,
              focusNode: _searchFocus,
            ),
            if (!state.runningAppsAccessGranted)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Material(
                  color: Colors.amber.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  child: ListTile(
                    dense: true,
                    title: const Text(
                      'Allow usage access to show running apps',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                    trailing: TextButton(
                      onPressed: _cubit.openRunningAppsAccessSettings,
                      child: const Text('Open settings'),
                    ),
                  ),
                ),
              ),
            if (state.noAppsFound)
              const Expanded(
                child: Center(
                  child: Text(
                    'No apps found.',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              )
            else if (apps.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    'No apps installed.',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: apps.length,
                  itemBuilder: (context, index) {
                    final app = apps[index];
                    final pinned = state.isPinned(app);
                    final running = state.isRunning(app);
                    return LauncherAppRow(
                      leading: LauncherAppIcon(app: app),
                      title: app.name,
                      isRunning: running,
                      onTap: () => _cubit.launchApplication(app),
                      trailing: IconButton(
                        tooltip: pinned ? 'Remove from Start' : 'Add to Start',
                        onPressed: () => _cubit.togglePin(app),
                        icon: Icon(
                          pinned ? Icons.push_pin : Icons.push_pin_outlined,
                          color: pinned ? Colors.amber : Colors.white70,
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}