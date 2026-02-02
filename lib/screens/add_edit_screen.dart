import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../models/film.dart';
import '../services/database_service.dart';
import '../widgets/film_form.dart';

class AddEditScreen extends StatelessWidget {
  final Film? film;
  final DatabaseService dbService;

  const AddEditScreen({Key? key, this.film, required this.dbService}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          film == null ? 'Добавить фильм' : 'Редактировать фильм',
          style: textTheme.titleLarge?.copyWith(color: theme.colorScheme.onSurface),
        ),
      ),
      body: FilmForm(film: film, dbService: dbService),
    );
  }
}