import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class FileService {
  static const _uuid = Uuid();

  // Get app's document directory
  static Future<Directory> getAppDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final memesDir = Directory('${appDir.path}/memes');

    if (!await memesDir.exists()) {
      await memesDir.create(recursive: true);
    }

    return memesDir;
  }

  // Copy file from gallery to app directory
  static Future<String> copyFileToAppDirectory(String sourcePath) async {
    final sourceFile = File(sourcePath);
    final appDir = await getAppDirectory();

    // Generate unique filename
    final extension = sourcePath.split('.').last;
    final newFileName = '${_uuid.v4()}.$extension';
    final newPath = '${appDir.path}/$newFileName';

    // Copy file
    await sourceFile.copy(newPath);

    return newPath;
  }

  // Delete file
  static Future<void> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Error deleting file: $e');
    }
  }

  // Get file size
  static Future<int> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.length();
      }
    } catch (e) {
      print('Error getting file size: $e');
    }
    return 0;
  }

  // Check if file exists
  static Future<bool> fileExists(String filePath) async {
    final file = File(filePath);
    return await file.exists();
  }
}
