import 'package:hive/hive.dart';

part 'meme.g.dart';

@HiveType(typeId: 0)
class Meme extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  late String filePath;

  @HiveField(3)
  late String fileType; // 'image', 'video', 'gif'

  @HiveField(4)
  late List<String> tags;

  @HiveField(5)
  late DateTime dateAdded;

  @HiveField(6)
  late int fileSize; // in bytes

  @HiveField(7)
  bool isFavorite;

  Meme({
    required this.id,
    required this.title,
    required this.filePath,
    required this.fileType,
    required this.tags,
    required this.dateAdded,
    required this.fileSize,
    this.isFavorite = false,
  });

  // Helper to check if meme is new (added within last 24 hours)
  bool get isNew {
    final now = DateTime.now();
    final difference = now.difference(dateAdded);
    return difference.inHours < 24;
  }

  // Format file size
  String get fileSizeFormatted {
    if (fileSize < 1024) {
      return '$fileSize B';
    }
    if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  // Get file extension
  String get fileExtension {
    return filePath.split('.').last.toUpperCase();
  }
}
