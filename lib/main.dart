import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:favorite_movies/screens/home_screen.dart';
import 'package:favorite_movies/services/database_service.dart';
import 'package:favorite_movies/services/theme_service.dart';

void main() async {
  // Обязательная инициализация перед использованием плагинов
  WidgetsFlutterBinding.ensureInitialized();
  
  // Установка ориентации ДО запуска приложения (важно!)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  
  // Инициализация базы данных
  final dbService = DatabaseService();
  await dbService.init();
  
  // Запуск приложения
  runApp(MyApp(dbService: dbService));
}

class MyApp extends StatefulWidget {
  final DatabaseService dbService;

  const MyApp({super.key, required this.dbService});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool _isDarkMode;
  final ThemeService _themeService = ThemeService();

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final isDark = await _themeService.getIsDarkMode();
      if (mounted) {
        setState(() {
          _isDarkMode = isDark;
        });
      }
    } catch (e) {
      // На случай ошибки загрузки настроек — используем светлую тему по умолчанию
      if (mounted) {
        setState(() {
          _isDarkMode = false;
        });
      }
    }
  }

  // Метод для обновления темы из других экранов (например, из настроек)
  void onThemeChanged() {
    _loadTheme();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Любимые фильмы',
      // Светлая тема
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: Colors.grey[50],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
      ),
      // Темная тема
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
      ),
      // Выбор текущей темы
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      // Передача колбэка для обновления темы
      home: HomeScreen(
        dbService: widget.dbService,
        onThemeChanged: onThemeChanged,
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}