/// Calisthenics für absolute Einsteiger: vier Grundbewegungen (Drücken, Ziehen, Beine, Rumpf),
/// je eine Stufenleiter vom leichtesten Einstieg bis zur Zielübung. Jede Stufe gibt es zuhause
/// und im Studio. Reine Daten und Regeln, ohne Flutter, damit sie testbar bleiben.
library;

class CaliLevel {
  final String key, name;

  /// Kennung der Strichfigur (`widgets/stick_figure.dart`)
  final String figure;
  final int sets, min, max;

  /// 'Wdh.', 's' (Halten) oder 'Wdh./Seite'
  final String unit;
  final String home, gym;
  final List<String> steps, mistakes;

  /// Tiefe Kniebeugung unter voller Last: bei „Knieschonend“ ausgeblendet
  final bool kneeLoad;

  const CaliLevel(
    this.key,
    this.name, {
    required this.figure,
    this.sets = 3,
    required this.min,
    required this.max,
    this.unit = 'Wdh.',
    required this.home,
    required this.gym,
    required this.steps,
    required this.mistakes,
    this.kneeLoad = false,
  });

  bool get isHold => unit == 's';

  /// z. B. „3 × 8–12 Wdh.“ oder „3 × 20–40 s halten“
  String get dose => '$sets × $min–$max ${isHold ? 's halten' : unit}';

  /// Ziel, ab dem die nächste Stufe dran ist
  String get goal => '$sets × $max ${isHold ? 's' : unit}';

  String variant(String place) => place == 'gym' ? gym : home;
}

class CaliPattern {
  final String key, name, short, why;
  final List<CaliLevel> levels;
  const CaliPattern(this.key, this.name, this.short, this.why, this.levels);

  /// Stufen, die bei der Knie-Einstellung erlaubt sind
  List<CaliLevel> levelsFor({required bool kneeFriendly}) =>
      kneeFriendly ? levels.where((l) => !l.kneeLoad).toList() : levels;
}

const caliPlaces = {'home': 'Zuhause', 'gym': 'Studio'};

/// Grundlagen in einfacher Sprache.
const caliBasics = <(String, String)>[
  (
    'Was ist Calisthenics?',
    'Training mit dem eigenen Körpergewicht: drücken, ziehen, beugen, halten. Du brauchst kaum '
        'Geräte, am Anfang reichen Boden, Wand, Tisch und Stuhl. Später kommt eine Stange zum Hängen dazu.'
  ),
  (
    'Warum lohnt sich das?',
    'Du wirst stärker in Bewegungen, die du im Alltag brauchst, trainierst Rumpf und Gelenke gleich mit '
        'und kannst überall üben. Fortschritt ist leicht zu sehen: heute an der Wand, in ein paar Wochen am Boden.'
  ),
  (
    'Wie trainiere ich?',
    '3 Mal pro Woche Ganzkörper, mit einem Tag Pause dazwischen (z. B. Mo, Mi, Fr). Jede Einheit: '
        '5 Minuten aufwärmen, dann je eine Übung aus Drücken, Ziehen, Beine und Rumpf, 3 Sätze, '
        '60 bis 90 Sekunden Pause zwischen den Sätzen. Dauer etwa 30 bis 40 Minuten.'
  ),
  (
    'Wann geht es weiter?',
    'Jede Übung hat Stufen. Schaffst du die obere Zahl in allen Sätzen sauber, und das zwei Einheiten '
        'hintereinander, gehst du eine Stufe höher. Bis dahin: lieber eine Wiederholung weniger, aber sauber.'
  ),
];

const caliRules = <String>[
  'Technik vor Zahl: sauber und langsam, 2 Sekunden runter, 1 Sekunde hoch.',
  'Ausatmen bei der Anstrengung, nie die Luft anhalten.',
  'Die letzten 1 bis 2 Wiederholungen dürfen schwer sein, Schmerz nicht. Bei stechendem Schmerz aufhören.',
  'Muskelkater ist normal. Trainiere erst wieder, wenn er fast weg ist.',
];

const caliWarmup = <String>[
  'Arme kreisen, je 10 vor und zurück',
  'Schulterblätter zusammen und auseinander, 10 ×',
  'Hüfte kreisen und Katze-Kuh im Vierfüßlerstand, je 8 ×',
  'Zehenspitzen-Stand und leichte Kniebeugen zum Stuhl, je 10 ×',
  'Erste Übung einmal ganz leicht vormachen',
];

