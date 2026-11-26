import 'package:get/get.dart';

import '../models/game_model.dart';
import '../services/api_exception.dart';
import '../services/game_service.dart';

class GameController extends GetxController {
  GameController({GameService? service}) : _service = service ?? Get.find<GameService>();

  final GameService _service;

  static const Map<String, String> platformOptions = {
    'all': 'Todas',
    'windows': 'Windows',
    'browser': 'Navegador',
  };

  static const Map<String, String> categoryOptions = {
    'all': 'Todas',
    'shooter': 'Shooter',
    'mmorpg': 'MMORPG',
    'strategy': 'Strategy',
    'racing': 'Racing',
  };

  static const Map<String, String> sortOptions = {
    'popularity': 'Popularidade',
    'alphabetical': 'Alfabética',
    'release-date': 'Lançamento',
  };

  static const String defaultPlatform = 'all';
  static const String defaultCategory = 'all';
  static const String defaultSort = 'popularity';

  final RxList<GameModel> games = <GameModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchTerm = ''.obs;

  final RxString platform = defaultPlatform.obs;
  final RxString category = defaultCategory.obs;
  final RxString sortBy = defaultSort.obs;

  @override
  void onInit() {
    super.onInit();
    loadGames();
  }

  List<GameModel> get visibleGames {
    final term = searchTerm.value.trim().toLowerCase();
    if (term.isEmpty) return games.toList();
    return games.where((game) => game.title.toLowerCase().contains(term)).toList();
  }

  bool get isSearching => searchTerm.value.trim().isNotEmpty;

  bool get hasActiveFilters =>
      platform.value != defaultPlatform ||
      category.value != defaultCategory ||
      sortBy.value != defaultSort;

  String get platformLabel => platformOptions[platform.value] ?? platform.value;
  String get categoryLabel => categoryOptions[category.value] ?? category.value;
  String get sortLabel => sortOptions[sortBy.value] ?? sortBy.value;

  Future<void> loadGames() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _service.fetchGames(
        platform: platform.value,
        category: category.value,
        sortBy: sortBy.value,
      );
      games.assignAll(result);
    } on ApiException catch (error) {
      games.clear();
      errorMessage.value = error.message;
    } catch (_) {
      games.clear();
      errorMessage.value = 'Ocorreu um erro inesperado ao carregar os jogos.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> reload() => loadGames();

  Future<void> applyFilters({
    required String newPlatform,
    required String newCategory,
    required String newSortBy,
  }) async {
    final changed = newPlatform != platform.value ||
        newCategory != category.value ||
        newSortBy != sortBy.value;

    platform.value = newPlatform;
    category.value = newCategory;
    sortBy.value = newSortBy;

    await loadGames();

    if (errorMessage.value.isEmpty) {
      Get.snackbar(
        changed ? 'Filtros aplicados' : 'Lista atualizada',
        '${games.length} jogo(s) · $platformLabel · $categoryLabel · $sortLabel',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  Future<void> clearFilters() async {
    if (!hasActiveFilters && !isSearching) {
      await loadGames();
      return;
    }

    platform.value = defaultPlatform;
    category.value = defaultCategory;
    sortBy.value = defaultSort;
    searchTerm.value = '';

    await loadGames();

    Get.snackbar(
      'Filtros limpos',
      'Exibindo a listagem padrão da API.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  void updateSearch(String value) => searchTerm.value = value;

  void clearSearch() => searchTerm.value = '';
}
