import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../components/game_thumbnail.dart';
import '../components/page_body.dart';
import '../components/source_link.dart';
import '../components/state_views.dart';
import '../components/tag_chip.dart';
import '../controllers/favorite_controller.dart';
import '../models/game_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'game_detail_page.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = Get.find<FavoriteController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoritos'),
        actions: [
          Obx(
            () => favorites.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: 'Remover todos',
                    onPressed: favorites.clearAll,
                    icon: const Icon(Icons.delete_sweep_rounded),
                  ),
          ),
        ],
      ),
      body: PageBody(
        maxWidth: 820,
        child: Obx(() {
          if (favorites.isEmpty) {
            return EmptyView(
              icon: Icons.favorite_border_rounded,
              title: 'Sua lista está vazia',
              message:
                  'Abra um jogo na listagem e toque em "Adicionar aos favoritos" para montar sua lista.',
              action: FilledButton.icon(
                onPressed: Get.back,
                icon: const Icon(Icons.explore_outlined, size: 18),
                label: const Text('Explorar jogos'),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: favorites.total,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final game = favorites.favorites[index];
                    return _FavoriteTile(
                      game: game,
                      onRemove: () => favorites.remove(game.id),
                    );
                  },
                ),
              ),
              Text(
                '${favorites.total} jogo(s) favorito(s)',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const SourceLink(compact: true),
            ],
          );
        }),
      ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({required this.game, required this.onRemove});

  final GameModel game;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => GameDetailPage.open(game),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              SizedBox(
                width: 104,
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: GameThumbnail(imageUrl: game.thumbnail, borderRadius: 10),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      game.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${game.genre} · ${Formatters.platform(game.platform)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TagChip(
                label: 'Remover',
                icon: Icons.delete_outline_rounded,
                onTap: onRemove,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
