import 'dart:math';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/film.dart';

class DatabaseService {
  static const String _boxName = 'films';

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(FilmAdapter());
    await Hive.openBox<Film>(_boxName);
  }

  Box<Film> get filmsBox => Hive.box<Film>(_boxName);

  List<Film> getAllFilms() {
    return filmsBox.values.toList()..sort((a, b) => b.id.compareTo(a.id));
  }

  Future<Film> addFilm(Film film) async {
    final id = filmsBox.values.isEmpty 
        ? 1 
        : filmsBox.values.map((f) => f.id).reduce(max) + 1;
    film.id = id;
    await filmsBox.add(film);
    return film;
  }

  Future<void> updateFilm(Film film) async {
    await filmsBox.put(film.key!, film);
  }

  Future<void> deleteFilm(int key) async {
    await filmsBox.delete(key);
  }
}