import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../components/game_thumbnail.dart';
import '../components/page_body.dart';
import '../components/section_card.dart';
import '../components/source_link.dart';
import '../components/state_views.dart';
import '../components/tag_chip.dart';
import '../controllers/favorite_controller.dart';
import '../controllers/game_detail_controller.dart';
import '../models/game_detail_model.dart';
import '../models/game_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/url_opener.dart';

class GameDetailPage extends StatelessWidget {
  const GameDetailPage({super.key, required this.game});

  final GameModel game;

  static void open(GameModel game) {
    Get.to(
      () => GameDetailPage(game: game),
      binding: BindingsBuilder(() {
        Get.put<GameDetailController>(GameDetailController(gameId: game.id));
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GameDetailController>();
    final favorites = Get.find<FavoriteController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes'),
        actions: [
          Obx(
            () => IconButton(
              onPressed: () => favorites.toggle(
                controller.game.value?.toGameModel() ?? game,
              ),
              tooltip: favorites.isFavorite(game.id)
                  ? 'Remover dos favoritos'
                  : 'Adicionar aos favoritos',
              icon: Icon(
                favorites.isFavorite(game.id)
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: favorites.isFavorite(game.id) ? AppColors.accent : null,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: PageBody(
        maxWidth: 760,
        child: Obx(() {
          final detail = controller.game.value;

          if (controller.isLoading.value && detail == null) {
            return const LoadingView(message: 'Carregando detalhes...');
          }

          if (detail == null) {
            return ErrorView(
              message: controller.errorMessage.value.isEmpty
                  ? 'Não foi possível obter os dados deste jogo.'
                  : controller.errorMessage.value,
              onRetry: controller.loadDetail,
            );
          }

          return _DetailContent(detail: detail);
        }),
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.detail});

  final GameDetailModel detail;

  @override
  Widget build(BuildContext context) {
    final favorites = Get.find<FavoriteController>();
    final requirements = detail.requirements?.entries ?? const <String, String>{};

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GameThumbnail(imageUrl: detail.thumbnail, height: 250, borderRadius: 18),
          const SizedBox(height: 22),
          Text(
            detail.title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.2),
          ),
          const SizedBox(height: 6),
          Text(
            detail.developer,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13.5),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              TagChip(label: detail.genre, icon: Icons.sports_esports_outlined),
              TagChip(
                label: Formatters.platform(detail.platform),
                icon: Icons.devices_outlined,
              ),
              TagChip(
                label: Formatters.releaseYear(detail.releaseDate),
                icon: Icons.calendar_today_outlined,
              ),
            ],
          ),
          const SizedBox(height: 24),
          SectionCard(
            title: 'Sobre o jogo',
            child: Text(
              detail.description,
              style: const TextStyle(fontSize: 14, height: 1.65),
            ),
          ),
          if (detail.screenshots.isNotEmpty) ...[
            const SizedBox(height: 14),
            SectionCard(
              title: 'Imagens',
              padding: const EdgeInsets.fromLTRB(18, 18, 0, 18),
              child: SizedBox(
                height: 128,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(right: 18),
                  itemCount: detail.screenshots.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) => SizedBox(
                    width: 220,
                    child: GameThumbnail(
                      imageUrl: detail.screenshots[index].image,
                      borderRadius: 12,
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          SectionCard(
            title: 'Informações',
            child: InfoList(
              entries: {
                'Desenvolvedora': detail.developer,
                'Publicadora': detail.publisher,
                'Gênero': detail.genre,
                'Plataforma': Formatters.platform(detail.platform),
                'Lançamento': Formatters.releaseDate(detail.releaseDate),
              },
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Requisitos mínimos',
            child: requirements.isEmpty
                ? const Text(
                    'A API não informou requisitos mínimos para este jogo.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.5),
                  )
                : InfoList(entries: requirements),
          ),
          const SizedBox(height: 26),
          FilledButton.icon(
            onPressed: () => UrlOpener.open(detail.gameUrl),
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label: const Text('Site oficial do jogo'),
          ),
          const SizedBox(height: 10),
          Obx(() {
            final isFavorite = favorites.isFavorite(detail.id);
            return OutlinedButton.icon(
              onPressed: () => favorites.toggle(detail.toGameModel()),
              icon: Icon(
                isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: 18,
                color: isFavorite ? AppColors.accent : null,
              ),
              label: Text(isFavorite ? 'Remover dos favoritos' : 'Adicionar aos favoritos'),
            );
          }),
          const SizedBox(height: 16),
          const SourceLink(compact: true),
        ],
      ),
    );
  }
}
