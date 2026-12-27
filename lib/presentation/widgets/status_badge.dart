import 'package:flutter/material.dart';
import 'package:rick_and_morty_app/domain/entities/character_status.dart';
import 'package:rick_and_morty_app/presentation/theme/app_theme.dart';
import 'package:rick_and_morty_app/presentation/theme/status_colors.dart';
import 'package:rick_and_morty_app/presentation/utils/character_formatters.dart';

final class StatusBadge extends StatelessWidget {
  const StatusBadge({
    required this.status,
    this.species,
    this.compact = true,
    this.onImageOverlay = false,
    super.key,
  });

  final CharacterStatus status;
  final String? species;
  final bool compact;
  final bool onImageOverlay;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final statusColors = context.statusColors;
    final accentColor = switch (status) {
      CharacterStatus.alive => statusColors.alive,
      CharacterStatus.dead => statusColors.dead,
      CharacterStatus.unknown => statusColors.unknown,
    };

    final statusText = CharacterFormatters.statusLabel(status).toUpperCase();
    final label = species != null && species!.isNotEmpty
        ? '$statusText · ${species!.toUpperCase()}'
        : statusText;

    final backgroundColor = onImageOverlay
        ? colorScheme.surface.withValues(alpha: 0.86)
        : accentColor.withValues(alpha: 0.12);

    return Semantics(
      label: 'Статус: ${CharacterFormatters.statusLabel(status)}',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 10,
          vertical: compact ? 3 : 5,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(
            color: accentColor.withValues(alpha: onImageOverlay ? 0.85 : 0.6),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(1),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.55),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTheme.monoFont,
                  fontSize: compact ? 9.5 : 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: onImageOverlay ? accentColor : colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
