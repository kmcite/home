class ApplicationModel {
  final String name;
  final String packageName;
  final String version;

  ApplicationModel({
    this.name = '',
    this.packageName = '',
    this.version = '',
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApplicationModel &&
          runtimeType == other.runtimeType &&
          packageName == other.packageName;

  @override
  int get hashCode => packageName.hashCode;

  Map<String, dynamic> toJson() {
    return {
      'packageName': packageName,
      'version': version,
      'name': name,
    };
  }

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      packageName: json['packageName'] ?? '',
      version: json['version'] ?? '',
      name: json['name'] ?? '',
    );
  }
}
