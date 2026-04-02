import 'package:flutter/material.dart';

final navigatorKey = GlobalKey<NavigatorState>(debugLabel: 'Navigator');

Future<T?> push<T extends Object?>(Widget page) async {
  return navigatorKey.currentState?.push(
    MaterialPageRoute(builder: (_) => page),
  );
}

void pop<T extends Object?>([T? result]) {
  return navigatorKey.currentState?.pop(result);
}

Future<T?> pushDialog<T>(Widget dialog) {
  return showDialog<T>(
    context: navigatorKey.currentContext!,
    builder: (_) => dialog,
  );
}