const caliPatterns = <CaliPattern>[
  CaliPattern(
    'push',
    'Drücken',
    'Drücken',
    'Brust, Schultern und Arme. Ziel: saubere Liegestütze am Boden.',
    [
      CaliLevel(
        'wall_pushup',
        'Wand-Liegestütz',
        figure: 'wall_pushup',
        min: 10,
        max: 15,
        home: 'An einer freien Wand. Hände etwas breiter als die Schultern auf Brusthöhe, '
            'einen großen Schritt zurück.',
        gym: 'An der Wand, an einem festen Rack-Pfosten oder am Rahmen des Kabelzugs.',
        steps: [
          'Hände schulterbreit auf Brusthöhe an die Wand, Arme gestreckt.',
          'Körper bleibt ein Brett: Po und Bauch leicht anspannen.',
          'Langsam mit der Brust zur Wand, Ellbogen schräg nach hinten (nicht zur Seite).',
          'Kräftig zurückdrücken, bis die Arme wieder gestreckt sind.',
        ],
        mistakes: [
          'Hüfte knickt ein oder Po steht raus',
          'Ellbogen zeigen weit nach außen',
          'Kopf geht vor, Brust nicht'
        ],
      ),
      CaliLevel(
        'incline_pushup',
        'Erhöhter Liegestütz',
        figure: 'incline_pushup',
        min: 8,
        max: 12,
        home: 'Hände auf eine stabile Tischkante, Arbeitsplatte oder Sofalehne. '
            'Je tiefer die Ablage, desto schwerer.',
        gym: 'Hände auf eine Flachbank, einen Kasten oder die Stange in der Multipresse auf Hüfthöhe.',
        steps: [
          'Hände schulterbreit auf die Kante, Füße zurück, bis der Körper eine gerade Linie ist.',
          'Brust langsam zur Kante senken, Ellbogen etwa 45° vom Körper.',
          'Brust berührt fast die Kante, dann gerade hochdrücken.',
        ],
        mistakes: ['Ablage rutscht oder wackelt', 'Hüfte hängt durch', 'Nur halbe Bewegung'],
      ),
      CaliLevel(
        'knee_pushup',
        'Liegestütz auf den Knien',
        figure: 'knee_pushup',
        min: 8,
        max: 12,
        home: 'Auf einer Matte oder einem gefalteten Handtuch unter den Knien.',
        gym: 'Auf einer Gymnastikmatte, Knie gepolstert.',
        steps: [
          'Knie auf die Matte, Hände unter den Schultern, Körper von Knie bis Kopf gerade.',
          'Brust langsam Richtung Boden, bis sie fast aufsetzt.',
          'Hochdrücken, Bauch bleibt fest.',
        ],
        mistakes: ['Hüfte bleibt hinten, nur der Oberkörper bewegt sich', 'Hände zu weit vorn'],
      ),
      CaliLevel(
        'pushup',
        'Liegestütz',
        figure: 'pushup',
        min: 5,
        max: 10,
        home: 'Am Boden. Bei empfindlichen Handgelenken auf Fäusten oder Liegestützgriffen.',
        gym: 'Am Boden oder mit Liegestützgriffen bzw. Kurzhanteln als Griff.',
        steps: [
          'Hände unter den Schultern, Füße zusammen, Körper ein Brett.',
          'Langsam runter, bis die Brust eine Faust über dem Boden ist.',
          'Kraftvoll hochdrücken, Ellbogen am Ende gestreckt.',
        ],
        mistakes: ['Durchhängendes Hohlkreuz', 'Kopf nickt Richtung Boden', 'Ellbogen im 90°-Winkel nach außen'],
      ),
      CaliLevel(
        'diamond_pushup',
        'Enger Liegestütz',
        figure: 'pushup',
        min: 5,
        max: 10,
        home: 'Am Boden, Hände eng zusammen unter der Brust.',
        gym: 'Am Boden oder mit den Händen auf einer Kurzhantel.',
        steps: [
          'Hände eng unter der Brust, Daumen und Zeigefinger bilden ein Dreieck.',
          'Ellbogen dicht am Körper nach hinten, langsam runter.',
          'Hochdrücken, ohne dass die Ellbogen ausweichen.',
        ],
        mistakes: ['Ellbogen gehen zur Seite', 'Zu schnell, mit Schwung'],
      ),
    ],
  ),
  CaliPattern(
    'pull',
    'Ziehen',
    'Ziehen',
    'Rücken, Griff und Bizeps, gut für die Haltung. Ziel: der erste Klimmzug.',
    [
      CaliLevel(
        'dead_hang',
        'Hängen an der Stange',
        figure: 'dead_hang',
        min: 15,
        max: 30,
        unit: 's',
        home: 'Türreckstange zum Einhängen in den Türrahmen (ohne Bohren), Klettergerüst auf dem Spielplatz '
            'oder ein stabiler Ast. Ist die Stange niedrig, Knie anwinkeln.',
        gym: 'An der Klimmzugstange. Bei schwachem Griff Füße auf eine Box und nur einen Teil des Gewichts hängen.',
        steps: [
          'Stange schulterbreit greifen, Daumen umschließt die Stange.',
          'Langsam das Gewicht übernehmen, Füße vom Boden.',
          'Schultern aktiv: leicht von den Ohren weg nach unten ziehen.',
          'Ruhig atmen und halten.',
        ],
        mistakes: ['Ins Hängen fallen lassen', 'Schultern bis zu den Ohren hochgezogen', 'Abspringen statt absteigen'],
      ),
      CaliLevel(
        'table_row',
        'Rudern unter dem Tisch',
        figure: 'row',
        min: 8,
        max: 12,
        home: 'Unter einem stabilen, schweren Esstisch (vorher prüfen, dass er nicht kippt) oder mit einem '
            'festen Handtuch über einer geschlossenen Tür auf der Scharnierseite.',
        gym: 'An der Multipresse mit Stange auf Hüfthöhe, an Ringen oder am Schlingentrainer (TRX).',
        steps: [
          'Unter die Kante legen, Hände schulterbreit, Fersen am Boden, Körper gerade.',
          'Brust zur Kante ziehen, Schulterblätter zusammen.',
          'Kurz oben halten, langsam ablassen, bis die Arme gestreckt sind.',
          'Leichter: Knie beugen. Schwerer: Füße weiter vor.',
        ],
        mistakes: ['Hüfte sackt ab', 'Kinn statt Brust zur Stange', 'Ruckartig ziehen'],
      ),
      CaliLevel(
        'negative_pullup',
        'Negativer Klimmzug',
        figure: 'pullup',
        min: 3,
        max: 5,
        home: 'Türreckstange und ein stabiler Stuhl zum Hochsteigen.',
        gym: 'Klimmzugstange und eine Box zum Hochsteigen.',
        steps: [
          'Über die Box/den Stuhl hochsteigen, bis das Kinn über der Stange ist.',
          'Füße lösen und so langsam wie möglich ablassen, Ziel 5 Sekunden.',
          'Unten ankommen, absteigen, wieder hochsteigen. Nicht hochziehen.',
        ],
        mistakes: ['Nach unten fallen lassen', 'Unten ruckartig in die gestreckten Arme fallen'],
      ),
      CaliLevel(
        'band_pullup',
        'Klimmzug mit Hilfe',
        figure: 'pullup',
        min: 5,
        max: 8,
        home: 'Widerstandsband an der Türreckstange einhängen, Fuß oder Knie in die Schlaufe.',
        gym: 'Klimmzug-Maschine mit Gegengewicht oder Widerstandsband an der Stange.',
        steps: [
          'Stange schulterbreit greifen, Fuß ins Band, Schultern aktiv nach unten.',
          'Brust Richtung Stange ziehen, bis das Kinn darüber ist.',
          'Langsam ablassen bis zum gestreckten Arm.',
          'Wird es leicht: dünneres Band bzw. weniger Gegengewicht.',
        ],
        mistakes: ['Schwung mit den Beinen', 'Nur halbe Bewegung oben'],
      ),
      CaliLevel(
        'pullup',
        'Klimmzug',
        figure: 'pullup',
        min: 3,
        max: 8,
        home: 'An der Türreckstange oder am Klettergerüst.',
        gym: 'An der Klimmzugstange.',
        steps: [
          'Aus dem ruhigen Hängen die Schultern nach unten ziehen.',
          'Mit der Brust zur Stange ziehen, Ellbogen Richtung Hosentasche.',
          'Kinn über die Stange, dann kontrolliert ablassen.',
        ],
        mistakes: ['Strampeln oder Schwingen', 'Kopf nach vorn recken statt Brust hoch'],
      ),
    ],
  ),
  CaliPattern(
    'legs',
    'Beine & Hüfte',
    'Beine',
    'Po, Oberschenkel und Hüfte. Ziel: sichere Kniebeugen und Treppenkraft.',
    [
      CaliLevel(
        'glute_bridge',
        'Hüftbrücke',
        figure: 'glute_bridge',
        min: 12,
        max: 20,
        home: 'Auf dem Rücken auf einer Matte oder dem Teppich.',
        gym: 'Auf einer Matte; schwerer mit einer Hantelscheibe auf der Hüfte.',
        steps: [
          'Rückenlage, Füße hüftbreit aufgestellt, Arme neben dem Körper.',
          'Po anspannen und Hüfte heben, bis Knie, Hüfte und Schultern eine Linie bilden.',
          'Oben kurz halten, langsam ablegen.',
        ],
        mistakes: ['Hohlkreuz statt Po-Spannung', 'Füße zu weit vom Po entfernt'],
      ),
      CaliLevel(
        'box_squat',
        'Kniebeuge zum Stuhl',
        figure: 'box_squat',
        min: 10,
        max: 15,
        home: 'Vor einem stabilen Stuhl oder der Sofakante. Je höher die Sitzfläche, desto leichter.',
        gym: 'Vor einer Flachbank oder Box. Schwerer: Kurzhantel vor der Brust halten.',
        steps: [
          'Füße schulterbreit, Fußspitzen leicht nach außen, Arme nach vorn.',
          'Po nach hinten schieben, als würdest du dich setzen.',
          'Sitzfläche nur antippen, nicht plumpsen lassen.',
          'Über die ganze Fußsohle hochdrücken.',
        ],
        mistakes: ['Knie fallen nach innen', 'Fersen heben ab', 'Auf den Stuhl fallen lassen'],
      ),
      CaliLevel(
        'squat',
        'Kniebeuge',
        figure: 'squat',
        min: 10,
        max: 20,
        home: 'Frei im Raum. Zur Sicherheit anfangs mit einer Hand an der Tür halten.',
        gym: 'Frei oder als Goblet-Kniebeuge mit einer leichten Kettlebell vor der Brust.',
        steps: [
          'Füße schulterbreit, Brust aufrecht.',
          'Po nach hinten und unten, so tief es schmerzfrei und mit geradem Rücken geht.',
          'Knie zeigen in Richtung der Fußspitzen.',
          'Kraftvoll hochdrücken.',
        ],
        mistakes: ['Rundrücken unten', 'Knie nach innen', 'Gewicht auf den Zehen'],
      ),
      CaliLevel(
        'step_up',
        'Aufsteigen auf eine Stufe',
        figure: 'step_up',
        min: 8,
        max: 12,
        unit: 'Wdh./Seite',
        home: 'Unterste Treppenstufe oder ein stabiler, niedriger Hocker. Hand am Geländer ist erlaubt.',
        gym: 'Auf eine Step-Box oder Flachbank; schwerer mit Kurzhanteln in den Händen.',
        steps: [
          'Ganzen Fuß auf die Stufe setzen.',
          'Über dieses Bein hochdrücken, das hintere Bein hilft kaum mit.',
          'Oben gerade stehen, langsam mit demselben Bein wieder runter.',
          'Alle Wiederholungen auf einer Seite, dann wechseln.',
        ],
        mistakes: ['Vom hinteren Fuß abstoßen', 'Knie knickt nach innen', 'Stufe zu hoch'],
      ),
      CaliLevel(
        'single_leg_box_squat',
        'Einbeinige Kniebeuge zum Stuhl',
        figure: 'box_squat',
        min: 5,
        max: 8,
        unit: 'Wdh./Seite',
        kneeLoad: true,
        home: 'Vor einem hohen, stabilen Stuhl oder dem Bett. Eine Hand an der Wand ist erlaubt.',
        gym: 'Vor einer hohen Box oder Bank, anfangs mit Halt am Rack.',
        steps: [
          'Auf einem Bein vor der Sitzfläche stehen, das andere Bein leicht nach vorn.',
          'Langsam auf die Sitzfläche setzen, Knie bleibt über dem Fuß.',
          'Ohne Schwung auf einem Bein wieder aufstehen.',
        ],
        mistakes: ['Plumpsen statt kontrolliert setzen', 'Knie knickt nach innen'],
      ),
    ],
  ),
  CaliPattern(
    'core',
    'Rumpf',
    'Rumpf',
    'Bauch und unterer Rücken. Schützt die Wirbelsäule bei allen anderen Übungen.',
    [
      CaliLevel(
        'dead_bug',
        'Dead Bug (Käfer)',
        figure: 'dead_bug',
        min: 6,
        max: 10,
        unit: 'Wdh./Seite',
        home: 'Auf dem Rücken auf einer Matte oder dem Teppich.',
        gym: 'Auf einer Matte; schwerer mit leichter Hantelscheibe in den Händen.',
        steps: [
          'Rückenlage, Arme zur Decke, Knie über der Hüfte gebeugt.',
          'Unteren Rücken sanft in den Boden drücken.',
          'Langsam einen Arm nach hinten und das gegenüberliegende Bein nach vorn strecken.',
          'Zurück zur Mitte, Seite wechseln. Ruhig ausatmen.',
        ],
        mistakes: ['Hohlkreuz, der Rücken hebt ab', 'Zu schnell'],
      ),
      CaliLevel(
        'plank',
        'Unterarmstütz',
        figure: 'plank',
        min: 20,
        max: 45,
        unit: 's',
        home: 'Auf einer Matte. Leichter: Knie auf den Boden.',
        gym: 'Auf einer Matte.',
        steps: [
          'Unterarme unter den Schultern, Füße hüftbreit.',
          'Körper ein Brett: Po und Bauch fest, Blick zum Boden.',
          'Ruhig weiteratmen und halten.',
        ],
        mistakes: ['Po zu hoch oder Hüfte hängt durch', 'Luft anhalten'],
      ),
      CaliLevel(
        'hollow_hold',
        'Hollow Hold (Schiffchen)',
        figure: 'hollow_hold',
        min: 15,
        max: 30,
        unit: 's',
        home: 'Auf einer Matte. Leichter: Knie gebeugt, Arme neben dem Körper.',
        gym: 'Auf einer Matte.',
        steps: [
          'Rückenlage, unteren Rücken fest in den Boden.',
          'Schultern und gestreckte Beine knapp vom Boden heben.',
          'Arme neben den Kopf strecken, wenn es leicht wird.',
          'Halten, solange der Rücken am Boden bleibt.',
        ],
        mistakes: ['Hohlkreuz', 'Beine zu tief für die eigene Kraft'],
      ),
      CaliLevel(
        'hanging_knee_raise',
        'Knieheben im Hang',
        figure: 'knee_raise',
        min: 6,
        max: 12,
        home: 'An der Türreckstange (Knie anwinkeln, wenn sie niedrig ist) oder am Klettergerüst.',
        gym: 'An der Klimmzugstange oder am Dip-Turm mit Unterarmauflage (Kapitänsstuhl).',
        steps: [
          'Ruhig hängen, Schultern aktiv nach unten.',
          'Knie langsam Richtung Brust ziehen, Becken leicht einrollen.',
          'Kontrolliert ablassen, ohne zu schwingen.',
        ],
        mistakes: ['Mit Schwung arbeiten', 'Nur die Oberschenkel heben, Becken bleibt starr'],
      ),
    ],
  ),
];

