import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../models/game_model.dart';

class FavoriteController extends GetxController {
  static const String _storageKey = 'favorite_games';

  final RxList<GameModel> favorites = <GameModel>[].obs;

  GetStorage? _box;

  @override
  void onInit() {
    super.onInit();
    _restore();
  }

  int get total => favorites.length;

  bool get isEmpty => favorites.isEmpty;

  bool isFavorite(int gameId) => favorites.any((game) => game.id == gameId);

  void toggle(GameModel game) {
    if (isFavorite(game.id)) {
      remove(game.id);
      return;
    }

    favorites.add(game);
    _persist();

    Get.snackbar(
      'Adicionado aos favoritos',
      game.title,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  void remove(int gameId) {
    final index = favorites.indexWhere((game) => game.id == gameId);
    if (index == -1) return;

    final removed = favorites.removeAt(index);
    _persist();

    Get.snackbar(
      'Removido dos favoritos',
      removed.title,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  void clearAll() {
    if (favorites.isEmpty) return;
    favorites.clear();
    _persist();
  }

  void _persist() {
    try {
      _box ??= GetStorage();
      _box!.write(_storageKey, favorites.map((game) => game.toJson()).toList());
    } catch (_) {
      return;
    }
  }

  void _restore() {
    try {
      _box ??= GetStorage();
      final stored = _box!.read(_storageKey);
      if (stored is! List) return;

      favorites.assignAll(
        stored
            .whereType<Map>()
            .map((item) => GameModel.fromJson(Map<String, dynamic>.from(item)))
            .where((game) => game.id != 0),
      );
    } catch (_) {
      return;
    }
  }
}
