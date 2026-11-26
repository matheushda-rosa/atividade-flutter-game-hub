import 'package:get/get.dart';

import '../models/game_detail_model.dart';
import '../services/api_exception.dart';
import '../services/game_service.dart';

class GameDetailController extends GetxController {
  GameDetailController({required this.gameId, GameService? service})
      : _service = service ?? Get.find<GameService>();

  final int gameId;
  final GameService _service;

  final Rxn<GameDetailModel> game = Rxn<GameDetailModel>();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadDetail();
  }

  Future<void> loadDetail() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      game.value = await _service.fetchGameById(gameId);
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } catch (_) {
      errorMessage.value = 'Ocorreu um erro inesperado ao carregar o jogo.';
    } finally {
      isLoading.value = false;
    }
  }
}
