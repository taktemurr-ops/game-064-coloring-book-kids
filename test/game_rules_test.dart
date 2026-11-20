import 'package:flutter_test/flutter_test.dart';
import 'package:game_064_coloring_book_kids/core/level_plan.dart';
import 'package:game_064_coloring_book_kids/core/rng.dart';
import 'package:game_064_coloring_book_kids/game/coloring_engine.dart';
import 'package:game_064_coloring_book_kids/game/rules.dart';

void main() {
  final rules = ColoringRules();
  final planner = LevelPlanner(gameId: rules.gameId, optionalMechanics: rules.optionalMechanics);

  test('every page can be generated and every part can be tapped', () {
    final pages = <String>{};
    for (var n = 1; n <= 160; n++) {
      final g = rules.build(planner.spec(n));
      expect(g.validation.ok, isTrue, reason: 'level $n');
      pages.add(g.puzzle.page);
    }
    expect(pages.length, greaterThanOrEqualTo(12));
    for (final n in [1234, 20000, 49999, 52000]) {
      expect(checkColoring(rules.build(planner.spec(n)).puzzle), isNull);
    }
  });

  test('color-by-number: wrong crayon is refused, right crayons finish the page', () {
    final l = generateColoring(planner.spec(500).copyWith(difficulty: 7));
    expect(l.mode, isNot(ColorMode.free));
    final g = ColoringGame(l);
    final wrong = l.palette.firstWhere((c) => c != l.targets[0]);
    expect(g.paint(0, wrong), isFalse);
    expect(g.mistakes, 1);
    for (var i = 0; i < l.regions.length; i++) {
      expect(g.paint(i, l.targets[i]), isTrue);
    }
    expect(g.done, isTrue);
    expect(ColoringGame.restore(l, g.serialize()).serialize(), g.serialize());
  });

  test('free coloring accepts any crayon; magic fill completes', () {
    final l = generateColoring(planner.spec(3).copyWith(difficulty: 1, mechanics: const []));
    expect(l.mode, ColorMode.free);
    final g = ColoringGame(l);
    expect(g.paint(0, l.palette.last), isTrue);
    final r = SeededRandom(1);
    while (!g.done) {
      expect(g.autoFill(r), greaterThanOrEqualTo(0));
    }
  });

  test('hit testing finds the top part', () {
    final l = generateColoring(planner.spec(9));
    for (var i = 0; i < l.regions.length; i++) {
      final p = labelPoint(l.regions, i);
      expect(topRegion(l.regions, p.$1, p.$2), i);
    }
  });

  test('levels 1..80 valid', () {
    for (var n = 1; n <= 80; n++) {
      expect(rules.build(planner.spec(n)).validation.ok, isTrue, reason: 'level $n');
    }
  });
}
