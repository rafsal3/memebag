import 'dart:io';

class FileUtils {
  // Detect file type based on extension
  static String detectFileType(String path) {
    final extension = path.split('.').last.toLowerCase();

    if (extension == 'gif') return 'gif';

    if (['jpg', 'jpeg', 'png', 'webp', 'bmp'].contains(extension)) {
      return 'image';
    }

    if (['mp4', 'mov', 'avi', 'mkv', 'webm'].contains(extension)) {
      return 'video';
    }

    return 'image'; // default
  }

  // Get file size
  static Future<int> getFileSize(String path) async {
    final file = File(path);
    if (await file.exists()) {
      return await file.length();
    }
    return 0;
  }

  // Check if file exists
  static Future<bool> fileExists(String path) async {
    final file = File(path);
    return await file.exists();
  }
}
