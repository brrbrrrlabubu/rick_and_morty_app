import 'package:flutter/material.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/presentation/theme/app_theme.dart';
import 'package:rick_and_morty_app/presentation/utils/character_formatters.dart';
import 'package:rick_and_morty_app/presentation/widgets/character_avatar.dart';
import 'package:rick_and_morty_app/presentation/widgets/favorite_button.dart';
import 'package:rick_and_morty_app/presentation/widgets/status_badge.dart';

final class CharacterCard extends StatelessWidget {
  const CharacterCard({
    required this.character,
    required this.heroTag,
    required this.onTap,
    super.key,
  });

  final Character character;
  final String heroTag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final formattedId = '#${character.id.toString().padLeft(3, '0')}';

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  CharacterAvatar(
                    imageUrl: character.imageUrl,
                    heroTag: heroTag,
                    size: null,
                    borderRadius: 0,
                    useMemoryCacheSize: false,
                  ),
                  Positioned(
                    left: 6,
                    top: 6,
                    right: 46,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: StatusBadge(
                        status: character.status,
                        onImageOverlay: true,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 6,
                    top: 6,
                    child: FavoriteButton(
                      character: character,
                      useFilledTonal: true,
                      compact: true,
                    ),
                  ),
                  Positioned(
                    left: 6,
                    bottom: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surface.withValues(alpha: 0.84),
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: colorScheme.primary.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        formattedId,
                        style: TextStyle(
                          fontFamily: AppTheme.monoFont,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.7),
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    character.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    character.species.isNotEmpty
                        ? character.species.toUpperCase()
                        : CharacterFormatters.locationLabel(
                            character.locationName,
                          ).toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTheme.monoFont,
                      fontSize: 10,
                      letterSpacing: 0.5,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
