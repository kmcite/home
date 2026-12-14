import 'dart:convert';

import 'package:shared_database/shared_database.dart';

const pinnedPackagesKey = 'launcher.pinned_packages';

Future<List<String>> loadPinnedPackageNames() async {
  final raw = await SharedDatabase.getPreference(pinnedPackagesKey);
  if (raw == null || raw.isEmpty) {
    return [];
  }
  final decoded = jsonDecode(raw);
  if (decoded is! List) {
    return [];
  }
  return decoded.map((e) => e.toString()).toList();
}

Future<void> savePinnedPackageNames(List<String> packages) async {
  await SharedDatabase.setPreference(
    pinnedPackagesKey,
    jsonEncode(packages),
  );
}