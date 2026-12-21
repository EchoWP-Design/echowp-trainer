/// Animierte Strichfigur für die Calisthenics-Übungen: zeigt Start- und Endposition
/// im Wechsel, damit Einsteiger die Bewegung sofort sehen. Seitenansicht, Blick nach rechts.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../theme.dart';

/// Zeichenfläche in Figur-Einheiten, y zeigt nach oben, Boden bei y = 6.
const figureWidth = 120.0, figureHeight = 84.0, floorY = 6.0;
const _thigh = 16.0, _shin = 16.0, _upperArm = 13.0, _foreArm = 12.0;

typedef P = (double, double);

/// Eine Haltung: Endpunkte, Knie und Ellbogen rechnet die Figur selbst aus
/// (oder sie sind fest vorgegeben, z. B. Knie am Boden).
class Pose {
  final P foot, hip, shoulder, hand;
  final P? knee, elbow, foot2;
  final double kneeBend, elbowBend; // +1/-1: Richtung der Beugung
  const Pose({
    required this.foot,
    required this.hip,
    required this.shoulder,
    required this.hand,
    this.knee,
    this.elbow,
    this.foot2,
    this.kneeBend = 1,
    this.elbowBend = 1,
  });
}

/// Geräte im Bild
class Prop {
  final String kind; // wall, bar, box, table
  final double a, b, c;
  const Prop(this.kind, this.a, [this.b = 0, this.c = 0]);
}

class FigureSpec {
  final Pose start, end;
  final List<Prop> props;
  const FigureSpec(this.start, this.end, [this.props = const []]);
}

const _hangStart = Pose(foot: (50, 12), knee: (62, 10), hip: (60, 24), shoulder: (60, 48), hand: (60, 72));

const figures = <String, FigureSpec>{
  'wall_pushup': FigureSpec(
    Pose(foot: (46, 6), hip: (61, 33), shoulder: (72, 54), hand: (96, 52), elbowBend: -1),
    Pose(foot: (46, 6), hip: (67.5, 33), shoulder: (84, 54), hand: (96, 52), elbowBend: -1),
    [Prop('wall', 98)],
  ),
  'incline_pushup': FigureSpec(
    Pose(foot: (36, 6), hip: (61, 27.5), shoulder: (80, 44), hand: (90, 22), elbowBend: -1),
    Pose(foot: (36, 6), hip: (65.5, 19.5), shoulder: (88, 30), hand: (90, 22), elbowBend: -1),
    [Prop('box', 84, 110, 22)],
  ),
  'knee_pushup': FigureSpec(
    Pose(foot: (16, 14), knee: (30, 6), hip: (47.5, 15.5), shoulder: (74, 30), hand: (74, 6), elbowBend: -1),
    Pose(foot: (16, 14), knee: (30, 6), hip: (49, 9), shoulder: (78, 13), hand: (74, 6), elbowBend: -1),
  ),
  'pushup': FigureSpec(
    Pose(foot: (24, 6), hip: (53.5, 20), shoulder: (76, 31), hand: (76, 6), elbowBend: -1),
    Pose(foot: (24, 6), hip: (56, 10), shoulder: (80, 13), hand: (76, 6), elbowBend: -1),
  ),
  'dead_hang': FigureSpec(
    _hangStart,
    Pose(foot: (50, 15), knee: (62, 13), hip: (60, 27), shoulder: (60, 51), hand: (60, 72)),
    [Prop('bar', 60, 72)],
  ),
  'pullup': FigureSpec(
    _hangStart,
    Pose(foot: (50, 32), knee: (62, 30), hip: (60, 44), shoulder: (60, 66), hand: (60, 72)),
    [Prop('bar', 60, 72)],
  ),
  'row': FigureSpec(
    Pose(foot: (18, 6), hip: (50, 11.5), shoulder: (74, 16), hand: (74, 40), elbowBend: -1),
    Pose(foot: (18, 6), hip: (47.5, 22), shoulder: (70, 34), hand: (74, 40), elbowBend: -1),
    [Prop('table', 66, 114, 40)],
  ),
  'glute_bridge': FigureSpec(
    Pose(foot: (74, 6), hip: (56, 9), shoulder: (30, 11), hand: (54, 7)),
    Pose(foot: (74, 6), hip: (54, 22), shoulder: (30, 11), hand: (54, 7)),
  ),
  'box_squat': FigureSpec(
    Pose(foot: (58, 6), hip: (56, 37), shoulder: (58, 61), hand: (80, 58)),
    Pose(foot: (58, 6), hip: (40, 26), shoulder: (50, 48), hand: (74, 48)),
    [Prop('box', 16, 42, 20)],
  ),
  'squat': FigureSpec(
    Pose(foot: (58, 6), hip: (56, 37), shoulder: (58, 61), hand: (80, 58)),
    Pose(foot: (58, 6), hip: (42, 23), shoulder: (52, 45), hand: (76, 45)),
  ),
  'step_up': FigureSpec(
    Pose(foot: (74, 18), foot2: (48, 6), hip: (54, 34), shoulder: (58, 58), hand: (60, 34)),
    Pose(foot: (74, 18), foot2: (62, 26), hip: (73, 48), shoulder: (74, 72), hand: (75, 48)),
    [Prop('box', 64, 100, 12)],
  ),
  'dead_bug': FigureSpec(
    Pose(foot: (76, 26), hip: (60, 10), shoulder: (34, 11), hand: (34, 35)),
    Pose(foot: (92, 13), hip: (60, 10), shoulder: (34, 11), hand: (12, 19)),
  ),
  'plank': FigureSpec(
    Pose(foot: (22, 6), hip: (52, 13.5), shoulder: (80, 20), elbow: (80, 7), hand: (94, 7)),
    Pose(foot: (22, 6), hip: (52, 15.5), shoulder: (80, 20.5), elbow: (80, 7), hand: (94, 7)),
  ),
  'hollow_hold': FigureSpec(
    Pose(foot: (92, 18), hip: (60, 8), shoulder: (38, 14), hand: (14, 20)),
    Pose(foot: (92, 21), hip: (60, 8), shoulder: (38, 16), hand: (14, 23)),
  ),
  'knee_raise': FigureSpec(
    _hangStart,
    Pose(foot: (78, 20), knee: (74, 35), hip: (60, 26), shoulder: (60, 50), hand: (60, 72)),
    [Prop('bar', 60, 72)],
  ),
};

