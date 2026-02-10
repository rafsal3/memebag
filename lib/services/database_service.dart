import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/meme.dart';
import '../models/tag.dart';
import '../utils/constants.dart';

class DatabaseService {
  static const _uuid = Uuid();
  late Box<Meme> _memeBox;
  late Box<Tag> _tagBox;

  // Initialize Hive and open boxes
  Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(MemeAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TagAdapter());
    }

    // Open boxes
    _memeBox = await Hive.openBox<Meme>(AppConstants.memeBoxName);
    _tagBox = await Hive.openBox<Tag>(AppConstants.tagBoxName);

    // Initialize default tags if box is empty
    if (_tagBox.isEmpty) {
      await _createDefaultTags();
    }
  }

  // Create default tags
  Future<void> _createDefaultTags() async {
    for (final tagData in AppConstants.defaultTags) {
      final tag = Tag(
        id: _uuid.v4(),
        name: tagData['name'] as String,
        emoji: tagData['emoji'] as String,
        color: tagData['color'] as int,
        isFavorite: true,
      );
      await _tagBox.add(tag);
    }
  }

  // Meme operations
  Future<void> addMeme(Meme meme) async {
    await _memeBox.add(meme);
    await _updateTagCounts();
  }

  Future<void> deleteMeme(Meme meme) async {
    await meme.delete();
    await _updateTagCounts();
  }

  Future<void> updateMeme(Meme meme) async {
    await meme.save();
    await _updateTagCounts();
  }

  List<Meme> getAllMemes() {
    return _memeBox.values.toList()
      ..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
  }

  List<Meme> searchMemes(String query) {
    if (query.isEmpty) return getAllMemes();

    final lowerQuery = query.toLowerCase();
    return _memeBox.values
        .where(
          (meme) =>
              meme.title.toLowerCase().contains(lowerQuery) ||
              meme.tags.any((tag) => tag.toLowerCase().contains(lowerQuery)),
        )
        .toList()
      ..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
  }

  List<Meme> getMemesByTag(String tagName) {
    if (tagName.toLowerCase() == 'all') return getAllMemes();

    return _memeBox.values.where((meme) => meme.tags.contains(tagName)).toList()
      ..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
  }

  List<Meme> getFavoriteMemes() {
    return _memeBox.values.where((meme) => meme.isFavorite).toList()
      ..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
  }

  // Tag operations
  Future<void> addTag(Tag tag) async {
    await _tagBox.add(tag);
  }

  Future<void> deleteTag(Tag tag) async {
    // Remove tag from all memes
    final tagName = tag.name;
    for (final meme in _memeBox.values) {
      if (meme.tags.contains(tagName)) {
        meme.tags.remove(tagName);
        await meme.save();
      }
    }

    await tag.delete();
  }

  Future<void> updateTag(Tag tag) async {
    await tag.save();
  }

  List<Tag> getAllTags() {
    return _tagBox.values.toList()
      ..sort((a, b) => b.memeCount.compareTo(a.memeCount));
  }

  List<Tag> getFavoriteTags() {
    return _tagBox.values.where((tag) => tag.isFavorite).toList()
      ..sort((a, b) => b.memeCount.compareTo(a.memeCount));
  }

  Tag? getTagByName(String name) {
    try {
      return _tagBox.values.firstWhere((tag) => tag.name == name);
    } catch (e) {
      return null;
    }
  }

  // Update tag counts based on memes
  Future<void> _updateTagCounts() async {
    // Reset all counts
    for (final tag in _tagBox.values) {
      tag.memeCount = 0;
    }

    // Count tags in memes
    final tagCounts = <String, int>{};
    for (final meme in _memeBox.values) {
      for (final tagName in meme.tags) {
        tagCounts[tagName] = (tagCounts[tagName] ?? 0) + 1;
      }
    }

    // Update tag counts
    for (final tag in _tagBox.values) {
      tag.memeCount = tagCounts[tag.name] ?? 0;
      await tag.save();
    }
  }

  // Get total counts
  int get totalMemes => _memeBox.length;
  int get totalTags => _tagBox.length;

  // Close boxes
  Future<void> close() async {
    await _memeBox.close();
    await _tagBox.close();
  }
}
