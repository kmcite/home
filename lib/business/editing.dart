import 'package:home/main.dart';

final editingRM = ValueNotifier(false);
void toggleEditing() => editingRM.value = !editingRM.value;
