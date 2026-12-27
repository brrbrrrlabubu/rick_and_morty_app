import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/characters/characters_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/characters/characters_event.dart';
import 'package:rick_and_morty_app/presentation/blocs/characters/characters_state.dart';
import 'package:rick_and_morty_app/presentation/pages/character_detail_page.dart';
import 'package:rick_and_morty_app/presentation/theme/app_theme.dart';
import 'package:rick_and_morty_app/presentation/utils/app_exception_message.dart';
import 'package:rick_and_morty_app/presentation/widgets/character_card.dart';
import 'package:rick_and_morty_app/presentation/widgets/character_skeleton_list.dart';
import 'package:rick_and_morty_app/presentation/widgets/empty_state_view.dart';
import 'package:rick_and_morty_app/presentation/widgets/error_state_view.dart';
import 'package:rick_and_morty_app/presentation/widgets/search_bar_widget.dart';

final class CharactersListPage extends StatefulWidget {
  const CharactersListPage({super.key});

  @override
  State<CharactersListPage> createState() => _CharactersListPageState();
}

class _CharactersListPageState extends State<CharactersListPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    final position = _scrollController.position;
    if (!position.hasContentDimensions || position.maxScrollExtent <= 0) {
      return;
    }
    if (position.pixels < position.maxScrollExtent * 0.85) {
      return;
    }

    final bloc = context.read<CharactersBloc>();
    final state = bloc.state;
    if (state.status == CharactersStatus.success &&
        state.hasNextPage &&
        !state.isLoadingMore &&
        state.paginationError == null) {
      bloc.add(const CharactersNextPageRequested());
    }
  }

  Future<void> _onRefresh() async {
    final bloc = context.read<CharactersBloc>();
    final previousGeneration = bloc.state.generation;
    bloc.add(const CharactersRefreshed());
    await bloc.stream
        .firstWhere(
          (CharactersState state) =>
              state.generation > previousGeneration &&
              state.status != CharactersStatus.loading,
          orElse: () => bloc.state,
        )
        .timeout(
          const Duration(seconds: 15),
          onTimeout: () => bloc.state,
        );
  }

  void _resetSearch() {
    _searchController.clear();
    context
        .read<CharactersBloc>()
        .add(const CharactersSearchChanged('', immediate: true));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            Text(
              '// ',
              style: TextStyle(
                fontFamily: AppTheme.monoFont,
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Text('ПЕРСОНАЖИ'),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
      ),
      body: MultiBlocListener(
        listeners: <BlocListener<dynamic, dynamic>>[
          BlocListener<CharactersBloc, CharactersState>(
            listenWhen: (CharactersState prev, CharactersState next) =>
                prev.actionErrorNonce != next.actionErrorNonce &&
                next.actionError != null,
            listener: (BuildContext context, CharactersState state) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text(state.actionError!.toUiMessage())),
                );
            },
          ),
          BlocListener<CharactersBloc, CharactersState>(
            listenWhen: (CharactersState prev, CharactersState next) =>
                prev.query != next.query,
            listener: (BuildContext context, CharactersState state) {
              if (_searchController.text != state.query &&
                  _searchController.text.trim() != state.query) {
                _searchController.value = TextEditingValue(
                  text: state.query,
                  selection: TextSelection.collapsed(
                    offset: state.query.length,
                  ),
                );
              }
              if (_scrollController.hasClients) {
                _scrollController.jumpTo(0);
              }
            },
          ),
        ],
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: SearchBarWidget(
                controller: _searchController,
                onChanged: (String query) => context
                    .read<CharactersBloc>()
                    .add(CharactersSearchChanged(query)),
                onSubmitted: (String query) => context
                    .read<CharactersBloc>()
                    .add(CharactersSearchChanged(query, immediate: true)),
                onClear: _resetSearch,
              ),
            ),
            Expanded(
              child: BlocBuilder<CharactersBloc, CharactersState>(
                builder: (BuildContext context, CharactersState state) {
                  return switch (state.status) {
                    CharactersStatus.initial ||
                    CharactersStatus.loading =>
                      const CharacterSkeletonList(),
                    CharactersStatus.failure => RefreshIndicator(
                        onRefresh: _onRefresh,
                        child: CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: <Widget>[
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: ErrorStateView(
                                message: state.error?.toUiMessage() ??
                                    'Не удалось загрузить персонажей.',
                                onRetry: () => context
                                    .read<CharactersBloc>()
                                    .add(const CharactersRefreshed()),
                              ),
                            ),
                          ],
                        ),
                      ),
                    CharactersStatus.empty => RefreshIndicator(
                        onRefresh: _onRefresh,
                        child: CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: <Widget>[
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: EmptyStateView(
                                icon: Icons.search_off_rounded,
                                title: 'Ничего не найдено',
                                subtitle: state.query.isNotEmpty
                                    ? 'По запросу «${state.query}» совпадений нет.'
                                    : 'База персонажей пуста.',
                                actionLabel: state.query.isNotEmpty
                                    ? 'Сбросить поиск'
                                    : null,
                                onAction: state.query.isNotEmpty
                                    ? _resetSearch
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    CharactersStatus.success => RefreshIndicator(
                        onRefresh: _onRefresh,
                        child: CustomScrollView(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          slivers: <Widget>[
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                              sliver: SliverGrid(
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 10,
                                  crossAxisSpacing: 10,
                                  childAspectRatio: 0.74,
                                ),
                                delegate: SliverChildBuilderDelegate(
                                  (BuildContext context, int index) {
                                    final character = state.characters[index];
                                    final heroTag =
                                        'characters_${character.id}';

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
                                  childCount: state.characters.length,
                                ),
                              ),
                            ),
                            if (state.isLoadingMore)
                              const SliverToBoxAdapter(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                ),
                              )
                            else if (state.paginationError != null)
                              SliverToBoxAdapter(
                                child: _PaginationErrorFooter(
                                  message:
                                      state.paginationError?.toUiMessage() ??
                                          'Не удалось загрузить страницу.',
                                  onRetry: () => context
                                      .read<CharactersBloc>()
                                      .add(const CharactersNextPageRequested()),
                                ),
                              ),
                          ],
                        ),
                      ),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _PaginationErrorFooter extends StatelessWidget {
  const _PaginationErrorFooter({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        children: <Widget>[
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.monoFont,
              fontSize: 11.5,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('ПОВТОРИТЬ'),
          ),
        ],
      ),
    );
  }
}
