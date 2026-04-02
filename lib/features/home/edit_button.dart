import 'package:forui/forui.dart';
import 'package:home/business/editing.dart';
import 'package:home/main.dart';

class EditButton extends StatelessWidget {
  const EditButton({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: editingRM,
      builder: (context, value, child) {
        return FButton.icon(
          onPress: toggleEditing,
          child: Icon(value ? Icons.done : Icons.edit_square),
        );
      },
    );
  }
}
