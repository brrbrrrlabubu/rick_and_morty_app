import 'package:flutter/material.dart';
import 'package:rick_and_morty_app/presentation/theme/app_theme.dart';
import 'package:rick_and_morty_app/presentation/theme/status_colors.dart';

final class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    required this.message,
    required this.isRefreshing,
    required this.onRefresh,
    super.key,
  });

  final String message;
  final bool isRefreshing;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final warningColor = context.statusColors.warning;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: warningColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: warningColor.withValues(alpha: 0.65),
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.wifi_off_rounded,
            size: 18,
            color: warningColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '[OFFLINE] $message',
              style: TextStyle(
                fontFamily: AppTheme.monoFont,
                fontSize: 11.5,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: isRefreshing ? null : onRefresh,
            style: TextButton.styleFrom(
              foregroundColor: warningColor,
              textStyle: const TextStyle(
                fontFamily: AppTheme.monoFont,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: isRefreshing
                ? SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: warningColor,
                    ),
                  )
                : const Text('ОБНОВИТЬ'),
          ),
        ],
      ),
    );
  }
}
