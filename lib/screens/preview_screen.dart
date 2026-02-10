import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/meme.dart';
import '../providers/meme_provider.dart';
import '../providers/tag_provider.dart';
import '../widgets/video_player_widget.dart';
import '../widgets/tag_chip.dart';
import '../utils/constants.dart';
import 'edit_meme_screen.dart';

class PreviewScreen extends StatefulWidget {
  final Meme meme;

  const PreviewScreen({super.key, required this.meme});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    final memes = context.read<MemeProvider>().memes;
    _currentIndex = memes.indexWhere((m) => m.id == widget.meme.id);
    if (_currentIndex == -1) _currentIndex = 0;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MemeProvider>(
      builder: (context, memeProvider, child) {
        final memes = memeProvider.memes;
        if (memes.isEmpty) {
          Navigator.pop(context);
          return const SizedBox.shrink();
        }

        // Ensure current index is valid
        if (_currentIndex >= memes.length) {
          _currentIndex = memes.length - 1;
        }

        return Container(
          color: Colors.black,
          child: SafeArea(
            child: PageView.builder(
              controller: _pageController,
              itemCount: memes.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return _buildMemePreview(memes[index]);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildMemePreview(Meme meme) {
    return Stack(
      children: [
        // Media content
        Center(
          child: meme.fileType == 'video'
              ? VideoPlayerWidget(videoPath: meme.filePath)
              : Image.file(File(meme.filePath), fit: BoxFit.contain),
        ),

        // Top bar
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black54, Colors.transparent],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                Row(
                  children: [
                    Consumer<MemeProvider>(
                      builder: (context, provider, child) {
                        return IconButton(
                          icon: Icon(
                            meme.isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            provider.toggleFavorite(meme);
                          },
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.white),
                      onPressed: () => _showDeleteDialog(context, meme),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Bottom info
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black87, Colors.transparent],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Tags
                if (meme.tags.isNotEmpty)
                  Consumer<TagProvider>(
                    builder: (context, tagProvider, child) {
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: meme.tags.map((tagName) {
                          final tag = tagProvider.getTagByName(tagName);
                          if (tag == null) {
                            return const SizedBox.shrink();
                          }
                          return TagChip(tag: tag);
                        }).toList(),
                      );
                    },
                  ),

                const SizedBox(height: AppConstants.paddingMedium),

                // Action buttons
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.info_outline, color: Colors.white),
                      onPressed: () => _showInfoDialog(context, meme),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _shareMeme(meme),
                        icon: const Icon(Icons.share),
                        label: const Text('Share Meme'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(AppConstants.primaryCyan),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.white),
                      onPressed: () {
                        _showEditDrawer(meme);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showEditDrawer(Meme meme) {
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
            return EditMemeScreen(meme: meme);
          },
        );
      },
    );
  }

  void _shareMeme(Meme meme) async {
    final file = XFile(meme.filePath);
    await Share.shareXFiles([file], text: meme.title);
  }

  void _showInfoDialog(BuildContext context, Meme meme) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Color(AppConstants.cardBackground),
          title: const Text('Meme Info', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow('Title', meme.title),
              _buildInfoRow('Type', meme.fileExtension),
              _buildInfoRow('Size', meme.fileSizeFormatted),
              _buildInfoRow(
                'Date',
                '${meme.dateAdded.day}/${meme.dateAdded.month}/${meme.dateAdded.year}',
              ),
              _buildInfoRow('Tags', meme.tags.join(', ')),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'None' : value,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, Meme meme) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Color(AppConstants.cardBackground),
          title: const Text(
            'Delete Meme',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Are you sure you want to delete this meme? This action cannot be undone.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                context.read<MemeProvider>().deleteMeme(meme);
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Close preview
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
