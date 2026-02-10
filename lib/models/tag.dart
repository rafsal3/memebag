import 'package:hive/hive.dart';

part 'tag.g.dart';

@HiveType(typeId: 1)
class Tag extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  String emoji;

  @HiveField(3)
  int color; // Color value as int

  @HiveField(4)
  bool isFavorite;

  @HiveField(5)
  int memeCount;

  Tag({
    required this.id,
    required this.name,
    this.emoji = '🏷️',
    this.color = 0xFF00BCD4, // Default cyan color
    this.isFavorite = false,
    this.memeCount = 0,
  });

  // Get display name with emoji
  String get displayName => '$emoji $name';
}
