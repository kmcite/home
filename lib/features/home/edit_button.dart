import 'package:forui/forui.dart';
import 'package:home/main.dart';

class EditButtonSpark extends Spark {
  bool edit = false;
  void toggleEdit() {
    edit = !edit;
    notifyListeners();
  }
}

class EditButton extends Feature<EditButtonSpark> {
  const EditButton({super.key});
  @override
  Widget build(BuildContext context, EditButtonSpark spark) {
    return FButton.icon(
      onPress: spark.toggleEdit,
      child: Icon(spark.edit ? Icons.done : Icons.edit_square),
    );
  }

  @override
  EditButtonSpark create() => EditButtonSpark();
}
