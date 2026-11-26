import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../components/filter_sheet.dart';
import '../components/game_card.dart';
import '../components/page_body.dart';
import '../components/source_link.dart';
import '../components/state_views.dart';
import '../components/tag_chip.dart';
import '../controllers/favorite_controller.dart';
import '../controllers/game_controller.dart';
import '../theme/app_theme.dart';
import 'favorite_page.dart';
import 'game_detail_page.dart';

class GameListPage extends StatefulWidget {
  const GameListPage({super.key});

  @override
  State<GameListPage> createState() => _GameListPageState();
}

class _GameListPageState extends State<GameListPage> {
  final GameController _controller = Get.find<GameController>();
  final FavoriteController _favorites = Get.find<FavoriteController>();
  final TextEditingController _searchField = TextEditingController();

  @override
  void dispose() {
    _searchField.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Hub'),
        actions: [
          Obx(
            () => IconButton(
              tooltip: 'Atualizar listagem',
              onPressed: _controller.isLoading.value ? null : _controller.reload,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Obx(
              () => _FavoriteAction(
                count: _favorites.total,
                onPressed: () => Get.to(() => const FavoritePage()),
              ),
            ),
          ),
        ],
      ),
      body: PageBody(
        maxWidth: 1240,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchField,
                      onChanged: _controller.updateSearch,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Buscar jogo pelo nome',
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        suffixIcon: Obx(
                          () => _controller.isSearching
                              ? IconButton(
                                  tooltip: 'Limpar busca',
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                  onPressed: () {
                                    _searchField.clear();
                                    _controller.clearSearch();
                                  },
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Obx(
                    () => _FilterButton(
                      isActive: _controller.hasActiveFilters,
                      onPressed: FilterSheet.show,
                    ),
                  ),
                ],
              ),
            ),
            Obx(() {
              if (!_controller.hasActiveFilters) return const SizedBox.shrink();
              return _ActiveFilterBar(controller: _controller);
            }),
            Expanded(
              child: Obx(() {
                if (_controller.isLoading.value && _controller.games.isEmpty) {
                  return const LoadingView();
                }

                if (_controller.errorMessage.value.isNotEmpty) {
                  return ErrorView(
                    message: _controller.errorMessage.value,
                    onRetry: _controller.reload,
                  );
                }

                final games = _controller.visibleGames;

                if (games.isEmpty) {
                  return _controller.isSearching
                      ? EmptyView(
                          title: 'Nenhum jogo encontrado',
                          message:
                              'Nenhum resultado para "${_controller.searchTerm.value.trim()}". Tente outro termo.',
                          action: OutlinedButton.icon(
                            onPressed: () {
                              _searchField.clear();
                              _controller.clearSearch();
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: const Text('Limpar busca'),
                          ),
                        )
                      : EmptyView(
                          icon: Icons.filter_alt_off_rounded,
                          title: 'Nenhum jogo para estes filtros',
                          message: 'A API não retornou jogos com a combinação selecionada.',
                          action: OutlinedButton.icon(
                            onPressed: _controller.clearFilters,
                            icon: const Icon(Icons.layers_clear_rounded, size: 18),
                            label: const Text('Limpar filtros'),
                          ),
                        );
                }

                return RefreshIndicator(
                  onRefresh: _controller.reload,
                  color: AppColors.accent,
                  backgroundColor: AppColors.surface,
                  child: GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 230,
                      mainAxisExtent: 252,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: games.length,
                    itemBuilder: (context, index) {
                      final game = games[index];
                      return GameCard(
                        game: game,
                        onTap: () => GameDetailPage.open(game),
                      );
                    },
                  ),
                );
              }),
            ),
            Obx(
              () => _controller.games.isEmpty
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        '${_controller.visibleGames.length} de ${_controller.games.length} jogo(s)',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                      ),
                    ),
            ),
            const SourceLink(compact: true),
          ],
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.isActive, required this.onPressed});

  final bool isActive;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? AppColors.accentSoft : AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(
            Icons.tune_rounded,
            size: 21,
            color: isActive ? AppColors.accent : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _FavoriteAction extends StatelessWidget {
  const _FavoriteAction({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'Jogos favoritos',
          onPressed: onPressed,
          icon: const Icon(Icons.favorite_rounded),
        ),
        if (count > 0)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              constraints: const BoxConstraints(minWidth: 17),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                count > 99 ? '99+' : '$count',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF07130C),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ActiveFilterBar extends StatelessWidget {
  const _ActiveFilterBar({required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];

    if (controller.platform.value != GameController.defaultPlatform) {
      chips.add(TagChip(
        label: controller.platformLabel,
        icon: Icons.devices_outlined,
        highlighted: true,
      ));
    }

    if (controller.category.value != GameController.defaultCategory) {
      chips.add(TagChip(
        label: controller.categoryLabel,
        icon: Icons.category_outlined,
        highlighted: true,
      ));
    }

    if (controller.sortBy.value != GameController.defaultSort) {
      chips.add(TagChip(
        label: controller.sortLabel,
        icon: Icons.sort_rounded,
        highlighted: true,
      ));
    }

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final chip in chips)
            Padding(padding: const EdgeInsets.only(right: 8), child: Center(child: chip)),
          Center(
            child: TagChip(
              label: 'Limpar',
              icon: Icons.close_rounded,
              onTap: controller.clearFilters,
            ),
          ),
        ],
      ),
    );
  }
}
