import 'package:flutter/foundation.dart';

/// Tahap 5: State holder menggunakan ChangeNotifier.
/// State dan logika perubahan dipisahkan dari widget UI.
class CourseProvider extends ChangeNotifier {
  final Set<String> favorites = {'IF101', 'IF102'};

  bool isFavorite(String code) => favorites.contains(code);

  int get favoriteCount => favorites.length;

  void toggleFavorite(String code) {
    if (favorites.contains(code)) {
      favorites.remove(code);
    } else {
      favorites.add(code);
    }
    notifyListeners();
  }
}
