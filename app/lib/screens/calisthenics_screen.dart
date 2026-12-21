import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../logic/calisthenics.dart';
import '../main.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/stick_figure.dart';

/// Calisthenics für absolute Einsteiger: Grundlagen, Einheit für heute und Übungsstufen,
/// jede Übung zuhause und im Studio, mit animierter Strichfigur.
class CalisthenicsScreen extends StatelessWidget {
  const CalisthenicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final place = st.caliPlace;
    final items = st.caliToday;
    final week = st.caliDoneThisWeek;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const EchoHeader(title: 'Calisthenics · Start bei null'),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'home', icon: Icon(Icons.home_outlined), label: Text('Zuhause')),
              ButtonSegment(value: 'gym', icon: Icon(Icons.fitness_center), label: Text('Studio')),
            ],
            selected: {place},
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: echoYellow,
              selectedForegroundColor: echoBlack,
              foregroundColor: Colors.white,
              side: const BorderSide(color: echoSurface2),
            ),
            onSelectionChanged: (s) => st.setCaliPlace(s.first),
          ),
        ),
        // Vor der ersten Einheit offen, danach eingeklappt
        Card(
          clipBehavior: Clip.antiAlias,
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              initiallyExpanded: st.caliDone.isEmpty,
              tilePadding: const EdgeInsets.symmetric(horizontal: 16),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              iconColor: echoYellow,
              collapsedIconColor: echoMuted,
              title: const Text('START BEI NULL',
                  style: TextStyle(color: echoYellow, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1.1)),
              subtitle:
                  const Text('Was, warum, wie oft, wann weiter', style: TextStyle(color: echoMuted, fontSize: 12)),
              children: [for (final (i, b) in caliBasics.indexed) _Basic(i + 1, b.$1, b.$2)],
            ),
          ),
        ),
        SectionCard(
          title: 'Deine Einheit heute',
          trailing: _WeekDots(done: week),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const _Warmup(),
            const SizedBox(height: 8),
            for (final it in items) _WorkoutTile(item: it, place: place),
            const SizedBox(height: 6),
            const Text('Zwischen den Sätzen 60–90 s Pause, zwischen den Übungen 2 min.',
                style: TextStyle(color: echoMuted, fontSize: 13)),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: st.caliDoneToday
                  ? OutlinedButton.icon(
                      onPressed: st.toggleCaliToday,
                      icon: const Icon(Icons.check),
                      label: const Text('Heute erledigt (rückgängig)'))
                  : FilledButton.icon(
                      onPressed: st.toggleCaliToday,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Einheit erledigt')),
            ),
          ]),
        ),
        SectionCard(
          title: 'Vier Regeln',
          child: Column(children: [
            for (final r in caliRules)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2, right: 8),
                    child: Icon(Icons.check, size: 16, color: echoYellow),
                  ),
                  Expanded(child: Text(r, style: const TextStyle(height: 1.35))),
                ]),
              ),
          ]),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 14, 16, 2),
          child: Text('ÜBUNGEN NACH STUFEN',
              style: TextStyle(color: echoMuted, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1.1)),
        ),
        if (st.kneeFriendly)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 2),
            child: Text('Knieschonend ist an: Übungen mit tiefer Beugung auf einem Bein sind ausgeblendet.',
                style: TextStyle(color: echoMuted, fontSize: 13)),
          ),
        for (final p in caliPatterns) _PatternCard(pattern: p),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Text(
              'Hinweis: Bei Vorerkrankungen, Schmerzen oder nach Verletzungen vorher ärztlich abklären. '
              'Die Übungen ersetzen keine persönliche Anleitung.',
              style: TextStyle(color: echoMuted, fontSize: 12, height: 1.35)),
        ),
      ],
    );
  }
}

class _Basic extends StatelessWidget {
  final int n;
  final String title, text;
  const _Basic(this.n, this.title, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Num(n, active: true),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(text, style: const TextStyle(color: Color(0xFFD0D0D0), fontSize: 14, height: 1.35)),
          ]),
        ),
      ]),
    );
  }
}

/// Runde Nummer: aktiv gelb gefüllt, erledigt gelb umrandet, später grau.
class _Num extends StatelessWidget {
  final int n;
  final bool active, done;
  const _Num(this.n, {this.active = false, this.done = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? echoYellow : echoSurface2,
        border: done ? Border.all(color: echoYellow, width: 2) : null,
      ),
      child: done && !active
          ? const Icon(Icons.check, size: 15, color: echoYellow)
          : Text('$n',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: active ? echoBlack : echoMuted)),
    );
  }
}

class _WeekDots extends StatelessWidget {
  final int done;
  const _WeekDots({required this.done});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '$done von $caliPerWeek Einheiten diese Woche',
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text('Woche $done/$caliPerWeek  ', style: const TextStyle(color: echoMuted, fontSize: 12)),
        for (var i = 0; i < caliPerWeek; i++)
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(left: 3),
            decoration: BoxDecoration(shape: BoxShape.circle, color: i < done ? echoYellow : echoSurface2),
          ),
      ]),
    );
  }
}

