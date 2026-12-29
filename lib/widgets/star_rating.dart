import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// Estrellas de corredor (1..5), en rojo esmaltado las conseguidas.
class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.stars, this.size = 16});
  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: AppLocalizations.of(context).starsSemantics(stars),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= 5; i++)
              Image.asset(
                'assets/renders/${i <= stars ? 'estrella' : 'estrella_vacia'}.webp',
                width: size,
                height: size,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
              ),
          ],
        ),
      );
}
