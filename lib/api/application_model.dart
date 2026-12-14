class ApplicationModel {
  final String name;
  final String packageName;
  final String iconPath;

  const ApplicationModel({
    required this.name,
    required this.packageName,
    this.iconPath = '',
  });

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ApplicationModel && packageName == other.packageName;
  }

  @override
  int get hashCode => packageName.hashCode;
}