/// Mittelgelenk (Knie, Ellbogen) aus zwei Endpunkten und Segmentlängen.
P solveJoint(P a, P c, double l1, double l2, double bend) {
  final dx = c.$1 - a.$1, dy = c.$2 - a.$2;
  final d = math.sqrt(dx * dx + dy * dy);
  if (d < 1e-6) return (a.$1, a.$2 + l1);
  final ux = dx / d, uy = dy / d;
  if (d >= l1 + l2) return (a.$1 + ux * d * l1 / (l1 + l2), a.$2 + uy * d * l1 / (l1 + l2));
  final cosA = ((l1 * l1 + d * d - l2 * l2) / (2 * l1 * d)).clamp(-1.0, 1.0);
  final ang = math.acos(cosA) * bend;
  final rx = ux * math.cos(ang) - uy * math.sin(ang), ry = ux * math.sin(ang) + uy * math.cos(ang);
  return (a.$1 + rx * l1, a.$2 + ry * l1);
}

/// Alle Gelenke einer Haltung: foot, knee, hip, shoulder, elbow, hand, head, (foot2, knee2)
Map<String, P> resolvePose(Pose p) {
  final j = <String, P>{
    'foot': p.foot,
    'hip': p.hip,
    'shoulder': p.shoulder,
    'hand': p.hand,
    'knee': p.knee ?? solveJoint(p.hip, p.foot, _thigh, _shin, p.kneeBend),
    'elbow': p.elbow ?? solveJoint(p.shoulder, p.hand, _upperArm, _foreArm, p.elbowBend),
  };
  final tx = p.shoulder.$1 - p.hip.$1, ty = p.shoulder.$2 - p.hip.$2;
  final tl = math.max(1e-6, math.sqrt(tx * tx + ty * ty));
  j['head'] = (p.shoulder.$1 + tx / tl * 7.5, p.shoulder.$2 + ty / tl * 7.5);
  if (p.foot2 != null) {
    j['foot2'] = p.foot2!;
    j['knee2'] = solveJoint(p.hip, p.foot2!, _thigh, _shin, p.kneeBend);
  }
  return j;
}

