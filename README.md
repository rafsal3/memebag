# MemeBag

A minimalist, modern meme collection app built with Flutter.

## Features

- 📱 **Material 3 Dark Mode** - Beautiful dark theme with cyan/blue accents
- 🖼️ **Multi-Media Support** - Store images, videos, and GIFs
- 🏷️ **Tag Management** - Organize memes with custom tags and emojis
- 🔍 **Search & Filter** - Find memes by title or tags
- 📤 **Share** - Share memes to other apps
- 💾 **Local Storage** - All data stored locally using Hive
- ✏️ **Edit Details** - Update titles and tags
- 🎨 **Masonry Grid** - Beautiful grid layout for memes
- 👆 **Swipe Navigation** - Swipe between memes in fullscreen
- 📱 **Bottom Drawers** - Modern modal presentations

## Screenshots

Coming soon!

## Getting Started

### Prerequisites

- Flutter SDK (3.0 or higher)
- Dart SDK
- iOS/Android development setup

### Installation

1. Clone the repository
```bash
git clone https://github.com/rafsal3/memebag.git
cd memebag
```

2. Install dependencies
```bash
flutter pub get
```

3. Generate Hive type adapters
```bash
dart run build_runner build --delete-conflicting-outputs
```

4. Run the app
```bash
flutter run
```

## Architecture

The app follows clean architecture principles:

- **Models**: Data models with Hive annotations
- **Services**: Database and file management services
- **Providers**: State management using Provider package
- **Screens**: UI screens (Home, Preview, Edit, Tags)
- **Widgets**: Reusable components

## Dependencies

- `hive` & `hive_flutter` - Local NoSQL database
- `provider` - State management
- `image_picker` - Gallery access
- `video_player` - Video playback
- `share_plus` - Sharing functionality
- `flutter_staggered_grid_view` - Masonry grid layout

## License

MIT License - See LICENSE file for details

## Author

**Muhammed Rafsal N**
- GitHub: [@rafsal3](https://github.com/rafsal3)
