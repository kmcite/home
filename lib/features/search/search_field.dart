import 'package:home/main.dart';

class SearchFieldSpark extends Spark {
  String search = '';
  void onSearched(String value) {
    search = value;
    notifyListeners();
  }
}

class SearchField extends Feature<SearchFieldSpark> {
  const SearchField({super.key});

  @override
  SearchFieldSpark create() => SearchFieldSpark();

  @override
  Widget build(BuildContext context, SearchFieldSpark spark) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: TextField(
        onChanged: spark.onSearched,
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
