import 'package:flutter/material.dart';
import 'package:rick_and_morty_app/presentation/theme/app_theme.dart';

final class SearchBarWidget extends StatelessWidget {
  const SearchBarWidget({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (
        BuildContext context,
        TextEditingValue value,
        Widget? child,
      ) {
        final hasText = value.text.isNotEmpty;
        return TextField(
          controller: controller,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textInputAction: TextInputAction.search,
          autocorrect: false,
          style: TextStyle(
            fontFamily: AppTheme.monoFont,
            fontSize: 13.5,
            color: colorScheme.onSurface,
          ),
          decoration: InputDecoration(
            hintText: 'ПОИСК_ПО_ИМЕНИ...',
            prefixIcon: Icon(
              Icons.terminal_rounded,
              color: colorScheme.primary,
              size: 20,
            ),
            suffixIcon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 140),
              child: hasText
                  ? IconButton(
                      key: const ValueKey<String>('clear_search_button'),
                      onPressed: onClear,
                      tooltip: 'Очистить поиск',
                      constraints: const BoxConstraints(
                        minWidth: 44,
                        minHeight: 44,
                      ),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    )
                  : const SizedBox.shrink(
                      key: ValueKey<String>('empty_suffix'),
                    ),
            ),
          ),
        );
      },
    );
  }
}
