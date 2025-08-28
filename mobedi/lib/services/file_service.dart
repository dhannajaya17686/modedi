import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/file_model.dart';

class FileService {
  static const String _appFolderName = 'KotlinTextEditor';

  Future<Directory> get _appDirectory async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final appDir = Directory('${appDocDir.path}/$_appFolderName');
    if (!await appDir.exists()) {
      await appDir.create(recursive: true);
    }
    return appDir;
  }

  Future<FileModel> createNewFile(String name, String extension) async {
    final fileName = name.endsWith(extension) ? name : '$name$extension';
    return FileModel(
      name: fileName,
      content: '',
      extension: extension,
      lastModified: DateTime.now(),
    );
  }

  Future<void> saveFile(FileModel file) async {
    final appDir = await _appDirectory;
    final filePath = '${appDir.path}/${file.name}';
    final fileObj = File(filePath);
    
    await fileObj.writeAsString(file.content);
    file.path = filePath;
    file.lastModified = DateTime.now();
    file.isModified = false;
  }

  Future<FileModel> openFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('File not found');
    }

    final content = await file.readAsString();
    final fileName = file.path.split('/').last;
    final extension = '.${fileName.split('.').last}';

    return FileModel(
      path: filePath,
      name: fileName,
      content: content,
      extension: extension,
      lastModified: await file.lastModified(),
    );
  }

  Future<List<FileModel>> getRecentFiles() async {
    final appDir = await _appDirectory;
    final files = await appDir.list().where((entity) => entity is File).toList();
    
    return Future.wait(files.map((file) async {
      final fileEntity = file as File;
      final fileName = fileEntity.path.split('/').last;
      final extension = '.${fileName.split('.').last}';
      final content = await fileEntity.readAsString();
      
      return FileModel(
        path: fileEntity.path,
        name: fileName,
        content: content,
        extension: extension,
        lastModified: await fileEntity.lastModified(),
      );
    }));
  }

  Future<void> autoSave(FileModel file) async {
    if (file.isModified && file.path != null) {
      await saveFile(file);
    }
  }
}