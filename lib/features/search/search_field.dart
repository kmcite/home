import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/business/apps.dart';
import 'package:home/main.dart';

class SearchField extends StatelessWidget {
  const SearchField({super.key});

  @override
  Widget build(BuildContext context) {

    final appsState = context.watch<AppsCubit>().state;
    final appsCubit = context.read<AppsCubit>();
    return Padding(
      padding: const EdgeInsets.all(8),
      child: TextFormField(
        initialValue: appsState.search,
        onChanged: appsCubit.search,
        decoration: InputDecoration(
          hintText: 'Search...',
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          prefixIcon: const Icon(Icons.search),
        ),
      ),
    );
  }
}
