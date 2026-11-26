class Formatters {
  Formatters._();

  static const String unknown = 'Não informado';

  static String platform(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return unknown;

    final lower = value.toLowerCase();
    final hasWindows = lower.contains('windows');
    final hasBrowser = lower.contains('browser');

    if (hasWindows && hasBrowser) return 'Windows + Navegador';
    if (hasWindows) return 'Windows';
    if (hasBrowser) return 'Navegador';
    return value;
  }

  static String releaseDate(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return unknown;

    final parsed = DateTime.tryParse(value);
    if (parsed == null) return value;

    final day = parsed.day.toString().padLeft(2, '0');
    final month = parsed.month.toString().padLeft(2, '0');
    return '$day/$month/${parsed.year}';
  }

  static String releaseYear(String raw) {
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return unknown;
    return parsed.year.toString();
  }
}
