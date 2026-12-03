import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Deterministic Material-Icon avatar per apartment number until the resident
/// uploads their own custom profile photo.
class ApartmentAvatar extends StatelessWidget {
  final int aptNum;
  final String? avatarUrl;
  final Uint8List? localBytes;
  final double size;
  final double borderRadius;

  const ApartmentAvatar({
    super.key,
    required this.aptNum,
    this.avatarUrl,
    this.localBytes,
    this.size = 46,
    this.borderRadius = 14,
  });

  static const _icons = <IconData>[
    Icons.person_rounded,
    Icons.sentiment_satisfied_alt_rounded,
    Icons.mood_rounded,
    Icons.home_rounded,
    Icons.apartment_rounded,
    Icons.verified_user_rounded,
    Icons.shield_rounded,
    Icons.star_rounded,
  ];

  static const _gradients = <List<Color>>[
    [Color(0xFF164F9E), Color(0xFF3B8CE8)], // Deep Navy to Ice Blue
    [Color(0xFF2574D8), Color(0xFF63B3FF)], // Ice Blue to Sky Blue
    [Color(0xFF0C2244), Color(0xFF2574D8)], // Midnight Navy to Ice
    [Color(0xFF0E7490), Color(0xFF38BDF8)], // Glacier Cyan to Sky
    [Color(0xFF1D4ED8), Color(0xFF60A5FA)], // Frost Royal to Ice
    [Color(0xFF0C2244), Color(0xFF38A3D1)], // Deep Navy to Arctic Blue
  ];

  @override
  Widget build(BuildContext context) {
    final idx = (aptNum.abs() * 7 + 3);
    final icon = _icons[idx % _icons.length];
    final colors = _gradients[aptNum.abs() % _gradients.length];

    Widget fallback() => Icon(
          icon,
          size: size * 0.56,
          color: Colors.white,
        );

    final hasUrl = avatarUrl != null && avatarUrl!.trim().isNotEmpty;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: localBytes != null
          ? Image.memory(
              localBytes!,
              width: size,
              height: size,
              fit: BoxFit.cover,
            )
          : (hasUrl
              ? Image.network(
                  avatarUrl!.trim(),
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => fallback(),
                )
              : fallback()),
    );
  }
}
