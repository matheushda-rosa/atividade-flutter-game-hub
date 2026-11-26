class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'https://www.freetogame.com/api';
  static const String sourceSite = 'https://www.freetogame.com';
  static const String sourceLabel = 'FreeToGame.com';

  static const String corsProxy = '';

  static const String imageProxy = 'https://images.weserv.nl/?url=';

  static bool get usesProxy => corsProxy.isNotEmpty;

  static String imageUrl(String url) {
    final target = url.trim();
    if (target.isEmpty || imageProxy.isEmpty) return target;
    return '$imageProxy${Uri.encodeComponent(target)}';
  }

  static String proxiedUrl(String path, Map<String, dynamic>? query) {
    final target = Uri.parse('$baseUrl$path').replace(
      queryParameters: query?.map((key, value) => MapEntry(key, '$value')),
    );
    return '$corsProxy${Uri.encodeComponent(target.toString())}';
  }
}
