import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/domain/usecases/get_character_detail.dart';
import 'package:rick_and_morty_app/presentation/blocs/character_detail/character_detail_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/character_detail/character_detail_event.dart';
import 'package:rick_and_morty_app/presentation/blocs/character_detail/character_detail_state.dart';
import 'package:rick_and_morty_app/presentation/theme/app_theme.dart';
import 'package:rick_and_morty_app/presentation/utils/app_exception_message.dart';
import 'package:rick_and_morty_app/presentation/utils/character_formatters.dart';
import 'package:rick_and_morty_app/presentation/widgets/character_avatar.dart';
import 'package:rick_and_morty_app/presentation/widgets/error_state_view.dart';
import 'package:rick_and_morty_app/presentation/widgets/favorite_button.dart';
import 'package:rick_and_morty_app/presentation/widgets/info_row_tile.dart';
import 'package:rick_and_morty_app/presentation/widgets/offline_banner.dart';
import 'package:rick_and_morty_app/presentation/widgets/status_badge.dart';

final class CharacterDetailPage extends StatelessWidget {
  const CharacterDetailPage({
    required this.characterId,
    required this.heroTag,
    this.previewCharacter,
    super.key,
  });

  final int characterId;
  final String heroTag;
  final Character? previewCharacter;

  static Future<void> open(
    BuildContext context, {
    required int characterId,
    required String heroTag,
    Character? previewCharacter,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => CharacterDetailPage(
          characterId: characterId,
          heroTag: heroTag,
          previewCharacter: previewCharacter,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CharacterDetailBloc>(
      create: (BuildContext context) => CharacterDetailBloc(
        getCharacterDetail: context.read<GetCharacterDetail>(),
        previewCharacter: previewCharacter,
      )..add(CharacterDetailRequested(characterId)),
      child: _CharacterDetailView(
        characterId: characterId,
        heroTag: heroTag,
      ),
    );
  }
}

final class _CharacterDetailView extends StatelessWidget {
  const _CharacterDetailView({
    required this.characterId,
    required this.heroTag,
  });

  final int characterId;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => unawaited(Navigator.of(context).maybePop()),
          tooltip: 'Назад',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          'ДОСЬЕ #${characterId.toString().padLeft(3, '0')}',
        ),
        actions: <Widget>[
          BlocBuilder<CharacterDetailBloc, CharacterDetailState>(
            builder: (BuildContext context, CharacterDetailState state) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FavoriteButton(
                  character: state.character,
                  useFilledTonal: true,
                  compact: true,
                ),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
      ),
      body: BlocBuilder<CharacterDetailBloc, CharacterDetailState>(
        builder: (BuildContext context, CharacterDetailState state) {
          final character = state.character;

          if (state.status == CharacterDetailStatus.failure ||
              (state.status == CharacterDetailStatus.loading &&
                  character == null)) {
            return state.status == CharacterDetailStatus.loading
                ? const Center(child: CircularProgressIndicator())
                : ErrorStateView(
                    message: state.error?.toUiMessage() ??
                        'Не удалось загрузить персонажа.',
                    onRetry: () => context
                        .read<CharacterDetailBloc>()
                        .add(CharacterDetailRequested(characterId)),
                  );
          }

          if (character == null) {
            return const SizedBox.shrink();
          }

          final showTopProgress =
              state.isRefreshing && !state.isOfflineFallback;

          return Column(
            children: <Widget>[
              if (showTopProgress) const LinearProgressIndicator(minHeight: 2),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  children: <Widget>[
                    if (state.isOfflineFallback &&
                        state.error != null) ...<Widget>[
                      OfflineBanner(
                        message: state.error!.toOfflineFallbackMessage(),
                        isRefreshing: state.isRefreshing,
                        onRefresh: () => context
                            .read<CharacterDetailBloc>()
                            .add(CharacterDetailRequested(characterId)),
                      ),
                      const SizedBox(height: 16),
                    ],
                    // Framed Sci-Fi Portrait
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: colorScheme.primary.withValues(alpha: 0.5),
                        ),
                      ),
                      child: AspectRatio(
                        aspectRatio: 1.15,
                        child: CharacterAvatar(
                          imageUrl: character.imageUrl,
                          heroTag: heroTag,
                          size: null,
                          useMemoryCacheSize: false,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      character.name,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        StatusBadge(
                          status: character.status,
                          compact: false,
                        ),
                        if (character.species.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(2),
                              border: Border.all(
                                color: colorScheme.outlineVariant,
                              ),
                            ),
                            child: Text(
                              character.species.toUpperCase(),
                              style: TextStyle(
                                fontFamily: AppTheme.monoFont,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.7,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      '// ТЕЛЕМЕТРИЯ ОБЪЕКТА',
                      style: TextStyle(
                        fontFamily: AppTheme.monoFont,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // 2x2 Telemetry Grid
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: InfoRowTile(
                            icon: Icons.wc_rounded,
                            label: 'Пол',
                            value: CharacterFormatters.genderLabel(
                              character.gender,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InfoRowTile(
                            icon: Icons.movie_outlined,
                            label: 'Эпизодов',
                            value: '${character.episodeCount}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    InfoRowTile(
                      icon: Icons.public_rounded,
                      label: 'Происхождение',
                      value: CharacterFormatters.locationLabel(
                        character.originName,
                      ),
                    ),
                    const SizedBox(height: 10),
                    InfoRowTile(
                      icon: Icons.location_on_outlined,
                      label: 'Последнее местоположение',
                      value: CharacterFormatters.locationLabel(
                        character.locationName,
                      ),
                    ),
                    if (character.type.trim().isNotEmpty) ...<Widget>[
                      const SizedBox(height: 10),
                      InfoRowTile(
                        icon: Icons.category_outlined,
                        label: 'Подтип',
                        value: character.type,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
