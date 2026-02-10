import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/tag.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';

class TagProvider with ChangeNotifier {
  final DatabaseService _dbService;
  static const _uuid = Uuid();

  List<Tag> _tags = [];

  TagProvider(this._dbService) {
    loadTags();
  }

  List<Tag> get tags => _tags;
  List<Tag> get favoriteTags => _tags.where((tag) => tag.isFavorite).toList();
  List<Tag> get libraryTags => _tags.where((tag) => !tag.isFavorite).toList();
  int get totalTags => _tags.length;

  // Load all tags from database
  void loadTags() {
    _tags = _dbService.getAllTags();
    notifyListeners();
  }

  // Create new tag
  Future<void> createTag({
    required String name,
    String emoji = '🏷️',
    int? color,
  }) async {
    // Check if tag already exists
    if (_tags.any((tag) => tag.name.toLowerCase() == name.toLowerCase())) {
      debugPrint('Tag already exists: $name');
      return;
    }

    final tag = Tag(
      id: _uuid.v4(),
      name: name,
      emoji: emoji,
      color: color ?? _getRandomTagColor(),
    );

    await _dbService.addTag(tag);
    loadTags();
  }

  // Update tag
  Future<void> updateTag(
    Tag tag, {
    String? name,
    String? emoji,
    int? color,
    bool? isFavorite,
  }) async {
    if (name != null) tag.name = name;
    if (emoji != null) tag.emoji = emoji;
    if (color != null) tag.color = color;
    if (isFavorite != null) tag.isFavorite = isFavorite;

    await _dbService.updateTag(tag);
    loadTags();
  }

  // Delete tag
  Future<void> deleteTag(Tag tag) async {
    await _dbService.deleteTag(tag);
    loadTags();
  }

  // Toggle favorite
  Future<void> toggleFavorite(Tag tag) async {
    tag.isFavorite = !tag.isFavorite;
    await _dbService.updateTag(tag);
    loadTags();
  }

  // Get tag by name
  Tag? getTagByName(String name) {
    try {
      return _tags.firstWhere((tag) => tag.name == name);
    } catch (e) {
      return null;
    }
  }

  // Get random color for new tag
  int _getRandomTagColor() {
    final colors = AppConstants.tagColors;
    return colors[DateTime.now().millisecondsSinceEpoch % colors.length];
  }

  // Sort tags by count
  void sortByCount() {
    _tags.sort((a, b) => b.memeCount.compareTo(a.memeCount));
    notifyListeners();
  }

  // Sort tags alphabetically
  void sortByName() {
    _tags.sort((a, b) => a.name.compareTo(b.name));
    notifyListeners();
  }
}
