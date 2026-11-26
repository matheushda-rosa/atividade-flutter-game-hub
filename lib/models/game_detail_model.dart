import 'game_model.dart';
import 'json_utils.dart';

class SystemRequirements {
  final String? os;
  final String? processor;
  final String? memory;
  final String? graphics;
  final String? storage;

  const SystemRequirements({
    this.os,
    this.processor,
    this.memory,
    this.graphics,
    this.storage,
  });

  factory SystemRequirements.fromJson(Map<String, dynamic> json) {
    return SystemRequirements(
      os: JsonUtils.asOptionalString(json['os']),
      processor: JsonUtils.asOptionalString(json['processor']),
      memory: JsonUtils.asOptionalString(json['memory']),
      graphics: JsonUtils.asOptionalString(json['graphics']),
      storage: JsonUtils.asOptionalString(json['storage']),
    );
  }

  Map<String, String> get entries {
    final result = <String, String>{};
    if (os != null) result['Sistema'] = os!;
    if (processor != null) result['Processador'] = processor!;
    if (memory != null) result['Memória'] = memory!;
    if (graphics != null) result['Vídeo'] = graphics!;
    if (storage != null) result['Armazenamento'] = storage!;
    return result;
  }

  bool get isEmpty => entries.isEmpty;
}

class GameScreenshot {
  final int id;
  final String image;

  const GameScreenshot({required this.id, required this.image});

  factory GameScreenshot.fromJson(Map<String, dynamic> json) {
    return GameScreenshot(
      id: JsonUtils.asInt(json['id']),
      image: JsonUtils.asString(json['image']),
    );
  }
}

class GameDetailModel {
  final int id;
  final String title;
  final String thumbnail;
  final String description;
  final String shortDescription;
  final String gameUrl;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;
  final String profileUrl;
  final String status;
  final SystemRequirements? requirements;
  final List<GameScreenshot> screenshots;

  const GameDetailModel({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.description,
    required this.shortDescription,
    required this.gameUrl,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    required this.profileUrl,
    required this.status,
    required this.requirements,
    required this.screenshots,
  });

  factory GameDetailModel.fromJson(Map<String, dynamic> json) {
    final rawRequirements = json['minimum_system_requirements'];
    final shortDescription = JsonUtils.asString(json['short_description']);
    final description = JsonUtils.asString(
      json['description'],
      fallback: shortDescription.isEmpty
          ? 'Este jogo não possui descrição disponível na API.'
          : shortDescription,
    );

    return GameDetailModel(
      id: JsonUtils.asInt(json['id']),
      title: JsonUtils.asString(json['title'], fallback: 'Jogo sem título'),
      thumbnail: JsonUtils.asString(json['thumbnail']),
      description: description,
      shortDescription: shortDescription,
      gameUrl: JsonUtils.asString(json['game_url']),
      genre: JsonUtils.asString(json['genre'], fallback: 'Não informado'),
      platform: JsonUtils.asString(json['platform'], fallback: 'Não informado'),
      publisher: JsonUtils.asString(json['publisher'], fallback: 'Não informado'),
      developer: JsonUtils.asString(json['developer'], fallback: 'Não informado'),
      releaseDate: JsonUtils.asString(json['release_date']),
      profileUrl: JsonUtils.asString(json['freetogame_profile_url']),
      status: JsonUtils.asString(json['status']),
      requirements: rawRequirements is Map
          ? SystemRequirements.fromJson(Map<String, dynamic>.from(rawRequirements))
          : null,
      screenshots: JsonUtils.asMapList(json['screenshots'])
          .map(GameScreenshot.fromJson)
          .where((shot) => shot.image.isNotEmpty)
          .toList(),
    );
  }

  GameModel toGameModel() {
    return GameModel(
      id: id,
      title: title,
      thumbnail: thumbnail,
      shortDescription: shortDescription,
      gameUrl: gameUrl,
      genre: genre,
      platform: platform,
      publisher: publisher,
      developer: developer,
      releaseDate: releaseDate,
      profileUrl: profileUrl,
    );
  }
}
