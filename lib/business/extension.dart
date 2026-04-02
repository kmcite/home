import 'package:flutter/material.dart';

extension X on State {
  void notify([VoidCallback? fn]) {
    // ignore: invalid_use_of_protected_member
    if (mounted) setState(fn ?? () {});
  }
}
