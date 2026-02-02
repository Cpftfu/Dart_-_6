import 'package:hive/hive.dart';

part 'film.g.dart';

@HiveType(typeId: 0)
class Film extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String title;

  @HiveField(2)
  int year;

  @HiveField(3)
  String genre;

  @HiveField(4)
  String imageUrl;

  Film({
    required this.id,
    required this.title,
    required this.year,
    required this.genre,
    required this.imageUrl,
  });

  Film.empty()
      : id = -1,
        title = '',
        year = DateTime.now().year,
        genre = '',
        imageUrl = '';
}