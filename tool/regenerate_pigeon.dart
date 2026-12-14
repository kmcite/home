// ignore_for_file: avoid_print
//
// Regenerate Pigeon bindings after editing pigeons/launcher_api.dart:
//   dart run tool/regenerate_pigeon.dart

import 'dart:io';

void main() {
  final result = Process.runSync(
    'dart',
    ['run', 'pigeon', '--input', 'pigeons/launcher_api.dart'],
    workingDirectory: Directory.current.path,
  );
  stdout.write(result.stdout);
  stderr.write(result.stderr);
  if (result.exitCode != 0) {
    exit(result.exitCode);
  }
  print('Pigeon bindings regenerated.');
}