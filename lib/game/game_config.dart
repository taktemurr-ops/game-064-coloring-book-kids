import 'package:flutter/material.dart';

import 'package:studio_core/app/game_api.dart';
import 'coloring_view.dart';
import 'rules.dart';

/// Kids & Family game: kidsMode treats every player as a child (no
/// personalized ads, no analytics, child-directed ad requests, parental
/// gate in the shop).
final gameConfig = GameConfig(
  gameId: 'game-064-coloring-book-kids',
  title: const ['Çocuk Boyama Kitabı', 'Coloring Book Kids', 'Malbuch für Kinder', 'Libro para Colorear', 'Livre de Coloriage'],
  tagline: const ['Dokun, boya, resmini tamamla!', 'Tap, paint and finish the picture!', 'Tippen, malen, fertig!', '¡Toca, pinta y termina!', 'Touche, colorie, termine !'],
  seedColor: const Color(0xFFF15BB5),
  icon: Icons.palette,
  rules: ColoringRules(),
  buildPlay: (ctx) => ColoringView(ctx: ctx),
  kidsMode: true,
  tutorial: const [
    TutorialStep(Icons.brush, ['Boyayı seç, parçaya dokun.', 'Pick a crayon, tap a part.', 'Farbe wählen, Teil antippen.', 'Elige color y toca.', 'Choisis une couleur et touche.']),
    TutorialStep(Icons.pin, ['Sayılı resimde aynı numaralı boyayı kullan.', 'In number pictures use the crayon with the same number.', 'Gleiche Nummer verwenden.', 'Usa el mismo número.', 'Utilise le même numéro.']),
    TutorialStep(Icons.image, ['Örnekli resimde küçük resimdeki renkleri kopyala.', 'Copy the colors of the small example.', 'Kopiere das Beispiel.', 'Copia el ejemplo.', 'Copie l\'exemple.']),
  ],
);
