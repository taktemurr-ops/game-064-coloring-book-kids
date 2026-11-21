import 'dart:math' as math;

import 'package:studio_core/core/level_plan.dart';
import 'package:studio_core/core/rng.dart';
import 'kids_geom.dart';

/// Crayon box: (hex, en, tr)
const List<(String, String, String)> kCrayons = [
  ('E53935', 'Red', 'Kırmızı'),
  ('FB8C00', 'Orange', 'Turuncu'),
  ('FDD835', 'Yellow', 'Sarı'),
  ('43A047', 'Green', 'Yeşil'),
  ('1E88E5', 'Blue', 'Mavi'),
  ('8E24AA', 'Purple', 'Mor'),
  ('EC407A', 'Pink', 'Pembe'),
  ('6D4C41', 'Brown', 'Kahverengi'),
  ('212121', 'Black', 'Siyah'),
  ('FAFAFA', 'White', 'Beyaz'),
  ('81D4FA', 'Light blue', 'Açık mavi'),
  ('9CCC65', 'Light green', 'Açık yeşil'),
  ('9E9E9E', 'Grey', 'Gri'),
  ('FFCC80', 'Peach', 'Ten rengi'),
];

const _r = 0,
    _o = 1,
    _y = 2,
    _g = 3,
    _b = 4,
    _p = 5,
    _k = 6,
    _br = 7,
    _bk = 8,
    _w = 9,
    _lb = 10,
    _lg = 11,
    _gr = 12,
    _pe = 13;

class Region {
  final List<double> poly;
  final int natural; // crayon index that "fits" (sun = yellow ...)
  const Region(this.poly, this.natural);
}

enum ColorMode { free, byNumber, copy }

class ColoringLevel {
  final String page;
  final List<Region> regions;

  /// Decorative lines (strings, whiskers): flat lists of points.
  final List<List<double>> lines;

  /// Crayon indices offered in the box.
  final List<int> palette;

  /// Target crayon per region (index into kCrayons), -1 in free mode.
  final List<int> targets;
  final ColorMode mode;
  const ColoringLevel(this.page, this.regions, this.lines, this.palette, this.targets, this.mode);
}

const kPages = [
  'house',
  'flower',
  'fish',
  'car',
  'tree',
  'rocket',
  'butterfly',
  'icecream',
  'boat',
  'snowman',
  'cat',
  'balloons',
  'cupcake',
  'train',
  'sun',
];
const Map<String, (String, String)> kPageNames = {
  'house': ('House', 'Ev'),
  'flower': ('Flower', 'Çiçek'),
  'fish': ('Fish', 'Balık'),
  'car': ('Car', 'Araba'),
  'tree': ('Apple tree', 'Elma ağacı'),
  'rocket': ('Rocket', 'Roket'),
  'butterfly': ('Butterfly', 'Kelebek'),
  'icecream': ('Ice cream', 'Dondurma'),
  'boat': ('Sailboat', 'Yelkenli'),
  'snowman': ('Snowman', 'Kardan adam'),
  'cat': ('Kitty', 'Kedicik'),
  'balloons': ('Balloons', 'Balonlar'),
  'cupcake': ('Cupcake', 'Kek'),
  'train': ('Train', 'Tren'),
  'sun': ('Sunny day', 'Güneşli gün'),
};

List<double> _rot(List<double> p, double cx, double cy, double a) {
  final c = math.cos(a), s = math.sin(a);
  return [
    for (var i = 0; i < p.length; i += 2) ...[
      cx + (p[i] - cx) * c - (p[i + 1] - cy) * s,
      cy + (p[i] - cx) * s + (p[i + 1] - cy) * c,
    ],
  ];
}

List<double> _circ(double x, double y, double r) => ellipsePoly(x, y, r, r);

