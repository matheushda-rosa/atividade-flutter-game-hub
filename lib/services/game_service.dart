import 'dart:convert';

import 'package:get/get.dart';

import '../config/api_config.dart';
import '../models/game_detail_model.dart';
import '../models/game_model.dart';
import 'api_exception.dart';

class _ApiStatus {
  _ApiStatus._();

  static bool isEmptyResult(Map<dynamic, dynamic> body) {
    final status = body['status'];
    if (status == 0 || status == '0') return true;
    return body.containsKey('status_message') && !body.containsKey('title');
  }
}

class GameService extends GetConnect {
  static const String _corsSafeContentType = 'text/plain';

  @override
  void onInit() {
    httpClient.baseUrl = ApiConfig.baseUrl;
    httpClient.timeout = const Duration(seconds: 20);
    super.onInit();
  }

  Future<List<GameModel>> fetchGames({
    String platform = 'all',
    String category = 'all',
    String sortBy = 'popularity',
  }) async {
    final query = <String, dynamic>{};
    if (platform != 'all') query['platform'] = platform;
    if (category != 'all') query['category'] = category;
    if (sortBy.isNotEmpty) query['sort-by'] = sortBy;

    final body = await _send('/games', query.isEmpty ? null : query);

    if (body is List) {
      return body
          .whereType<Map>()
          .map((item) => GameModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    if (body is Map && _ApiStatus.isEmptyResult(body)) {
      return const <GameModel>[];
    }

    throw const ApiException('A API devolveu um formato inesperado para a listagem.');
  }

  Future<GameDetailModel> fetchGameById(int id) async {
    final body = await _send('/game', {'id': id});

    if (body is Map) {
      final map = Map<String, dynamic>.from(body);
      if (_ApiStatus.isEmptyResult(map)) {
        throw const ApiException('Este jogo não foi encontrado na API.');
      }
      return GameDetailModel.fromJson(map);
    }

    throw const ApiException('A API devolveu um formato inesperado para os detalhes.');
  }

  Future<dynamic> _send(String path, Map<String, dynamic>? query) async {
    final textQuery = query?.map((key, value) => MapEntry(key, '$value'));
    late final Response<dynamic> response;

    try {
      response = ApiConfig.usesProxy
          ? await get(
              ApiConfig.proxiedUrl(path, textQuery),
              contentType: _corsSafeContentType,
            )
          : await get(
              path,
              query: textQuery,
              contentType: _corsSafeContentType,
            );
    } on Exception {
      throw const ApiException(
        'Não foi possível conectar à FreeToGame. Verifique sua conexão e tente novamente.',
      );
    }

    return _decode(response);
  }

  dynamic _decode(Response<dynamic> response) {
    final statusCode = response.statusCode;

    if (statusCode == null) {
      throw ApiException(
        ApiConfig.usesProxy
            ? 'Sem resposta do servidor. Verifique sua conexão e tente novamente.'
            : 'Sem resposta da API. Verifique sua conexão; na versão Web o navegador também pode ter bloqueado a chamada (CORS).',
      );
    }

    if (statusCode == 404) {
      throw const ApiException('Conteúdo não encontrado na API (404).');
    }

    if (statusCode == 429) {
      throw const ApiException('Muitas requisições em sequência. Aguarde alguns segundos.');
    }

    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException('A API respondeu com erro $statusCode.');
    }

    final body = response.body;

    if (body == null) {
      throw const ApiException('A API devolveu uma resposta vazia.');
    }

    if (body is String) {
      if (body.trim().isEmpty) {
        throw const ApiException('A API devolveu uma resposta vazia.');
      }
      try {
        return jsonDecode(body);
      } on FormatException {
        throw const ApiException('Não foi possível interpretar os dados recebidos da API.');
      }
    }

    return body;
  }
}
