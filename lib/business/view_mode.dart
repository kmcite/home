import 'package:home/main.dart';

final viewModeRM = ValueNotifier(ViewMode.grid);

enum ViewMode { grid, list }

void onToggleViewMode() {
  viewModeRM.value = viewModeRM.value == ViewMode.grid
      ? ViewMode.list
      : ViewMode.grid;
}

void onViewModeChanged(ViewMode? viewMode) {
  viewModeRM.value = viewMode!;
}
