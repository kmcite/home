class ApplicationModel {
  final String name;
  final String packageName;
  final String version;
  final String iconPath;

  ApplicationModel({
    required this.name,
    required this.packageName,
    this.version = '',
    this.iconPath = '',
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      name: json['name'] ?? '',
      packageName: json['packageName'] ?? '',
      version: json['version'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'packageName': packageName,
        'version': version,
      };
}
