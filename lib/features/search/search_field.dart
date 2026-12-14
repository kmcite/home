import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/business/apps.dart';
import 'package:home/features/launcher/launcher_surface.dart';

class AppsSearchField extends StatelessWidget {
  const AppsSearchField({
    super.key,
    required this.controller,
    required this.focusNode,
  });

  final TextEditingController controller;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    final appsCubit = context.read<AppsCubit>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          return TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: appsCubit.search,
            style: const TextStyle(color: Colors.white),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search apps…',
              hintStyle: const TextStyle(color: Colors.white54),
              filled: true,
              fillColor: LauncherSurface.fill(0.12),
              border: OutlineInputBorder(
                borderRadius: LauncherSurface.borderRadius,
                borderSide: LauncherSurface.border,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: LauncherSurface.borderRadius,
                borderSide: LauncherSurface.border,
              ),
              focusedBorder: const OutlineInputBorder(
                borderRadius: LauncherSurface.borderRadius,
                borderSide: BorderSide(color: Colors.white54),
              ),
              prefixIcon: const Icon(Icons.search, color: Colors.white70),
              suffixIcon: value.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        controller.clear();
                        appsCubit.search('');
                      },
                      icon: const Icon(Icons.clear, color: Colors.white70),
                    ),
            ),
          );
        },
      ),
    );
  }
}