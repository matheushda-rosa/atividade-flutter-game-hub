import 'json_utils.dart';

class GameModel {
  final int id;
  final String title;
  final String thumbnail;
  final String shortDescription;
  final String gameUrl;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;
  final String profileUrl;

  const GameModel({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.shortDescription,
    required this.gameUrl,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    required this.profileUrl,
  });

  factory GameModel.fromJson(Map<String, dynamic> json) {
    return GameModel(
      id: JsonUtils.asInt(json['id']),
      title: JsonUtils.asString(json['title'], fallback: 'Jogo sem título'),
      thumbnail: JsonUtils.asString(json['thumbnail']),
      shortDescription: JsonUtils.asString(json['short_description']),
      gameUrl: JsonUtils.asString(json['game_url']),
      genre: JsonUtils.asString(json['genre'], fallback: 'Não informado'),
      platform: JsonUtils.asString(json['platform'], fallback: 'Não informado'),
      publisher: JsonUtils.asString(json['publisher'], fallback: 'Não informado'),
      developer: JsonUtils.asString(json['developer'], fallback: 'Não informado'),
      releaseDate: JsonUtils.asString(json['release_date']),
      profileUrl: JsonUtils.asString(json['freetogame_profile_url']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'thumbnail': thumbnail,
      'short_description': shortDescription,
      'game_url': gameUrl,
      'genre': genre,
      'platform': platform,
      'publisher': publisher,
      'developer': developer,
      'release_date': releaseDate,
      'freetogame_profile_url': profileUrl,
    };
  }

  @override
  bool operator ==(Object other) => other is GameModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
