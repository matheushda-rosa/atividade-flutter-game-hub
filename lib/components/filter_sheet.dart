import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/game_controller.dart';
import '../theme/app_theme.dart';
import 'tag_chip.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key});

  static void show() {
    Get.bottomSheet(
      const FilterSheet(),
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
    );
  }

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  final GameController _controller = Get.find<GameController>();

  late String _platform;
  late String _category;
  late String _sortBy;

  @override
  void initState() {
    super.initState();
    _platform = _controller.platform.value;
    _category = _controller.category.value;
    _sortBy = _controller.sortBy.value;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Filtros e ordenação',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    onPressed: Get.back,
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Fechar',
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Cada seleção gera uma nova requisição à API.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
              ),
              const SizedBox(height: 22),
              const _Label('Plataforma'),
              _OptionGroup(
                options: GameController.platformOptions,
                selected: _platform,
                onSelected: (value) => setState(() => _platform = value),
              ),
              const SizedBox(height: 22),
              const _Label('Categoria'),
              _OptionGroup(
                options: GameController.categoryOptions,
                selected: _category,
                onSelected: (value) => setState(() => _category = value),
              ),
              const SizedBox(height: 22),
              const _Label('Ordenação'),
              DropdownButtonFormField<String>(
                value: _sortBy,
                dropdownColor: AppColors.surfaceHigh,
                borderRadius: BorderRadius.circular(14),
                icon: const Icon(Icons.expand_more_rounded),
                items: GameController.sortOptions.entries
                    .map((entry) => DropdownMenuItem<String>(
                          value: entry.key,
                          child: Text(entry.value),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _sortBy = value);
                },
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _apply,
                icon: const Icon(Icons.filter_alt_rounded, size: 18),
                label: const Text('Aplicar filtros'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _clear,
                icon: const Icon(Icons.layers_clear_rounded, size: 18),
                label: const Text('Limpar filtros'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _apply() {
    Get.back();
    _controller.applyFilters(
      newPlatform: _platform,
      newCategory: _category,
      newSortBy: _sortBy,
    );
  }

  void _clear() {
    Get.back();
    _controller.clearFilters();
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.9,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

class _OptionGroup extends StatelessWidget {
  const _OptionGroup({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final Map<String, String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.entries.map((entry) {
        final isSelected = entry.key == selected;
        return TagChip(
          label: entry.value,
          icon: isSelected ? Icons.check_rounded : null,
          highlighted: isSelected,
          onTap: () => onSelected(entry.key),
        );
      }).toList(),
    );
  }
}