/// Builds a page in unit space; returns regions (back to front) and lines.
(List<Region>, List<List<double>>) _page(String id, SeededRandom r) {
  final reg = <Region>[];
  final lines = <List<double>>[];
  void add(List<double> p, int c) => reg.add(Region(p, c));
  switch (id) {
    case 'house':
      add(rectPoly(.64, .16, .08, .2), _br);
      add([.1, .46, .5, .12, .9, .46], r.pick([_r, _br]));
      add(rectPoly(.18, .46, .64, .46), r.pick([_y, _o, _k]));
      add(rectPoly(.43, .66, .14, .26), _br);
      add(rectPoly(.25, .56, .13, .13), _lb);
      add(rectPoly(.62, .56, .13, .13), _lb);
    case 'flower':
      add(rectPoly(.475, .48, .05, .48), _g);
      add(_rot(ellipsePoly(.65, .74, .13, .05), .65, .74, -.5), _lg);
      add(_rot(ellipsePoly(.35, .66, .12, .045), .35, .66, .5), _lg);
      final k = r.range(5, 8);
      final pc = r.pick([_k, _r, _p, _o]);
      for (var i = 0; i < k; i++) {
        final a = 2 * math.pi * i / k;
        final cx = .5 + .16 * math.cos(a), cy = .33 + .16 * math.sin(a);
        add(_rot(ellipsePoly(cx, cy, .11, .065), cx, cy, a), pc);
      }
      add(_circ(.5, .33, .1), _y);
    case 'fish':
      add([.08, .28, .3, .5, .08, .72], _o);
      add([.42, .3, .58, .12, .66, .32], _y);
      add(ellipsePoly(.55, .5, .34, .22), r.pick([_o, _b, _p]));
      add(ellipsePoly(.48, .5, .045, .19), _y);
      add(_circ(.75, .45, .05), _w);
      add(_circ(.76, .45, .022), _bk);
    case 'car':
      add([.24, .46, .32, .26, .68, .26, .78, .46], _r);
      add([.3, .45, .36, .3, .48, .3, .48, .45], _lb);
      add([.52, .45, .52, .3, .65, .3, .72, .45], _lb);
      add(rectPoly(.08, .45, .84, .23), _r);
      add(_circ(.28, .7, .1), _bk);
      add(_circ(.72, .7, .1), _bk);
      add(_circ(.28, .7, .045), _gr);
      add(_circ(.72, .7, .045), _gr);
      add(_circ(.88, .53, .03), _y);
    case 'tree':
      add(rectPoly(.44, .55, .12, .4), _br);
      add(_circ(.32, .46, .16), _g);
      add(_circ(.68, .46, .16), _g);
      add(_circ(.5, .33, .23), _lg);
      final n = r.range(3, 5);
      final spots = [(.4, .28), (.6, .3), (.5, .44), (.34, .5), (.66, .5), (.48, .2)];
      r.shuffle(spots);
      for (final s in spots.take(n)) {
        add(_circ(s.$1, s.$2, .035), _r);
      }
    case 'rocket':
      add([.42, .82, .58, .82, .5, .98], _o);
      add([.36, .58, .36, .84, .2, .84], _r);
      add([.64, .58, .64, .84, .8, .84], _r);
      add(rectPoly(.36, .3, .28, .54), r.pick([_w, _gr, _lb]));
      add([.36, .3, .64, .3, .5, .06], _r);
      add(_circ(.5, .45, .075), _b);
      add(_circ(.5, .66, .05), _b);
    case 'butterfly':
      final wc = r.pick([_p, _b, _o, _k]);
      add(_rot(ellipsePoly(.32, .36, .18, .13), .32, .36, -.5), wc);
      add(_rot(ellipsePoly(.68, .36, .18, .13), .68, .36, .5), wc);
      add(_rot(ellipsePoly(.36, .64, .13, .1), .36, .64, .4), _y);
      add(_rot(ellipsePoly(.64, .64, .13, .1), .64, .64, -.4), _y);
      add(_circ(.29, .34, .05), _w);
      add(_circ(.71, .34, .05), _w);
      add(ellipsePoly(.5, .5, .04, .26), _bk);
      lines.add([.49, .25, .42, .1]);
      lines.add([.51, .25, .58, .1]);
    case 'icecream':
      add([.31, .5, .69, .5, .5, .96], _pe);
      add(_circ(.5, .44, .19), r.pick([_k, _w, _lg]));
      add(_circ(.5, .26, .14), r.pick([_br, _y, _lb]));
      add(_circ(.5, .11, .05), _r);
    case 'boat':
      add(rectPoly(0, .76, 1, .24), _b);
      add(rectPoly(.48, .14, .03, .5), _br);
      add([.53, .17, .53, .58, .84, .58], _w);
      add([.46, .2, .46, .55, .22, .55], r.pick([_r, _y]));
      add([.51, .07, .51, .15, .61, .11], _r);
      add([.12, .62, .88, .62, .74, .82, .26, .82], _br);
    case 'snowman':
      add(_circ(.5, .76, .2), _w);
      add(_circ(.5, .47, .15), _w);
      add(_circ(.5, .24, .11), _w);
      add(rectPoly(.37, .33, .26, .05), _r);
      add(rectPoly(.36, .12, .28, .035), _bk);
      add(rectPoly(.42, .01, .16, .12), _bk);
      add([.5, .235, .5, .265, .63, .25], _o);
      add(_circ(.5, .44, .025), _bk);
      add(_circ(.5, .54, .025), _bk);
      add(_circ(.46, .2, .015), _bk);
      add(_circ(.54, .2, .015), _bk);
    case 'cat':
      final fur = r.pick([_o, _gr, _br]);
      add([.2, .4, .26, .08, .46, .26], fur);
      add([.8, .4, .74, .08, .54, .26], fur);
      add([.25, .36, .28, .17, .38, .27], _k);
      add([.75, .36, .72, .17, .62, .27], _k);
      add(ellipsePoly(.5, .52, .33, .29), fur);
      add(ellipsePoly(.38, .46, .055, .075), _g);
      add(ellipsePoly(.62, .46, .055, .075), _g);
      add([.45, .58, .55, .58, .5, .64], _k);
      lines.add([.3, .62, .1, .58]);
      lines.add([.3, .65, .1, .68]);
      lines.add([.7, .62, .9, .58]);
      lines.add([.7, .65, .9, .68]);
    case 'balloons':
      final n = r.range(3, 5);
      final xs = [.22, .5, .78, .36, .64];
      final ys = [.3, .2, .3, .45, .45];
      for (var i = 0; i < n; i++) {
        add(ellipsePoly(xs[i], ys[i], .11, .14), [_r, _y, _b, _g, _p][i]);
        lines.add([xs[i], ys[i] + .14, .5, .92]);
      }
      add([.46, .9, .54, .9, .5, .96], _r);
    case 'cupcake':
      add([.27, .56, .73, .56, .65, .92, .35, .92], r.pick([_lb, _k, _y]));
      add(ellipsePoly(.5, .52, .27, .12), _w);
      add(ellipsePoly(.5, .41, .2, .11), _k);
      add(ellipsePoly(.5, .32, .12, .08), _w);
      add(_circ(.5, .22, .05), _r);
    case 'train':
      add(rectPoly(.19, .3, .07, .16), _bk);
      add(rectPoly(.1, .45, .38, .3), _r);
      add(rectPoly(.36, .24, .2, .51), _r);
      add(rectPoly(.4, .3, .12, .11), _lb);
      add(rectPoly(.6, .48, .32, .27), _b);
      add(rectPoly(.64, .53, .1, .1), _y);
      add(rectPoly(.78, .53, .1, .1), _y);
      for (final x in [.22, .42, .68, .85]) {
        add(_circ(x, .79, .07), _bk);
      }
    default: // sun
      for (var i = 0; i < 8; i++) {
        final a = 2 * math.pi * i / 8;
        add(_rot([.5 - .06, .2, .5 + .06, .2, .5, .03], .5, .5, a), _o);
      }
      add(_circ(.5, .5, .25), _y);
      add(_circ(.42, .45, .03), _bk);
      add(_circ(.58, .45, .03), _bk);
      add(ellipsePoly(.5, .6, .09, .035), _r);
  }
  return (reg, lines);
}

