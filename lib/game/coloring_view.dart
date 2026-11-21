import 'package:flutter/material.dart';

import 'package:studio_core/app/game_api.dart';
import 'package:studio_core/app/play_kit.dart';
import 'package:studio_core/app/services/audio.dart';
import 'package:studio_core/core/game_rules.dart';
import 'package:studio_core/core/level_plan.dart';
import 'package:studio_core/core/rng.dart';
import 'coloring_engine.dart';
import 'kids_ui.dart';
import 'rules.dart';

class _PagePainter extends CustomPainter {
  final ColoringLevel level;
  final List<int> fills;
  final bool numbers;
  final List<(double, double)> labels;
  final bool reference;
  _PagePainter(this.level, this.fills, this.numbers, this.labels, {this.reference = false});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = reference ? 1 : 2.5
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF263238);
    for (var i = 0; i < level.regions.length; i++) {
      final path = polyPath(level.regions[i].poly, size);
      final c = reference ? level.targets[i] : fills[i];
      canvas.drawPath(path, Paint()..color = c >= 0 ? hexColor(kCrayons[c].$1) : Colors.white);
      canvas.drawPath(path, stroke);
    }
    for (final l in level.lines) {
      for (var i = 0; i + 3 < l.length; i += 2) {
        canvas.drawLine(
          Offset(l[i] * size.width, l[i + 1] * size.height),
          Offset(l[i + 2] * size.width, l[i + 3] * size.height),
          stroke,
        );
      }
    }
    if (numbers && !reference) {
      for (var i = 0; i < level.regions.length; i++) {
        if (fills[i] >= 0) continue;
        final n = level.palette.indexOf(level.targets[i]) + 1;
        final tp = TextPainter(
          text: TextSpan(
            text: '$n',
            style: TextStyle(fontSize: size.width * .04, fontWeight: FontWeight.w800, color: Colors.black54),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(labels[i].$1 * size.width - tp.width / 2, labels[i].$2 * size.height - tp.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PagePainter old) => true;
}

class ColoringView extends StatefulWidget {
  final PlayContext ctx;
  const ColoringView({super.key, required this.ctx});

  @override
  State<ColoringView> createState() => _ColoringViewState();
}

class _ColoringViewState extends State<ColoringView> with RoundClock {
  late ColoringLevel level;
  late ColoringGame game;
  late List<(double, double)> labels;
  late SeededRandom _r;
  int _crayon = 0;
  int _hints = 0;
  int _rounds = 0;
  int _regionsTotal = 0;
  int _pictures = 0;
  bool _ended = false;
  bool _finishing = false;
  String _msg = '';
  bool _ok = true;

  PlayContext get ctx => widget.ctx;
  bool get _tr => isTr(ctx);
  bool get _chain => const [GameModeId.endless, GameModeId.timeAttack].contains(ctx.spec.mode);

  @override
  void initState() {
    super.initState();
    _setLevel((ctx.generated as GeneratedLevel<ColoringLevel>).puzzle);
    final snap = ctx.resume['snap'];
    if (snap is String) game = ColoringGame.restore(level, snap);
    _hints = (ctx.resume['hints'] as num?)?.toInt() ?? 0;
    _rounds = (ctx.resume['solved'] as num?)?.toInt() ?? 0;
    _r = SeededRandom(mixSeed([ctx.spec.seed, 51]));
    startClock(
      initialSeconds: (ctx.resume['secs'] as num?)?.toInt() ?? 0,
      limit: ctx.spec.mode == GameModeId.timeAttack ? 180 : 0,
    );
  }

  void _setLevel(ColoringLevel l) {
    level = l;
    game = ColoringGame(l);
    labels = [for (var i = 0; i < l.regions.length; i++) labelPoint(l.regions, i)];
    _crayon = l.palette.first;
  }

  @override
  void dispose() {
    stopClock();
    super.dispose();
  }

  @override
  void onTimeUp() => _end();

  void _persist() => ctx.saveResume({'snap': game.serialize(), 'secs': seconds, 'hints': _hints, 'solved': _rounds});

  void _tap(Offset p, Size s) {
    if (_ended || _finishing) return;
    final i = topRegion(level.regions, p.dx / s.width, p.dy / s.height);
    if (i < 0) return;
    final was = game.fills[i];
    final ok = game.paint(i, _crayon);
    if (!ok) {
      ctx.sfx(Sfx.error);
      final need = level.palette.indexOf(level.targets[i]) + 1;
      setState(() {
        _msg = level.mode == ColorMode.byNumber
            ? (_tr ? '$need numaralı boyayı seç!' : 'Pick crayon number $need!')
            : (_tr ? 'Örnekteki rengi bul!' : 'Match the example!');
        _ok = false;
      });
    } else {
      if (was < 0) _regionsTotal++;
      ctx.sfx(Sfx.place);
      setState(() {
        _msg = '';
        _ok = true;
      });
    }
    _persist();
    if (game.done) _pictureDone();
  }

  Future<void> _pictureDone() async {
    _finishing = true;
    _pictures++;
    ctx.sfx(Sfx.win);
    setState(() {
      _msg = cheer(ctx, _pictures);
      _ok = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    _finishing = false;
    if (_chain) {
      _rounds++;
      final next = ctx.spec.copyWith(seed: mixSeed([ctx.spec.seed, _rounds]));
      setState(() {
        _setLevel(createRules().build(next).puzzle as ColoringLevel);
        _msg = '';
      });
      _persist();
      return;
    }
    _end();
  }

  void _end() {
    if (_ended) return;
    _ended = true;
    stopClock();
    final m = game.mistakes;
    var stars = m == 0 ? 3 : (m <= 3 ? 2 : 1);
    if (_chain) stars = _rounds >= 3 ? 3 : (_rounds >= 1 ? 2 : 1);
    ctx.finish(
      RoundResult(
        won: _pictures > 0 || game.done,
        score: _regionsTotal * 30 + _pictures * 400,
        stars: stars,
        seconds: seconds,
        moves: game.strokes,
        hintsUsed: _hints,
        gameStats: {
          'regions_colored': _regionsTotal,
          'pictures_done': _pictures,
          'perfect_pictures': game.done && m == 0 && level.mode != ColorMode.free ? 1 : 0,
        },
      ),
    );
  }

  Future<void> _fill(int n, bool booster) async {
    if (_finishing || game.done) return;
    if (!await (booster ? ctx.requestBooster() : ctx.requestHint())) return;
    if (!booster) _hints++;
    setState(() {
      for (var k = 0; k < n; k++) {
        if (game.autoFill(_r) >= 0) _regionsTotal++;
      }
    });
    ctx.sfx(Sfx.place);
    _persist();
    if (game.done) _pictureDone();
  }

  Widget _crayons() {
    final numbers = level.mode == ColorMode.byNumber;
    return SizedBox(
      height: 74,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          for (var k = 0; k < level.palette.length; k++)
            Semantics(
              button: true,
              selected: _crayon == level.palette[k],
              label: _tr ? kCrayons[level.palette[k]].$3 : kCrayons[level.palette[k]].$2,
              child: GestureDetector(
                onTap: () => setState(() => _crayon = level.palette[k]),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 54,
                  height: _crayon == level.palette[k] ? 66 : 54,
                  margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: hexColor(kCrayons[level.palette[k]].$1),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _crayon == level.palette[k] ? Colors.black87 : Colors.black26, width: 3),
                  ),
                  child: numbers
                      ? Text(
                          '${k + 1}',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                            color: hexColor(kCrayons[level.palette[k]].$1).computeLuminance() > .5
                                ? Colors.black
                                : Colors.white,
                          ),
                        )
                      : null,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = kPageNames[level.page]!;
    return KidsBackdrop(
      colors: ctx.background,
      child: Column(
        children: [
          PlayHud(
            items: [
              if (ctx.spec.mode == GameModeId.timeAttack) (Icons.timer, timeText),
              (Icons.palette, '${game.filled}/${level.regions.length}'),
              if (_chain) (Icons.emoji_events, '$_rounds'),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('🖍️ ${_tr ? name.$2 : name.$1}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              if (level.mode == ColorMode.copy) ...[
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(border: Border.all(color: Colors.black54, width: 2)),
                  child: CustomPaint(
                    size: const Size(72, 72),
                    painter: _PagePainter(level, game.fills, false, labels, reference: true),
                  ),
                ),
              ],
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final s = Size(c.maxWidth, c.maxHeight);
                      return Stack(
                        children: [
                          GestureDetector(
                            onTapUp: (d) => _tap(d.localPosition, s),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: CustomPaint(
                                size: s,
                                painter: _PagePainter(level, game.fills, level.mode == ColorMode.byNumber, labels),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          CheerLine(_msg, good: _ok),
          _crayons(),
          BoosterBar(
            buttons: [
              BoosterButton(Icons.lightbulb, ctx.t('hint'), () => _fill(1, false)),
              BoosterButton(Icons.format_color_fill, _tr ? 'Sihirli boya' : 'Magic paint', () => _fill(3, true)),
            ],
          ),
        ],
      ),
    );
  }
}
