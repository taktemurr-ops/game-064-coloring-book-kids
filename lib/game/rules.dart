import 'package:studio_core/core/game_rules.dart';
import 'package:studio_core/core/level_plan.dart';
import 'package:studio_core/core/missions.dart';
import 'package:studio_core/core/stats.dart';
import 'coloring_engine.dart';

class ColoringRules extends GameRules<ColoringLevel> {
  @override
  String get gameId => 'game-064-coloring-book-kids';

  @override
  List<String> get optionalMechanics => const ['by_number', 'copy'];

  @override
  List<GameModeId> get modes => const [GameModeId.campaign, GameModeId.endless, GameModeId.timeAttack, GameModeId.daily, GameModeId.weekly, GameModeId.challenge, GameModeId.zen];

  @override
  List<GameStat> get gameStats => const [
        GameStat('regions_colored', 'Boyanan parça', 'Parts colored', scale: 200),
        GameStat('pictures_done', 'Biten resim', 'Pictures finished', scale: 10),
        GameStat('perfect_pictures', 'Hatasız resim', 'Perfect pictures', scale: 3),
      ];

  @override
  List<MissionTemplate> get missionTemplates => const [
        MissionTemplate('m1', 'regions_colored', [10, 25, 50]),
        MissionTemplate('m2', 'pictures_done', [1, 3, 5], coinReward: 80),
      ];

  @override
  ColoringLevel generate(LevelSpec spec) => generateColoring(spec);

  @override
  Validation validate(ColoringLevel l, LevelSpec spec) {
    final e = checkColoring(l);
    return e == null ? Validation.ok(l.regions.length) : Validation.fail(e);
  }
}

GameRules createRules() => ColoringRules();