class _Warmup extends StatelessWidget {
  const _Warmup();

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Material(
        color: echoSurface2,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          iconColor: echoYellow,
          collapsedIconColor: echoMuted,
          leading: const Icon(Icons.local_fire_department_outlined, color: echoYellow),
          title: const Text('Aufwärmen · 5 min', style: TextStyle(fontWeight: FontWeight.w700)),
          children: [
            for (final w in caliWarmup)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• $w', style: const TextStyle(fontSize: 14)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WorkoutTile extends StatelessWidget {
  final CaliItem item;
  final String place;
  const _WorkoutTile({required this.item, required this.place});

  @override
  Widget build(BuildContext context) {
    final l = item.level;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: echoSurface2,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => openCaliLevel(context, item.pattern, item.index),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(children: [
              Container(
                decoration: BoxDecoration(color: echoBlack, borderRadius: BorderRadius.circular(8)),
                child: StickFigure(l.figure, height: 58, loops: 3),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${item.pattern.short.toUpperCase()} · STUFE ${item.index + 1}/${item.of}',
                      style: const TextStyle(
                          color: echoYellow, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
                  Text(l.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                  Text(l.dose, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  Text(l.variant(place),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: echoMuted, fontSize: 12, height: 1.3)),
                ]),
              ),
              const Icon(Icons.chevron_right, color: echoMuted),
            ]),
          ),
        ),
      ),
    );
  }
}

class _PatternCard extends StatelessWidget {
  final CaliPattern pattern;
  const _PatternCard({required this.pattern});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final levels = pattern.levelsFor(kneeFriendly: st.kneeFriendly);
    final cur = st.caliLevelOf(pattern);
    return SectionCard(
      title: pattern.name,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(pattern.why, style: const TextStyle(color: echoMuted, fontSize: 13, height: 1.35)),
        const SizedBox(height: 8),
        for (final (i, l) in levels.indexed)
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => openCaliLevel(context, pattern, i),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                _Num(i + 1, active: i == cur, done: i < cur),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.name,
                        style: TextStyle(
                            fontWeight: i == cur ? FontWeight.w900 : FontWeight.w700,
                            color: i > cur ? const Color(0xFFBDBDBD) : Colors.white)),
                    Text(l.dose, style: const TextStyle(color: echoMuted, fontSize: 12)),
                  ]),
                ),
                if (i == cur)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: echoYellow, borderRadius: BorderRadius.circular(8)),
                    child: const Text('Deine Stufe',
                        style: TextStyle(color: echoBlack, fontSize: 11, fontWeight: FontWeight.w900)),
                  ),
                const Icon(Icons.chevron_right, color: echoMuted, size: 20),
              ]),
            ),
          ),
      ]),
    );
  }
}

void openCaliLevel(BuildContext context, CaliPattern p, int index) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => CaliLevelScreen(pattern: p, index: index)));

/// Detailseite einer Übungsstufe: Animation, Zuhause/Studio, Ablauf, Fehler, Stufe setzen.
class CaliLevelScreen extends StatelessWidget {
  final CaliPattern pattern;
  final int index;
  const CaliLevelScreen({super.key, required this.pattern, required this.index});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final levels = pattern.levelsFor(kneeFriendly: st.kneeFriendly);
    final i = index.clamp(0, levels.length - 1);
    final l = levels[i];
    final cur = st.caliLevelOf(pattern);
    final place = st.caliPlace;

    return Scaffold(
      appBar: AppBar(title: Text(l.name)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                Center(child: StickFigure(l.figure, height: 190)),
                const SizedBox(height: 6),
                Text('${pattern.name} · Stufe ${i + 1} von ${levels.length}',
                    style: const TextStyle(color: echoMuted, fontSize: 13)),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(children: [
              Expanded(child: StatTile('Pensum', l.dose)),
              const SizedBox(width: 8),
              Expanded(child: StatTile('Nächste Stufe ab', l.goal)),
            ]),
          ),
          SectionCard(
            title: 'Wo und womit',
            child: Column(children: [
              for (final e in caliPlaces.entries)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: echoSurface2,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: e.key == place ? echoYellow : Colors.transparent, width: 1.5),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(e.key == 'gym' ? Icons.fitness_center : Icons.home_outlined,
                        color: e.key == place ? echoYellow : echoMuted, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(e.value, style: const TextStyle(fontWeight: FontWeight.w900)),
                        const SizedBox(height: 2),
                        Text(l.variant(e.key), style: const TextStyle(fontSize: 14, height: 1.35)),
                      ]),
                    ),
                  ]),
                ),
            ]),
          ),
          SectionCard(
            title: 'So geht\'s',
            child: Column(children: [
              for (final (n, s) in l.steps.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _Num(n + 1, active: true),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(s, style: const TextStyle(height: 1.35)),
                    )),
                  ]),
                ),
            ]),
          ),
          SectionCard(
            title: 'Typische Fehler',
            child: Column(children: [
              for (final m in l.mistakes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1, right: 8),
                      child: Icon(Icons.close, size: 18, color: Color(0xFFFF5A5F)),
                    ),
                    Expanded(child: Text(m, style: const TextStyle(height: 1.35))),
                  ]),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: i == cur
                ? FilledButton.icon(
                    onPressed: i < levels.length - 1
                        ? () {
                            st.setCaliLevel(pattern, i + 1);
                            showSnack(context, 'Stark! Weiter mit „${levels[i + 1].name}“.');
                            Navigator.of(context).pushReplacement(
                                MaterialPageRoute(builder: (_) => CaliLevelScreen(pattern: pattern, index: i + 1)));
                          }
                        : null,
                    icon: const Icon(Icons.trending_up),
                    label: Text(i < levels.length - 1 ? 'Ziel geschafft: nächste Stufe' : 'Höchste Stufe erreicht'),
                  )
                : OutlinedButton.icon(
                    onPressed: () {
                      st.setCaliLevel(pattern, i);
                      showSnack(context, '„${l.name}“ ist jetzt deine Stufe.');
                    },
                    icon: const Icon(Icons.flag_outlined),
                    label: const Text('Das ist meine Stufe'),
                  ),
          ),
        ],
      ),
    );
  }
}
