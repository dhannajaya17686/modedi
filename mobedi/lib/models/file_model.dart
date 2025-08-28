class FileModel {
  String? path;
  String name;
  String content;
  String extension;
  DateTime lastModified;
  bool isModified;

  FileModel({
    this.path,
    required this.name,
    required this.content,
    required this.extension,
    required this.lastModified,
    this.isModified = false,
  });

  bool get isKotlinFile => extension.toLowerCase() == '.kt';
  bool get isJavaFile => extension.toLowerCase() == '.java';
  bool get isPythonFile => extension.toLowerCase() == '.py';

  Map<String, dynamic> toJson() => {
    'path': path,
    'name': name,
    'content': content,
    'extension': extension,
    'lastModified': lastModified.toIso8601String(),
    'isModified': isModified,
  };

  factory FileModel.fromJson(Map<String, dynamic> json) => FileModel(
    path: json['path'],
    name: json['name'],
    content: json['content'],
    extension: json['extension'],
    lastModified: DateTime.parse(json['lastModified']),
    isModified: json['isModified'] ?? false,
  );
}