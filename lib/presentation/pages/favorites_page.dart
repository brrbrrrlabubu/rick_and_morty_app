import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_event.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_state.dart';
import 'package:rick_and_morty_app/presentation/pages/character_detail_page.dart';
import 'package:rick_and_morty_app/presentation/theme/app_theme.dart';
import 'package:rick_and_morty_app/presentation/utils/app_exception_message.dart';
import 'package:rick_and_morty_app/presentation/widgets/character_card.dart';
import 'package:rick_and_morty_app/presentation/widgets/empty_state_view.dart';
import 'package:rick_and_morty_app/presentation/widgets/error_state_view.dart';

final class FavoritesPage extends StatefulWidget {
  const FavoritesPage({
    required this.visibleTab,
    super.key,
  });

  final ValueListenable<int> visibleTab;

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<Character> _previousItems = const <Character>[];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: BlocSelector<FavoritesBloc, FavoritesState, int>(
          selector: (FavoritesState state) => state.items.length,
          builder: (BuildContext context, int count) {
            return Row(
              children: <Widget>[
                Text(
                  '// ',
                  style: TextStyle(
                    fontFamily: AppTheme.monoFont,
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text('АРХИВ [$count]'),
              ],
            );
          },
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
      ),
      body: BlocConsumer<FavoritesBloc, FavoritesState>(
        listenWhen: (FavoritesState prev, FavoritesState next) =>
            prev.status == FavoritesStatus.loaded &&
            next.status == FavoritesStatus.loaded &&
            prev.items != next.items,
        listener: (BuildContext context, FavoritesState state) {
          _handleItemsChanged(state.items);
        },
        builder: (BuildContext context, FavoritesState state) {
          _previousItems = state.items;

          return switch (state.status) {
            FavoritesStatus.initial ||
            FavoritesStatus.loading =>
              const Center(child: CircularProgressIndicator()),
            FavoritesStatus.failure => ErrorStateView(
                message: state.error?.toUiMessage() ??
                    'Не удалось загрузить избранное.',
                onRetry: () =>
                    context.read<FavoritesBloc>().add(const FavoritesStarted()),
              ),
            FavoritesStatus.loaded => state.items.isEmpty
                ? const EmptyStateView(
                    icon: Icons.bookmark_border_rounded,
                    title: 'Архив пуст',
                    subtitle:
                        'Нажмите на закладку у персонажа, чтобы сохранить его для быстрого и офлайн-доступа.',
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.74,
                    ),
                    itemCount: state.items.length,
                    itemBuilder: (BuildContext context, int index) {
                      final character = state.items[index];
                      final heroTag = 'favorites_${character.id}';

                      return CharacterCard(
                        key: ValueKey<int>(character.id),
                        character: character,
                        heroTag: heroTag,
                        onTap: () => unawaited(
                          CharacterDetailPage.open(
                            context,
                            characterId: character.id,
                            heroTag: heroTag,
                            previewCharacter: character,
                          ),
                        ),
                      );
                    },
                  ),
          };
        },
      ),
    );
  }

  void _handleItemsChanged(List<Character> items) {
    final currentIds = items.map((Character item) => item.id).toSet();
    final removed =
        _previousItems.where((Character item) => !currentIds.contains(item.id));
    final removedCharacter = removed.isEmpty ? null : removed.first;
    _previousItems = items;

    if (removedCharacter != null && widget.visibleTab.value == 1) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('«${removedCharacter.name}» удалён из архива'),
            action: SnackBarAction(
              label: 'ОТМЕНИТЬ',
              onPressed: () => context
                  .read<FavoritesBloc>()
                  .add(FavoriteToggled(removedCharacter)),
            ),
          ),
        );
    }
  }
}
