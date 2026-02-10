class AppConstants {
  // Color scheme
  static const int primaryCyan = 0xFF00BCD4;
  static const int accentBlue = 0xFF2196F3;
  static const int darkBackground = 0xFF0F1419;
  static const int cardBackground = 0xFF1A1F26;
  static const int searchBarBackground = 0xFF252B35;

  // Tag colors
  static const List<int> tagColors = [
    0xFF00BCD4, // Cyan
    0xFFE91E63, // Pink
    0xFF9C27B0, // Purple
    0xFF4CAF50, // Green
    0xFFFF9800, // Orange
    0xFFF44336, // Red
    0xFF2196F3, // Blue
    0xFFFFEB3B, // Yellow
  ];

  // Spacing
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;

  static const double borderRadius = 16.0;
  static const double borderRadiusSmall = 8.0;

  // Grid
  static const int gridCrossAxisCount = 2;
  static const double gridSpacing = 12.0;

  // Default tags
  static const List<Map<String, dynamic>> defaultTags = [
    {'name': 'Dank', 'emoji': '🔥', 'color': 0xFFFF9800},
    {'name': 'Cats', 'emoji': '🐱', 'color': 0xFF9C27B0},
    {'name': 'Reaction', 'emoji': '😂', 'color': 0xFF00BCD4},
    {'name': 'Wholesome', 'emoji': '❤️', 'color': 0xFFE91E63},
  ];

  // Hive box names
  static const String memeBoxName = 'memes';
  static const String tagBoxName = 'tags';
}
