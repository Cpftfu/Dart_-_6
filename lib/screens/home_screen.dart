import 'package:flutter/material.dart';
import 'package:favorite_movies/models/film.dart';
import 'package:favorite_movies/screens/add_edit_screen.dart';
import 'package:favorite_movies/screens/settings_screen.dart';
import 'package:favorite_movies/widgets/film_card.dart';
import '../services/database_service.dart';

class HomeScreen extends StatefulWidget {
  final DatabaseService dbService;
  final VoidCallback? onThemeChanged;

  const HomeScreen({
    super.key,
    required this.dbService,
    this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<Film> _films;
  bool _isLoading = true;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _loadFilms();
  }

  Future<void> _loadFilms() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // Используем копию списка для безопасного обновления состояния
      final films = List<Film>.from(widget.dbService.getAllFilms());
      if (mounted) {
        setState(() {
          _films = films;
          _isLoading = false;
          _isRefreshing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isRefreshing = false;
        });
        _showErrorSnackbar('Ошибка загрузки фильмов: $e');
      }
    }
  }

  Future<void> _deleteFilm(Film film) async {
    // Показываем диалог подтверждения
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Подтверждение удаления'),
        content: Text('Вы уверены, что хотите удалить фильм "${film.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Удалить', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await widget.dbService.deleteFilm(film.key!);
        if (mounted) {
          setState(() {
            _films.remove(film);
          });
          _showSuccessSnackbar('Фильм "${film.title}" удалён');
        }
      } catch (e) {
        _showErrorSnackbar('Ошибка удаления: $e');
      }
    }
  }

  void _showSuccessSnackbar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 20),
              const SizedBox(width: 8),
              Text(message),
            ],
          ),
          backgroundColor: Theme.of(context).colorScheme.surface.withOpacity(0.9),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showErrorSnackbar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.red, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: Theme.of(context).colorScheme.error.withOpacity(0.9),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _refreshFilms() async {
    setState(() {
      _isRefreshing = true;
    });
    await _loadFilms();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Любимые фильмы',
          style: textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Настройки',
            icon: Icon(
              Icons.settings,
              color: theme.colorScheme.onSurface,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SettingsScreen(
                    onThemeChanged: widget.onThemeChanged,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator.adaptive())
          : _films.isEmpty
              ? _buildEmptyState(theme, textTheme)
              : RefreshIndicator(
                  onRefresh: _refreshFilms,
                  color: theme.colorScheme.primary,
                  child: ListView.separated(
                    padding: const EdgeInsets.only(top: 16, bottom: 24),
                    itemCount: _films.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final film = _films[index];
                      return FilmCard(
                        film: film,
                        onDelete: () => _deleteFilm(film),
                        onEdit: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddEditScreen(
                                film: film,
                                dbService: widget.dbService,
                              ),
                            ),
                          ).then((_) => _loadFilms());
                        },
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddEditScreen(dbService: widget.dbService),
            ),
          ).then((_) => _loadFilms());
        },
        tooltip: 'Добавить фильм',
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildEmptyState(ThemeData theme, TextTheme textTheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.movie,
                size: 60,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Ваш список фильмов пуст',
              style: textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Нажмите на кнопку "+" ниже, чтобы добавить свой первый любимый фильм',
              style: textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}