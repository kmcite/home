import 'dart:io';

import 'package:home/main.dart';

class AppIcon extends StatelessWidget {
  final ApplicationModel app;
  final VoidCallback onTap;
  final bool isListTile;

  const AppIcon({
    required this.app,
    required this.onTap,
    this.isListTile = false,
    super.key,
  });
  Image get icon => Image.file(File(app.iconPath));

  @override
  Widget build(BuildContext context) {
    return isListTile ? _buildListTile() : _buildGridTile();
  }

  Widget _buildListTile() {
    return ListTile(
      leading: SizedBox.square(
        dimension: 40,
        child: icon,
      ),
      title: Text(app.name),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(2),
      ),
      // tileColor: Colors.black12,
    );
  }

  Widget _buildGridTile() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: FilledButton(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        onPressed: onTap,
        child: Text(
          app.name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