List<double> _place(List<double> p, double s, double ox, double oy) => [
  for (var i = 0; i < p.length; i += 2) ...[p[i] * s + ox, p[i + 1] * s + oy],
];

int topRegion(List<Region> regs, double x, double y) {
  for (var i = regs.length - 1; i >= 0; i--) {
    if (polyContains(regs[i].poly, x, y)) return i;
  }
  return -1;
}

/// Number of sample points (24x24 grid in its bounds) where region i is on top.
int visibleSamples(List<Region> regs, int i) {
  final b = polyBounds(regs[i].poly);
  var n = 0;
  for (var a = 0; a < 24; a++) {
    for (var c = 0; c < 24; c++) {
      final x = b.$1 + (b.$3 - b.$1) * (a + .5) / 24;
      final y = b.$2 + (b.$4 - b.$2) * (c + .5) / 24;
      if (topRegion(regs, x, y) == i) n++;
    }
  }
  return n;
}

ColoringLevel generateColoring(LevelSpec spec) {
  final r = SeededRandom(spec.seed);
  final d = spec.difficulty;
  final page = kPages[r.nextInt(kPages.length)];
  final built = _page(page, r);
  final regs = <Region>[];
  final lines = <List<double>>[];
  final scenery = d >= 4 && page != 'boat' && page != 'sun';
  if (scenery) {
    if (d >= 6) regs.add(Region(rectPoly(0, 0, 1, .78), _lb));
    regs.add(Region(rectPoly(0, .78, 1, .22), _lg));
    regs.add(Region(_circ(.9, .1, .07), _y));
    if (d >= 7) {
      regs.add(Region(ellipsePoly(.14, .1, .1, .045), _w));
      regs.add(Region(ellipsePoly(.22, .07, .07, .04), _w));
    }
  }
  final s = scenery ? .78 : 1.0;
  final ox = (1 - s) / 2, oy = scenery ? .2 : 0.0;
  for (final g in built.$1) {
    regs.add(Region(_place(g.poly, s, ox, oy), g.natural));
  }
  for (final l in built.$2) {
    lines.add(_place(l, s, ox, oy));
  }
  // Drop parts that ended up hidden behind others.
  final visible = <Region>[];
  for (var i = 0; i < regs.length; i++) {
    if (visibleSamples(regs, i) >= 4) visible.add(regs[i]);
  }
  final mode = spec.has('copy')
      ? ColorMode.copy
      : (spec.has('by_number') || d >= 6 ? ColorMode.byNumber : ColorMode.free);
  final used = {for (final g in visible) g.natural}.toList()..sort();
  final paletteSize = (6 + d ~/ 2).clamp(6, kCrayons.length);
  final palette = <int>[...used];
  final rest = [
    for (var i = 0; i < kCrayons.length; i++)
      if (!used.contains(i)) i,
  ];
  r.shuffle(rest);
  for (final i in rest) {
    if (palette.length >= paletteSize) break;
    palette.add(i);
  }
  palette.sort();
  final targets = mode == ColorMode.free ? [for (final _ in visible) -1] : [for (final g in visible) g.natural];
  return ColoringLevel(page, visible, lines, palette, targets, mode);
}

