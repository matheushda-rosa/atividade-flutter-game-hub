import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'controllers/favorite_controller.dart';
import 'controllers/game_controller.dart';
import 'screens/game_list_page.dart';
import 'services/game_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await GetStorage.init();
  } catch (_) {
    debugPrint('GetStorage indisponível: os favoritos não serão persistidos.');
  }

  Get.put<GameService>(GameService(), permanent: true);
  Get.put<FavoriteController>(FavoriteController(), permanent: true);
  Get.put<GameController>(GameController(), permanent: true);

  runApp(const GameHubApp());
}

class GameHubApp extends StatelessWidget {
  const GameHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Game Hub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      defaultTransition: Transition.cupertino,
      home: const GameListPage(),
    );
  }
}
