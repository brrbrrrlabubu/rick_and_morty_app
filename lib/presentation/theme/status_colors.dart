import 'package:flutter/material.dart';

@immutable
final class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.alive,
    required this.dead,
    required this.unknown,
    required this.warning,
  });

  final Color alive;
  final Color dead;
  final Color unknown;
  final Color warning;

  static const StatusColors dark = StatusColors(
    alive: Color(0xFF00F5A0),
    dead: Color(0xFFFF3D6B),
    unknown: Color(0xFF7E93AD),
    warning: Color(0xFFFFB300),
  );

  @override
  StatusColors copyWith({
    Color? alive,
    Color? dead,
    Color? unknown,
    Color? warning,
  }) {
    return StatusColors(
      alive: alive ?? this.alive,
      dead: dead ?? this.dead,
      unknown: unknown ?? this.unknown,
      warning: warning ?? this.warning,
    );
  }

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) {
    if (other is! StatusColors) {
      return this;
    }
    return StatusColors(
      alive: Color.lerp(alive, other.alive, t) ?? alive,
      dead: Color.lerp(dead, other.dead, t) ?? dead,
      unknown: Color.lerp(unknown, other.unknown, t) ?? unknown,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
    );
  }
}

extension StatusColorsContext on BuildContext {
  StatusColors get statusColors =>
      Theme.of(this).extension<StatusColors>() ?? StatusColors.dark;
}