String? checkColoring(ColoringLevel l) {
  if (l.regions.length < 3) return 'too few regions';
  if (l.targets.length != l.regions.length) return 'targets mismatch';
  for (var i = 0; i < l.regions.length; i++) {
    if (polyArea(l.regions[i].poly) < 1e-4) return 'tiny region $i';
    if (visibleSamples(l.regions, i) < 4) return 'hidden region $i';
    final t = l.targets[i];
    if (l.mode != ColorMode.free && !l.palette.contains(t)) return 'target not in box';
  }
  if (l.palette.toSet().length != l.palette.length) return 'duplicate crayons';
  return null;
}

class ColoringGame {
  final ColoringLevel level;
  late final List<int> fills;
  int mistakes = 0;
  int strokes = 0;
  ColoringGame(this.level) {
    fills = List.filled(level.regions.length, -1);
  }

  bool get done => fills.every((f) => f >= 0);
  int get filled => fills.where((f) => f >= 0).length;

  /// Paints region [i] with crayon [c]. Returns false for a wrong number/copy color.
  bool paint(int i, int c) {
    if (i < 0 || i >= fills.length) return false;
    strokes++;
    final t = level.targets[i];
    if (t >= 0 && c != t) {
      mistakes++;
      return false;
    }
    fills[i] = c;
    return true;
  }

  /// Fills one empty region with its target (or natural) color.
  int autoFill(SeededRandom r) {
    final empty = [
      for (var i = 0; i < fills.length; i++)
        if (fills[i] < 0) i,
    ];
    if (empty.isEmpty) return -1;
    final i = r.pick(empty);
    fills[i] = level.targets[i] >= 0 ? level.targets[i] : level.regions[i].natural;
    return i;
  }

  String serialize() => '$mistakes;$strokes;${fills.join(',')}';

  static ColoringGame restore(ColoringLevel l, String s) {
    final g = ColoringGame(l);
    final p = s.split(';');
    if (p.length == 3) {
      g.mistakes = int.tryParse(p[0]) ?? 0;
      g.strokes = int.tryParse(p[1]) ?? 0;
      final f = p[2].split(',');
      if (f.length == g.fills.length) {
        for (var i = 0; i < f.length; i++) {
          g.fills[i] = int.tryParse(f[i]) ?? -1;
        }
      }
    }
    return g;
  }
}

/// A point inside the visible part of region [i] (for number labels).
(double, double) labelPoint(List<Region> regs, int i) {
  final b = polyBounds(regs[i].poly);
  final pts = <(double, double)>[];
  for (var a = 0; a < 16; a++) {
    for (var c = 0; c < 16; c++) {
      final x = b.$1 + (b.$3 - b.$1) * (a + .5) / 16;
      final y = b.$2 + (b.$4 - b.$2) * (c + .5) / 16;
      if (topRegion(regs, x, y) == i) pts.add((x, y));
    }
  }
  if (pts.isEmpty) return ((b.$1 + b.$3) / 2, (b.$2 + b.$4) / 2);
  final mx = pts.fold<double>(0, (s, p) => s + p.$1) / pts.length;
  final my = pts.fold<double>(0, (s, p) => s + p.$2) / pts.length;
  pts.sort(
    (p, q) => ((p.$1 - mx) * (p.$1 - mx) + (p.$2 - my) * (p.$2 - my)).compareTo(
      (q.$1 - mx) * (q.$1 - mx) + (q.$2 - my) * (q.$2 - my),
    ),
  );
  return pts.first;
}
