import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../providers/meme_provider.dart';
import '../providers/tag_provider.dart';
import '../widgets/meme_grid_item.dart';
import '../widgets/tag_chip.dart';
import '../utils/constants.dart';
import 'manage_tags_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),
            _buildTagFilters(),
            Expanded(child: _buildMemeGrid()),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      child: Row(
        children: [
          // Search field
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingMedium,
              ),
              decoration: BoxDecoration(
                color: Color(AppConstants.searchBarBackground),
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Search your vault...',
                  hintStyle: TextStyle(color: Colors.white54),
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: Colors.white54),
                ),
                onChanged: (value) {
                  context.read<MemeProvider>().search(value);
                },
              ),
            ),
          ),

          const SizedBox(width: AppConstants.paddingSmall),

          // Settings button
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white70),
            onPressed: () => _showSettingsDrawer(),
          ),
        ],
      ),
    );
  }

  Widget _buildTagFilters() {
    return Consumer<TagProvider>(
      builder: (context, tagProvider, child) {
        final memeProvider = context.watch<MemeProvider>();
        final favoriteTags = tagProvider.favoriteTags;

        return Container(
          height: 50,
          margin: const EdgeInsets.only(bottom: AppConstants.paddingSmall),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingMedium,
            ),
            children: [
              // All chip
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SimpleTagChip(
                  label: 'All',
                  emoji: '',
                  isSelected: memeProvider.selectedTag == 'All',
                  onTap: () {
                    memeProvider.filterByTag('All');
                  },
                ),
              ),

              // Favorite tags
              ...favoriteTags.map((tag) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: SimpleTagChip(
                    label: tag.name,
                    emoji: tag.emoji,
                    isSelected: memeProvider.selectedTag == tag.name,
                    onTap: () {
                      memeProvider.filterByTag(tag.name);
                    },
                    color: Color(tag.color),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMemeGrid() {
    return Consumer<MemeProvider>(
      builder: (context, memeProvider, child) {
        final memes = memeProvider.memes;

        if (memes.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.photo_library_outlined,
                  size: 64,
                  color: Colors.white30,
                ),
                const SizedBox(height: 16),
                Text(
                  'No memes yet',
                  style: TextStyle(color: Colors.white54, fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap + to add your first meme',
                  style: TextStyle(color: Colors.white38, fontSize: 14),
                ),
              ],
            ),
          );
        }

        return MasonryGridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: AppConstants.gridSpacing,
          crossAxisSpacing: AppConstants.gridSpacing,
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          itemCount: memes.length,
          itemBuilder: (context, index) {
            return MemeGridItem(meme: memes[index]);
          },
        );
      },
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton(
      onPressed: () {
        context.read<MemeProvider>().addMultipleFromGallery();
      },
      child: const Icon(Icons.add),
    );
  }

  void _showSettingsDrawer() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(AppConstants.cardBackground),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.borderRadius),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.label, color: Colors.white),
                  title: const Text(
                    'Manage Tags',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _showManageTagsDrawer();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showManageTagsDrawer() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(AppConstants.darkBackground),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.borderRadius),
        ),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          expand: false,
          builder: (context, scrollController) {
            return const ManageTagsScreen();
          },
        );
      },
    );
  }
}
