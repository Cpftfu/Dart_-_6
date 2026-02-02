import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../models/film.dart';
import '../services/database_service.dart';

class FilmForm extends StatefulWidget {
  final Film? film;
  final DatabaseService dbService;

  const FilmForm({
    super.key,
    this.film,
    required this.dbService,
  });

  @override
  State<FilmForm> createState() => _FilmFormState();
}

class _FilmFormState extends State<FilmForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _yearController;
  late TextEditingController _genreController;
  String _imageUrl = '';

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.film?.title ?? '');
    _yearController = TextEditingController(
      text: widget.film?.year.toString() ?? DateTime.now().year.toString(),
    );
    _genreController = TextEditingController(text: widget.film?.genre ?? '');
    _imageUrl = widget.film?.imageUrl ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _yearController.dispose();
    _genreController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = path.basename(image.path);
        final newPath = path.join(appDir.path, 'images', fileName);
        
        // Создаем директорию, если её нет
        final dir = Directory(path.dirname(newPath));
        if (!dir.existsSync()) {
          dir.createSync(recursive: true);
        }
        
        // Копируем файл
        final file = File(image.path);
        await file.copy(newPath);
        
        setState(() {
          _imageUrl = newPath;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка загрузки изображения: $e')),
        );
      }
    }
  }

  bool _validateYear(String? value) {
    if (value == null || value.isEmpty) return false;
    final year = int.tryParse(value);
    if (year == null || year < 1895 || year > DateTime.now().year + 5) {
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Form(
      key: _formKey,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // Превью изображения
            GestureDetector(
              onTap: () => _pickImage(ImageSource.gallery),
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.primary,
                    width: 2,
                  ),
                ),
                child: _imageUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(_imageUrl),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildImageErrorPlaceholder(theme, textTheme),
                        ),
                      )
                    : _buildImagePlaceholder(theme, textTheme),
              ),
            ),
            const SizedBox(height: 16),
            // Кнопки выбора источника изображения
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildImageSourceButton(
                  Icons.photo_library,
                  'Галерея',
                  () => _pickImage(ImageSource.gallery),
                  theme,
                ),
                const SizedBox(width: 12),
                _buildImageSourceButton(
                  Icons.camera_alt,
                  'Камера',
                  () => _pickImage(ImageSource.camera),
                  theme,
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Поле названия
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Название фильма *',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.movie),
              ),
              validator: (value) =>
                  value?.trim().isEmpty ?? true ? 'Введите название фильма' : null,
            ),
            const SizedBox(height: 16),
            // Поле года выпуска
            TextFormField(
              controller: _yearController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Год выпуска *',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.calendar_today),
              ),
              validator: (value) =>
                  _validateYear(value) ? null : 'Введите корректный год (1895–${DateTime.now().year + 5})',
            ),
            const SizedBox(height: 16),
            // Поле жанра
            TextFormField(
              controller: _genreController,
              decoration: InputDecoration(
                labelText: 'Жанр *',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.category),
              ),
              validator: (value) =>
                  value?.trim().isEmpty ?? true ? 'Введите жанр фильма' : null,
            ),
            const SizedBox(height: 32),
            // Кнопка сохранения
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final film = widget.film ?? Film.empty();
                    film.title = _titleController.text.trim();
                    film.year = int.parse(_yearController.text.trim());
                    film.genre = _genreController.text.trim();
                    film.imageUrl = _imageUrl;

                    if (widget.film == null) {
                      widget.dbService.addFilm(film);
                    } else {
                      widget.dbService.updateFilm(film);
                    }

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            widget.film == null
                                ? 'Фильм добавлен!'
                                : 'Фильм обновлён!',
                          ),
                          backgroundColor:
                              theme.colorScheme.primary.withOpacity(0.9),
                        ),
                      );
                      Navigator.of(context).pop();
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  widget.film == null ? 'Добавить фильм' : 'Сохранить изменения',
                  style: textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder(ThemeData theme, TextTheme textTheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_a_photo,
            size: 48,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 8),
          Text(
            'Добавить постер',
            style: textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildImageErrorPlaceholder(ThemeData theme, TextTheme textTheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.broken_image,
            size: 48,
            color: theme.colorScheme.error,
          ),
          const SizedBox(height: 8),
          Text(
            'Ошибка загрузки',
            style: textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSourceButton(
    IconData icon,
    String label,
    VoidCallback onPressed,
    ThemeData theme,
  ) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: theme.colorScheme.surfaceVariant,
        foregroundColor: theme.colorScheme.onSurface,
      ),
    );
  }
}