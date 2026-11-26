import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class UrlOpener {
  UrlOpener._();

  static Future<void> open(String rawUrl) async {
    final url = rawUrl.trim();
    final uri = url.isEmpty ? null : Uri.tryParse(url);

    if (uri == null || !uri.hasScheme) {
      _notifyFailure();
      return;
    }

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) _notifyFailure();
    } catch (_) {
      _notifyFailure();
    }
  }

  static void _notifyFailure() {
    Get.snackbar(
      'Link indisponível',
      'Não foi possível abrir este endereço.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }
}
