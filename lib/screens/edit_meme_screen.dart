import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/meme.dart';
import '../providers/meme_provider.dart';
import '../providers/tag_provider.dart';
import '../widgets/tag_chip.dart';
import '../utils/constants.dart';

class EditMemeScreen extends StatefulWidget {
  final Meme meme;

  const EditMemeScreen({super.key, required this.meme});

  @override
  State<EditMemeScreen> createState() => _EditMemeScreenState();
}

class _EditMemeScreenState extends State<EditMemeScreen> {
  late TextEditingController _titleController;
  late List<String> _selectedTags;
  final TextEditingController _newTagController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.meme.title);
    _selectedTags = List.from(widget.meme.tags);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _newTagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Color(AppConstants.darkBackground),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppConstants.borderRadius),
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingMedium,
              vertical: 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
                const Text(
                  'Edit Details',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: _saveChanges,
                  child: Text(
                    'Save',
                    style: TextStyle(
                      color: Color(AppConstants.primaryCyan),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(color: Colors.white12, height: 1),

          // Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              children: [
                _buildMemePreview(),
                const SizedBox(height: AppConstants.paddingLarge),
                _buildTitleField(),
                const SizedBox(height: AppConstants.paddingLarge),
                _buildTagsSection(),
                const SizedBox(height: 100), // Space for keyboard
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemePreview() {
    return Container(
      height: 300,
      decoration: BoxDecoration(
        color: Color(AppConstants.cardBackground),
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            child: Image.file(
              File(widget.meme.filePath),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${widget.meme.fileExtension} • ${widget.meme.fileSizeFormatted}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'MEME TITLE',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _titleController,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'When the code finally works',
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true,
            fillColor: Color(AppConstants.cardBackground),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            suffixIcon: const Icon(Icons.edit, color: Colors.white54),
          ),
        ),
      ],
    );
  }

  Widget _buildTagsSection() {
    return Consumer<TagProvider>(
      builder: (context, tagProvider, child) {
        final allTags = tagProvider.tags;
        final unselectedTags = allTags
            .where((tag) => !_selectedTags.contains(tag.name))
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'TAGS',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            // Selected tags
            if (_selectedTags.isNotEmpty) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _selectedTags.map((tagName) {
                  final tag = tagProvider.getTagByName(tagName);
                  if (tag == null) return const SizedBox.shrink();

                  return TagChip(
                    tag: tag,
                    isSelected: true,
                    showClose: true,
                    onClose: () {
                      setState(() {
                        _selectedTags.remove(tagName);
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],

            // Unselected tags
            if (unselectedTags.isNotEmpty) ...[
              const Text(
                'Available Tags',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: unselectedTags.map((tag) {
                  return TagChip(
                    tag: tag,
                    onTap: () {
                      setState(() {
                        _selectedTags.add(tag.name);
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],

            // Create new tag
            GestureDetector(
              onTap: _showCreateTagDialog,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Color(AppConstants.cardBackground),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Color(AppConstants.primaryCyan).withOpacity(0.5),
                    style: BorderStyle.solid,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add,
                      color: Color(AppConstants.primaryCyan),
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'New Tag',
                      style: TextStyle(
                        color: Color(AppConstants.primaryCyan),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showCreateTagDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Color(AppConstants.cardBackground),
          title: const Text(
            'Create New Tag',
            style: TextStyle(color: Colors.white),
          ),
          content: TextField(
            controller: _newTagController,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Tag name',
              hintStyle: const TextStyle(color: Colors.white54),
              filled: true,
              fillColor: Color(AppConstants.searchBarBackground),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final tagName = _newTagController.text.trim();
                if (tagName.isNotEmpty) {
                  context.read<TagProvider>().createTag(name: tagName);
                  setState(() {
                    _selectedTags.add(tagName);
                  });
                  _newTagController.clear();
                  Navigator.pop(context);
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  void _saveChanges() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Title cannot be empty')));
      return;
    }

    context.read<MemeProvider>().updateMeme(
      widget.meme,
      title: title,
      tags: _selectedTags,
    );

    Navigator.pop(context); // Close edit drawer
  }
}
