import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/database_service.dart';
import 'providers/meme_provider.dart';
import 'providers/tag_provider.dart';
import 'screens/home_screen.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database
  final dbService = DatabaseService();
  await dbService.init();

  runApp(MemeBagApp(dbService: dbService));
}

class MemeBagApp extends StatelessWidget {
  final DatabaseService dbService;

  const MemeBagApp({super.key, required this.dbService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MemeProvider(dbService)),
        ChangeNotifierProvider(create: (_) => TagProvider(dbService)),
      ],
      child: MaterialApp(
        title: 'MemeBag',
        debugShowCheckedModeBanner: false,
        theme: _buildDarkTheme(),
        home: const HomeScreen(),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: Color(AppConstants.primaryCyan),
        secondary: Color(AppConstants.accentBlue),
        surface: Color(AppConstants.cardBackground),
        surfaceContainerHighest: Color(AppConstants.searchBarBackground),
      ),
      scaffoldBackgroundColor: Color(AppConstants.darkBackground),
      cardTheme: CardThemeData(
        color: Color(AppConstants.cardBackground),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Color(AppConstants.darkBackground),
        elevation: 0,
        centerTitle: false,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Color(AppConstants.primaryCyan),
        foregroundColor: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Color(AppConstants.searchBarBackground),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingMedium,
          vertical: AppConstants.paddingSmall,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Color(AppConstants.cardBackground),
        selectedColor: Color(AppConstants.primaryCyan),
        labelStyle: const TextStyle(fontSize: 14),
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingSmall,
          vertical: 4,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
