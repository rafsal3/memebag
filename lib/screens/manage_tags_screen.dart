import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tag_provider.dart';
import '../providers/meme_provider.dart';
import '../widgets/tag_chip.dart';
import '../utils/constants.dart';

class ManageTagsScreen extends StatefulWidget {
  const ManageTagsScreen({super.key});

  @override
  State<ManageTagsScreen> createState() => _ManageTagsScreenState();
}

class _ManageTagsScreenState extends State<ManageTagsScreen> {
  final TextEditingController _tagController = TextEditingController();

  @override
  void dispose() {
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Manage Tags', style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Done',
              style: TextStyle(
                color: Color(AppConstants.primaryCyan),
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCreateTagField(),
          _buildStatistics(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              children: [
                _buildFavoritesSection(),
                const SizedBox(height: AppConstants.paddingLarge),
                _buildLibrarySection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateTagField() {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      child: Row(
        children: [
          const Icon(Icons.label_outline, color: Colors.white54),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _tagController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Create new tag...',
                hintStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Color(AppConstants.searchBarBackground),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (value) => _createTag(value),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => _createTag(_tagController.text),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Color(AppConstants.primaryCyan),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingMedium,
      ),
      child: Row(
        children: [
          Expanded(
            child: Consumer<TagProvider>(
              builder: (context, tagProvider, child) {
                return _buildStatCard('${tagProvider.totalTags}', 'TOTAL TAGS');
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Consumer<MemeProvider>(
              builder: (context, memeProvider, child) {
                return _buildStatCard('${memeProvider.totalMemes}', 'MEMES');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String number, String label) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: Color(AppConstants.cardBackground),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoritesSection() {
    return Consumer<TagProvider>(
      builder: (context, tagProvider, child) {
        final favoriteTags = tagProvider.favoriteTags;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.star, color: Colors.white70, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'FAVORITES',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (favoriteTags.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No favorite tags yet',
                  style: TextStyle(color: Colors.white38),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: favoriteTags.map((tag) {
                  return TagChip(
                    tag: tag,
                    showCount: true,
                    onTap: () {
                      tagProvider.toggleFavorite(tag);
                    },
                  );
                }).toList(),
              ),
          ],
        );
      },
    );
  }

  Widget _buildLibrarySection() {
    return Consumer<TagProvider>(
      builder: (context, tagProvider, child) {
        final libraryTags = tagProvider.libraryTags;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'LIBRARY',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    tagProvider.sortByCount();
                  },
                  icon: const Icon(Icons.sort, size: 16),
                  label: const Text('Sort by count'),
                  style: TextButton.styleFrom(
                    foregroundColor: Color(AppConstants.primaryCyan),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (libraryTags.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No library tags yet',
                  style: TextStyle(color: Colors.white38),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: libraryTags.map((tag) {
                  return TagChip(
                    tag: tag,
                    showCount: true,
                    onTap: () {
                      tagProvider.toggleFavorite(tag);
                    },
                  );
                }).toList(),
              ),
          ],
        );
      },
    );
  }

  void _createTag(String name) {
    if (name.trim().isEmpty) return;

    // Show emoji picker or use default
    context.read<TagProvider>().createTag(name: name.trim());
    _tagController.clear();
  }
}
