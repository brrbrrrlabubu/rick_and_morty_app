import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_event.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_state.dart';

final class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    required this.character,
    this.useFilledTonal = false,
    this.compact = false,
    super.key,
  });

  final Character? character;
  final bool useFilledTonal;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final target = character;

    return BlocSelector<FavoritesBloc, FavoritesState, bool>(
      selector: (FavoritesState state) =>
          target != null && state.isFavorite(target.id),
      builder: (BuildContext context, bool isFavorite) {
        final icon = AnimatedSwitcher(
          duration: const Duration(milliseconds: 160),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return ScaleTransition(
              scale: Tween<double>(begin: 0.7, end: 1).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
              ),
              child: child,
            );
          },
          child: Icon(
            isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            key: ValueKey<bool>(isFavorite),
            size: compact ? 18 : 22,
            color:
                isFavorite ? colorScheme.primary : colorScheme.onSurfaceVariant,
          ),
        );

        final tooltip =
            isFavorite ? 'Удалить из избранного' : 'Добавить в избранное';

        final VoidCallback? onPressed = target == null
            ? null
            : () {
                unawaited(HapticFeedback.lightImpact());
                context.read<FavoritesBloc>().add(FavoriteToggled(target));
              };

        final minDim = compact ? 36.0 : 44.0;
        final constraints = BoxConstraints(minWidth: minDim, minHeight: minDim);

        return Semantics(
          label: tooltip,
          button: true,
          enabled: target != null,
          child: useFilledTonal
              ? IconButton(
                  onPressed: onPressed,
                  tooltip: tooltip,
                  constraints: constraints,
                  padding: EdgeInsets.all(compact ? 6 : 8),
                  style: IconButton.styleFrom(
                    backgroundColor:
                        colorScheme.surface.withValues(alpha: 0.86),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(3),
                      side: BorderSide(
                        color: isFavorite
                            ? colorScheme.primary.withValues(alpha: 0.85)
                            : colorScheme.outlineVariant,
                      ),
                    ),
                  ),
                  icon: icon,
                )
              : IconButton(
                  onPressed: onPressed,
                  tooltip: tooltip,
                  constraints: constraints,
                  icon: icon,
                ),
        );
      },
    );
  }
}
