import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/meme.dart';
import '../services/database_service.dart';
import '../services/file_service.dart';
import '../utils/file_utils.dart';

class MemeProvider with ChangeNotifier {
  final DatabaseService _dbService;
  final ImagePicker _picker = ImagePicker();
  static const _uuid = Uuid();

  List<Meme> _memes = [];
  List<Meme> _filteredMemes = [];
  String _searchQuery = '';
  String _selectedTag = 'All';

  MemeProvider(this._dbService) {
    loadMemes();
  }

  List<Meme> get memes => _filteredMemes;
  String get searchQuery => _searchQuery;
  String get selectedTag => _selectedTag;
  int get totalMemes => _memes.length;

  // Load all memes from database
  void loadMemes() {
    _memes = _dbService.getAllMemes();
    _applyFilters();
    notifyListeners();
  }

  // Add meme from gallery
  Future<void> addMemeFromGallery() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
      );

      if (pickedFile != null) {
        await _createMemeFromFile(pickedFile.path);
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  // Add video from gallery
  Future<void> addVideoFromGallery() async {
    try {
      final XFile? pickedFile = await _picker.pickVideo(
        source: ImageSource.gallery,
      );

      if (pickedFile != null) {
        await _createMemeFromFile(pickedFile.path);
      }
    } catch (e) {
      debugPrint('Error picking video: $e');
    }
  }

  // Add multiple files
  Future<void> addMultipleFromGallery() async {
    try {
      final List<XFile> pickedFiles = await _picker.pickMultipleMedia();

      for (final file in pickedFiles) {
        await _createMemeFromFile(file.path);
      }
    } catch (e) {
      debugPrint('Error picking multiple files: $e');
    }
  }

  // Create meme from file
  Future<void> _createMemeFromFile(String sourcePath) async {
    try {
      // Copy file to app directory
      final newPath = await FileService.copyFileToAppDirectory(sourcePath);

      // Get file info
      final fileSize = await FileService.getFileSize(newPath);
      final fileType = FileUtils.detectFileType(newPath);

      // Create meme
      final meme = Meme(
        id: _uuid.v4(),
        title: 'Untitled Meme',
        filePath: newPath,
        fileType: fileType,
        tags: [],
        dateAdded: DateTime.now(),
        fileSize: fileSize,
      );

      await _dbService.addMeme(meme);
      loadMemes();
    } catch (e) {
      debugPrint('Error creating meme: $e');
    }
  }

  // Update meme
  Future<void> updateMeme(
    Meme meme, {
    String? title,
    List<String>? tags,
    bool? isFavorite,
  }) async {
    if (title != null) meme.title = title;
    if (tags != null) meme.tags = tags;
    if (isFavorite != null) meme.isFavorite = isFavorite;

    await _dbService.updateMeme(meme);
    loadMemes();
  }

  // Delete meme
  Future<void> deleteMeme(Meme meme) async {
    await FileService.deleteFile(meme.filePath);
    await _dbService.deleteMeme(meme);
    loadMemes();
  }

  // Toggle favorite
  Future<void> toggleFavorite(Meme meme) async {
    meme.isFavorite = !meme.isFavorite;
    await _dbService.updateMeme(meme);
    loadMemes();
  }

  // Search
  void search(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  // Filter by tag
  void filterByTag(String tagName) {
    _selectedTag = tagName;
    _applyFilters();
    notifyListeners();
  }

  // Apply filters
  void _applyFilters() {
    List<Meme> result = _memes;

    // Apply tag filter
    if (_selectedTag != 'All') {
      result = result
          .where((meme) => meme.tags.contains(_selectedTag))
          .toList();
    }

    // Apply search
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result
          .where(
            (meme) =>
                meme.title.toLowerCase().contains(query) ||
                meme.tags.any((tag) => tag.toLowerCase().contains(query)),
          )
          .toList();
    }

    _filteredMemes = result;
  }

  // Clear filters
  void clearFilters() {
    _searchQuery = '';
    _selectedTag = 'All';
    _applyFilters();
    notifyListeners();
  }
}
