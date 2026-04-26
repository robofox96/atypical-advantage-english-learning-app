import 'package:atypical_english/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('catalog includes required lesson counts', () {
    expect(LessonCatalog.coreLessonCount, 32);
    expect(LessonCatalog.adultLessonCount, 8);
    expect(
      LessonCatalog.lessonsForPath(LearningPath.core)
          .expand((lesson) => lesson.questions)
          .map((question) => question.type)
          .toSet(),
      containsAll(<ExerciseType>{
        ExerciseType.dragDrop,
        ExerciseType.match,
        ExerciseType.trace,
        ExerciseType.fillBlank,
        ExerciseType.arrangeSentence,
        ExerciseType.storySequence,
      }),
    );
    expect(
      LessonCatalog.lessonsForPath(LearningPath.adult)
          .expand((lesson) => lesson.questions)
          .map((question) => question.type)
          .toSet(),
      contains(ExerciseType.scenarioReply),
    );
  });

  test('accuracy coach rejects grammar and word order shortcuts', () {
    expect(
      AccuracyCoach.matchesText(
        ' The girl is reading. ',
        'The girl is reading.',
      ),
      isTrue,
    );
    expect(
      AccuracyCoach.matchesText('Girl reading.', 'The girl is reading.'),
      isFalse,
    );
    expect(
      AccuracyCoach.matchesOrder(
        const <String>['Girl', 'reading.'],
        const <String>['The', 'girl', 'is', 'reading.'],
      ),
      isFalse,
    );
  });

  test('vision words teach article, spelling, and sentence', () {
    const apple = VisionWord(word: 'apple', confidence: 0.93, source: 'object');
    const bag = VisionWord(word: 'bag', confidence: 0.91, source: 'object');

    expect(apple.article, 'an');
    expect(apple.spelling, 'A P P L E');
    expect(apple.sentence, 'This is an apple.');
    expect(bag.article, 'a');
    expect(bag.sentence, 'This is a bag.');
  });

  test('vision gateway parses cloud vision object responses', () {
    final word = VisionGateway.parseResponse({
      'responses': [
        {
          'localizedObjectAnnotations': [
            {'name': 'Cup', 'score': 0.91},
            {'name': 'Table', 'score': 0.74},
          ],
        },
      ],
    });

    expect(word.word, 'cup');
    expect(word.confidence, 0.91);
    expect(word.source, 'object');
  });

  test('vision gateway parses simple proxy responses', () {
    final word = VisionGateway.parseResponse({
      'word': 'Water Bottle',
      'confidence': '0.84',
    });

    expect(word.word, 'water bottle');
    expect(word.spelling, 'W A T E R   B O T T L E');
    expect(word.sentence, 'This is a water bottle.');
  });

  test('passing a lesson updates streaks and linked profile', () async {
    final state = AppState();
    await state.load();
    await state.saveParentProfile(
      learner: 'Maya',
      parent: 'Nisha',
      relation: 'Mother',
      goal: 3,
    );

    final lesson = LessonCatalog.lessonsForPath(LearningPath.core).first;
    final result = await state.completeLesson(
      lesson: lesson,
      correctAnswers: lesson.questions.length,
      totalQuestions: lesson.questions.length,
    );

    expect(result.passed, isTrue);
    expect(state.learnerName, 'Maya');
    expect(state.parentName, 'Nisha');
    expect(state.dailyGoal, 3);
    expect(state.dailyStreak, 1);
    expect(state.lessonsToday, 1);
  });

  test('placement check recommends grammar when grammar is weak', () {
    final result = PlacementCheck.score({
      'age-group': '8 - 12 years',
      'english-level': 'Intermediate',
      'spell-umbrella': 'UMBRELLA',
      'sentence-order': 'She goes to school every day',
      'error-fix': 'quick|runned',
    });

    expect(result.stage, PlacementStage.grammar);
  });

  test('trace coach rejects the C-shaped B false positive from review', () {
    final evaluation = TraceCoach.evaluate('B', _cShapeAroundB());

    expect(evaluation.canSubmit, isTrue);
    expect(evaluation.isCorrect, isFalse);
  });

  test('trace coach accepts a B with stem and two bowls', () {
    final evaluation = TraceCoach.evaluate('B', _goodBTrace());

    expect(evaluation.isCorrect, isTrue);
  });

  test('trace coach rejects A without its middle line', () {
    final evaluation = TraceCoach.evaluate('A', _aWithoutCrossbar());

    expect(evaluation.isCorrect, isFalse);
    expect(evaluation.message, contains('middle line'));
  });

  test('trace coach rejects loop and vertical stroke pretending to be A', () {
    final evaluation = TraceCoach.evaluate('A', _loopAndVerticalPretendA());

    expect(evaluation.canSubmit, isTrue);
    expect(evaluation.isCorrect, isFalse);
  });

  test('trace coach rejects screenshot-style scribble pretending to be A', () {
    final evaluation = TraceCoach.evaluate('A', _screenshotFakeA());

    expect(evaluation.canSubmit, isTrue);
    expect(evaluation.isCorrect, isFalse);
  });

  test('trace coach accepts a complete A shape', () {
    final evaluation = TraceCoach.evaluate('A', _goodATrace());

    expect(evaluation.isCorrect, isTrue);
  });

  test('trace coach rejects tiny or incomplete tracing', () {
    final evaluation = TraceCoach.evaluate('A', const [
      Offset(10, 10),
      Offset(16, 22),
      Offset(21, 28),
    ]);

    expect(evaluation.canSubmit, isFalse);
    expect(evaluation.isCorrect, isFalse);
  });

  testWidgets('opens to placement check before the map', (tester) async {
    await tester.pumpWidget(const AtypicalEnglishApp());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining("I'm Lumio"), findsOneWidget);
    expect(find.text('Coming up: 5 quick questions'), findsOneWidget);
    expect(find.text('Atypical English'), findsNothing);
    expect(find.textContaining('Login'), findsNothing);
    expect(find.textContaining('Sign'), findsNothing);
  });

  testWidgets('opens home map after placement is complete', (tester) async {
    SharedPreferences.setMockInitialValues({'placement_complete': true});

    await tester.pumpWidget(const AtypicalEnglishApp());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Atypical English'), findsOneWidget);
    expect(find.byKey(const ValueKey('open-object-explorer')), findsOneWidget);
    expect(find.byKey(const ValueKey('open-trail')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('open-trail')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Adventure Trail'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.textContaining('Login'), findsNothing);
    expect(find.textContaining('Sign'), findsNothing);
  });

  testWidgets('first level appears in the home adventure', (tester) async {
    SharedPreferences.setMockInitialValues({'placement_complete': true});
    tester.view.physicalSize = const Size(430, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AtypicalEnglishApp());
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.byKey(const ValueKey('open-trail')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Adventure Trail'), findsOneWidget);
    expect(find.byKey(const ValueKey('level-1')), findsOneWidget);
  });

  testWidgets('object writing lesson opens from home card', (tester) async {
    SharedPreferences.setMockInitialValues({'placement_complete': true});

    await tester.pumpWidget(const AtypicalEnglishApp());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('open-object-writing')),
      340,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.tap(find.byKey(const ValueKey('open-object-writing')));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }

    expect(find.text('Choose an object'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('object-marker-SUN')));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }

    expect(find.text('SUN'), findsOneWidget);
    expect(find.text('Say it'), findsNothing);
    expect(find.text('This is SUN'), findsNothing);
    expect(
        find.byKey(const ValueKey('object-tracing-video-SUN')), findsOneWidget);
  });
}