Map<String, P> lerpPose(Map<String, P> a, Map<String, P> b, double t) => {
      for (final k in a.keys)
        k: (lerpDouble(a[k]!.$1, (b[k] ?? a[k]!).$1, t)!, lerpDouble(a[k]!.$2, (b[k] ?? a[k]!).$2, t)!)
    };

class StickFigure extends StatefulWidget {
  final String figure;
  final double height;
  final bool animate;

  /// Feste Stellung 0 (Start) bis 1 (Ende), wenn nicht animiert
  final double phase;

  /// Anzahl Durchgänge, danach steht die Figur in der Startstellung; null = endlos
  final int? loops;
  const StickFigure(this.figure, {super.key, this.height = 140, this.animate = true, this.phase = 0, this.loops});

  @override
  State<StickFigure> createState() => _StickFigureState();
}

class _StickFigureState extends State<StickFigure> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // „Bewegung reduzieren“ in den Android-Einstellungen wird beachtet
    if (_started || !widget.animate || MediaQuery.of(context).disableAnimations) return;
    _started = true;
    final n = widget.loops;
    if (n == null) {
      _c.repeat(reverse: true);
    } else {
      _c.repeat(reverse: true, count: n * 2).whenComplete(() {
        if (mounted) _c.value = 0;
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spec = figures[widget.figure];
    if (spec == null) return SizedBox(height: widget.height);
    final a = resolvePose(spec.start), b = resolvePose(spec.end);
    return Semantics(
      label: 'Bewegungsablauf als Strichfigur',
      child: SizedBox(
        height: widget.height,
        child: AspectRatio(
          aspectRatio: figureWidth / figureHeight,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => CustomPaint(
              painter: _FigurePainter(
                  lerpPose(a, b, _started ? Curves.easeInOut.transform(_c.value) : widget.phase), spec.props),
            ),
          ),
        ),
      ),
    );
  }
}

class _FigurePainter extends CustomPainter {
  final Map<String, P> j;
  final List<Prop> props;
  _FigurePainter(this.j, this.props);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / figureWidth;
    Offset o(P p) => Offset(p.$1 * s, (figureHeight - p.$2) * s);
    final prop = Paint()
      ..color = echoMuted
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final fill = Paint()..color = echoSurface2;

    canvas.drawLine(o((2, floorY)), o((figureWidth - 2, floorY)), prop);
    for (final p in props) {
      switch (p.kind) {
        case 'wall':
          canvas.drawRect(Rect.fromPoints(o((p.a, floorY)), o((p.a + 8, figureHeight - 2))), fill);
          canvas.drawLine(o((p.a, floorY)), o((p.a, figureHeight - 2)), prop);
        case 'bar':
          canvas.drawLine(o((p.a - 18, p.b)), o((p.a + 18, p.b)), prop..strokeWidth = 3 * s);
          canvas.drawLine(o((p.a + 18, p.b)), o((p.a + 18, figureHeight - 1)), prop..strokeWidth = 2 * s);
        case 'box':
          final r = Rect.fromPoints(o((p.a, floorY)), o((p.b, floorY + p.c)));
          canvas.drawRect(r, fill);
          canvas.drawRect(r, prop);
        case 'table':
          canvas.drawLine(o((p.a, p.c)), o((p.b, p.c)), prop..strokeWidth = 3 * s);
          canvas.drawLine(o((p.b - 3, p.c)), o((p.b - 3, floorY)), prop..strokeWidth = 2 * s);
      }
    }

    final body = Paint()
      ..color = echoYellow
      ..strokeWidth = 4 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    void chain(List<String> keys, Paint paint) {
      final path = Path()..moveTo(o(j[keys.first]!).dx, o(j[keys.first]!).dy);
      for (final k in keys.skip(1)) {
        path.lineTo(o(j[k]!).dx, o(j[k]!).dy);
      }
      canvas.drawPath(path, paint);
    }

    // Hinteres Bein etwas dunkler, damit die Tiefe erkennbar bleibt
    if (j.containsKey('foot2')) chain(['hip', 'knee2', 'foot2'], Paint.from(body)..color = const Color(0xFFB39500));
    chain(['foot', 'knee', 'hip', 'shoulder'], body);
    chain(['shoulder', 'elbow', 'hand'], body);
    canvas.drawCircle(o(j['head']!), 5.5 * s, Paint()..color = echoYellow);
  }

  @override
  bool shouldRepaint(_FigurePainter old) => true;
}
