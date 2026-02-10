import 'dart:io';
import 'package:flutter/material.dart';
import '../models/meme.dart';
import '../screens/preview_screen.dart';

class MemeGridItem extends StatelessWidget {
  final Meme meme;

  const MemeGridItem({super.key, required this.meme});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => PreviewScreen(meme: meme),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Theme.of(context).colorScheme.surface,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 1.0, // Square items for grid
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Image/Video thumbnail
                if (meme.fileType == 'video')
                  _buildVideoThumbnail()
                else
                  _buildImage(),

                // GIF badge
                if (meme.fileType == 'gif')
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'GIF',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                // NEW badge
                if (meme.isNew)
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'NEW',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    return Image.file(
      File(meme.filePath),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey[800],
          child: const Icon(Icons.broken_image, color: Colors.white54),
        );
      },
    );
  }

  Widget _buildVideoThumbnail() {
    // For videos, show a play icon overlay
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.file(
          File(meme.filePath),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[800],
              child: const Icon(
                Icons.videocam,
                color: Colors.white54,
                size: 48,
              ),
            );
          },
        ),
        Container(
          color: Colors.black26,
          child: const Center(
            child: Icon(
              Icons.play_circle_outline,
              color: Colors.white,
              size: 48,
            ),
          ),
        ),
      ],
    );
  }
}