List<Offset> _cShapeAroundB() {
  return const [
    Offset(168, 92),
    Offset(142, 94),
    Offset(116, 112),
    Offset(98, 150),
    Offset(96, 190),
    Offset(112, 230),
    Offset(148, 254),
    Offset(190, 250),
  ];
}

List<Offset> _goodBTrace() {
  return const [
    Offset(92, 72),
    Offset(92, 112),
    Offset(92, 152),
    Offset(92, 194),
    Offset(92, 238),
    Offset(92, 72),
    Offset(136, 74),
    Offset(172, 94),
    Offset(176, 126),
    Offset(145, 152),
    Offset(96, 154),
    Offset(145, 158),
    Offset(160, 160),
    Offset(184, 184),
    Offset(182, 222),
    Offset(145, 244),
    Offset(92, 238),
  ];
}

List<Offset> _aWithoutCrossbar() {
  return const [
    Offset(88, 236),
    Offset(108, 184),
    Offset(128, 130),
    Offset(148, 74),
    Offset(168, 128),
    Offset(188, 184),
    Offset(200, 212),
    Offset(210, 238),
  ];
}

List<Offset> _loopAndVerticalPretendA() {
  return const [
    Offset(118, 238),
    Offset(118, 204),
    Offset(120, 162),
    Offset(124, 118),
    Offset(128, 74),
    Offset(124, 128),
    Offset(122, 184),
    Offset(122, 230),
    Offset(102, 218),
    Offset(88, 196),
    Offset(88, 170),
    Offset(102, 148),
    Offset(128, 140),
    Offset(158, 146),
    Offset(176, 168),
    Offset(178, 196),
    Offset(164, 222),
    Offset(136, 236),
    Offset(108, 230),
  ];
}

List<Offset> _screenshotFakeA() {
  return const [
    Offset(228, 170),
    Offset(224, 205),
    Offset(236, 260),
    Offset(238, 318),
    Offset(226, 356),
    Offset(224, 402),
    Offset(224, 462),
    Offset(252, 468),
    Offset(304, 452),
    Offset(366, 414),
    Offset(386, 360),
    Offset(354, 314),
    Offset(306, 306),
    Offset(260, 326),
    Offset(238, 358),
    Offset(300, 210),
    Offset(252, 440),
    Offset(318, 394),
    Offset(360, 338),
    Offset(390, 362),
    Offset(392, 420),
    Offset(350, 455),
    Offset(284, 466),
  ];
}

List<Offset> _goodATrace() {
  return const [
    Offset(88, 236),
    Offset(108, 184),
    Offset(128, 130),
    Offset(148, 74),
    Offset(168, 128),
    Offset(188, 184),
    Offset(200, 212),
    Offset(210, 238),
    Offset(118, 158),
    Offset(148, 154),
    Offset(178, 158),
  ];
}
