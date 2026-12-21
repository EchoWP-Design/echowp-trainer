import 'package:echowp_trainer/app_state.dart';
import 'package:echowp_trainer/logic/calisthenics.dart';
import 'package:echowp_trainer/screens/calisthenics_screen.dart';
import 'package:echowp_trainer/services/storage.dart';
import 'package:echowp_trainer/widgets/stick_figure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  test('jede Stufe hat Zuhause, Studio, Ablauf, Fehler und eine Figur', () {
    final keys = <String>{};
    for (final p in caliPatterns) {
      expect(p.levels.length, greaterThanOrEqualTo(4), reason: p.key);
      for (final l in p.levels) {
        expect(keys.add(l.key), isTrue, reason: 'doppelt: ${l.key}');
        expect(l.home, isNotEmpty);
        expect(l.gym, isNotEmpty);
        expect(l.home, isNot(l.gym), reason: l.key);
        expect(l.steps.length, greaterThanOrEqualTo(3), reason: l.key);
        expect(l.mistakes, isNotEmpty);
        expect(figures.containsKey(l.figure), isTrue, reason: l.figure);
        expect(l.min, lessThan(l.max));
      }
    }
    expect(caliPatterns.map((p) => p.key), ['push', 'pull', 'legs', 'core']);
  });

  test('Knieschonend blendet Stufen mit tiefer Kniebeugung aus', () {
    final legs = caliPattern('legs')!;
    expect(legs.levels.any((l) => l.kneeLoad), isTrue);
    final ok = legs.levelsFor(kneeFriendly: true);
    expect(ok.any((l) => l.kneeLoad), isFalse);
    // Gespeicherte höchste Stufe wird bei Knieschonend gekürzt
    expect(caliLevelIndex({'legs': 4}, legs, kneeFriendly: true), ok.length - 1);
    expect(caliLevelIndex({'legs': 4}, legs, kneeFriendly: false), 4);
    expect(caliLevelIndex({'legs': -3}, legs, kneeFriendly: false), 0);
    expect(caliLevelIndex(null, legs, kneeFriendly: false), 0);
  });

  test('Einheit: aus jeder Bewegung die aktuelle Stufe', () {
    final w = caliWorkout({'push': 3, 'pull': 99}, kneeFriendly: false);
    expect(w.length, 4);
    expect(w[0].level.key, 'pushup');
    expect(w[1].isTop, isTrue);
    expect(w[2].level.key, 'glute_bridge');
  });

  test('Stufenregel und Anzeige', () {
    final l = caliPattern('push')!.levels[1]; // 3 × 8–12
    expect(l.dose, '3 × 8–12 Wdh.');
    expect(caliReadyForNext(l, [12, 12, 12]), isTrue);
    expect(caliReadyForNext(l, [12, 12, 11]), isFalse);
    expect(caliReadyForNext(l, [12, 12]), isFalse);
    final hold = caliPattern('pull')!.levels.first;
    expect(hold.isHold, isTrue);
    expect(hold.dose, '3 × 15–30 s halten');
  });

  test('Erledigte Einheiten pro Woche', () {
    var d = caliMarkDone(null, '2026-12-21');
    d = caliMarkDone(d, '2026-12-21');
    d = caliMarkDone(d, '2026-12-23');
    d = caliMarkDone(d, '2026-12-28');
    expect(d, ['2026-12-21', '2026-12-23', '2026-12-28']);
    expect(caliDoneInWeek(d, '2026-12-21', '2026-12-27'), 2);
  });

  test('Kniegelenk wird mit passender Länge berechnet', () {
    final k = solveJoint((0, 32), (0, 6), 16, 16, 1);
    expect(k.$1, greaterThan(0)); // Knie zeigt nach vorn
    final straight = solveJoint((0, 40), (0, 0), 16, 16, 1);
    expect(straight.$1, closeTo(0, 1e-9));
  });

  test('AppState speichert Ort, Stufe und erledigte Einheit', () async {
    final st = AppState(Store.memory(), MemorySecrets(), clock: () => DateTime(2026, 12, 21, 9));
    await st.init();
    expect(st.caliPlace, 'home');
    st.setCaliPlace('gym');
    expect(st.caliPlace, 'gym');
    final push = caliPattern('push')!;
    st.setCaliLevel(push, 2);
    expect(st.caliToday.first.level.key, 'knee_pushup');
    st.setCaliLevel(push, 50);
    expect(st.caliLevelOf(push), push.levels.length - 1);
    st.toggleCaliToday();
    expect(st.caliDoneToday, isTrue);
    expect(st.caliDoneThisWeek, 1);
    st.toggleCaliToday();
    expect(st.caliDoneThisWeek, 0);
  });

  testWidgets('Detailseite zeigt Zuhause und Studio, Stufe lässt sich setzen', (tester) async {
    final st = AppState(Store.memory(), MemorySecrets(), clock: () => DateTime(2026, 12, 21, 9));
    await st.init();
    final pull = caliPattern('pull')!;
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: st,
      child: MaterialApp(home: CaliLevelScreen(pattern: pull, index: 1)),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Zuhause'), findsOneWidget);
    expect(find.text('Studio'), findsOneWidget);
    expect(find.textContaining('Esstisch'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Das ist meine Stufe'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Das ist meine Stufe'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(st.caliLevelOf(pull), 1);
    expect(find.text('Ziel geschafft: nächste Stufe'), findsOneWidget);
    await tester.pumpWidget(const SizedBox()); // Endlos-Animation beenden
  });
}
