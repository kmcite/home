import 'package:home/main.dart';

class AppIcon extends UI {
  final String label;
  final VoidCallback onTap;
  final bool isListTile;

  const AppIcon({
    required this.label,
    required this.onTap,
    this.isListTile = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return isListTile ? _buildListTile() : _buildGridTile();
  }

  Widget _buildListTile() {
    return ListTile(
      // leading: SizedBox.square(
      //   dimension: 40,
      //   child: icon,
      // ),
      title: Text(label),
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
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