CaliPattern? caliPattern(String key) {
  for (final p in caliPatterns) {
    if (p.key == key) return p;
  }
  return null;
}

/// Gespeicherte Stufen (Muster → Index) auf gültige Werte bringen.
/// Bei „Knieschonend“ wird auf die erlaubten Stufen gekürzt.
int caliLevelIndex(Map? stored, CaliPattern p, {required bool kneeFriendly}) {
  final n = p.levelsFor(kneeFriendly: kneeFriendly).length;
  final v = (stored?[p.key] as num?)?.toInt() ?? 0;
  return v.clamp(0, n - 1);
}

class CaliItem {
  final CaliPattern pattern;
  final CaliLevel level;
  final int index, of;
  const CaliItem(this.pattern, this.level, this.index, this.of);
  bool get isTop => index >= of - 1;
}

/// Die Einheit für heute: aus jedem Bewegungsmuster die aktuelle Stufe.
List<CaliItem> caliWorkout(Map? stored, {required bool kneeFriendly}) => [
      for (final p in caliPatterns)
        () {
          final lv = p.levelsFor(kneeFriendly: kneeFriendly);
          final i = caliLevelIndex(stored, p, kneeFriendly: kneeFriendly);
          return CaliItem(p, lv[i], i, lv.length);
        }()
    ];

/// Stufenregel: alle Sätze an der oberen Zahl → nächste Stufe.
bool caliReadyForNext(CaliLevel l, List<int> done) =>
    done.length >= l.sets && done.take(l.sets).every((x) => x >= l.max);

/// Eintrag „Einheit erledigt“: Datumsliste ohne Doppelte, sortiert.
List<String> caliMarkDone(List? dates, String day) {
  final s = {...?dates?.whereType<String>(), day}.toList()..sort();
  return s.length > 120 ? s.sublist(s.length - 120) : s;
}

/// Einheiten in der Woche ab [weekStart] (ISO-Datum).
int caliDoneInWeek(List? dates, String weekStart, String weekEnd) => (dates ?? const [])
    .whereType<String>()
    .where((d) => d.compareTo(weekStart) >= 0 && d.compareTo(weekEnd) <= 0)
    .length;

const caliPerWeek = 3;
