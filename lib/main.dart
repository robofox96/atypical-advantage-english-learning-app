import 'dart:convert';
import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tracing_game/tracing_game.dart';

void main() {
  runApp(const AtypicalEnglishApp());
}

enum LearningPath { core, adult }

enum ExerciseType {
  dragDrop,
  match,
  trace,
  fillBlank,
  arrangeSentence,
  storySequence,
  scenarioReply,
}

enum PlacementStage { buildingBlocks, vocabulary, grammar, sentences }

extension PlacementStageLabel on PlacementStage {
  String get label => switch (this) {
        PlacementStage.buildingBlocks => 'Building Blocks',
        PlacementStage.vocabulary => 'Vocabulary',
        PlacementStage.grammar => 'Grammar',
        PlacementStage.sentences => 'Sentences',
      };

  String get shortHint => switch (this) {
        PlacementStage.buildingBlocks => 'Start with letters and tracing.',
        PlacementStage.vocabulary => 'Start with picture-word meaning.',
        PlacementStage.grammar => 'Start with small grammar words.',
        PlacementStage.sentences => 'Start with sentence building.',
      };

  IconData get icon => switch (this) {
        PlacementStage.buildingBlocks => Icons.text_fields_rounded,
        PlacementStage.vocabulary => Icons.image_search_rounded,
        PlacementStage.grammar => Icons.extension_rounded,
        PlacementStage.sentences => Icons.view_column_rounded,
      };
}

extension LearningPathLabel on LearningPath {
  String get label => switch (this) {
        LearningPath.core => 'Core',
        LearningPath.adult => 'Work',
      };

  String get description => switch (this) {
        LearningPath.core => 'Picture lessons',
        LearningPath.adult => 'Workplace bonus',
      };
}

class AtypicalEnglishApp extends StatefulWidget {
  const AtypicalEnglishApp({super.key});

  @override
  State<AtypicalEnglishApp> createState() => _AtypicalEnglishAppState();
}

class _AtypicalEnglishAppState extends State<AtypicalEnglishApp> {
  late final AppState appState;

  @override
  void initState() {
    super.initState();
    appState = AppState()..load();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'Atypical English',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          builder: (context, child) => ResponsiveAppFrame(
            child: child ?? const SizedBox.shrink(),
          ),
          home: appState.loaded && appState.placementComplete
              ? HomeScreen(state: appState)
              : PlacementScreen(state: appState),
        );
      },
    );
  }
}

class _ObjectWritingCard extends StatelessWidget {
  const _ObjectWritingCard({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        key: const ValueKey('open-object-writing'),
        borderRadius: BorderRadius.circular(24),
        onTap: onOpen,
        child: Container(
          height: 180,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color(0xFFFFF6E7),
                Color(0xFFE8F5FF),
                Color(0xFFF3E9FF),
              ],
            ),
          ),
          child: Stack(
            children: [
              const Positioned(
                right: 18,
                top: 10,
                child:
                    Icon(Icons.draw_rounded, color: AppTheme.coral, size: 70),
              ),
              const Positioned(
                right: 0,
                bottom: 4,
                child: _AnimatedBuddy(color: AppTheme.gold),
              ),
              Positioned(
                left: 0,
                right: 110,
                top: 0,
                child: Text(
                  'Write with objects',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              Positioned(
                left: 0,
                right: 132,
                top: 48,
                child: Text(
                  'Tap a picture, see the word, trace it, then write it.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              Positioned(
                left: 0,
                bottom: 0,
                child: FilledButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.create_rounded),
                  label: const Text('Start learning'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum ObjectWritingStage { choose, observe, trace, celebrate }

class ObjectLessonItem {
  const ObjectLessonItem({
    required this.word,
    required this.icon,
    required this.hotspot,
    required this.color,
    required this.encouragement,
    required this.media,
  });

  final String word;
  final IconData icon;
  final Rect hotspot;
  final Color color;
  final String encouragement;
  final ObjectLessonMedia media;
}

class ObjectLessonMedia {
  const ObjectLessonMedia({
    this.imageAsset,
    this.tracingVideoAsset,
  });

  final String? imageAsset;
  final String? tracingVideoAsset;
}

class ObjectWritingLessonScreen extends StatefulWidget {
  const ObjectWritingLessonScreen({super.key});

  @override
  State<ObjectWritingLessonScreen> createState() =>
      _ObjectWritingLessonScreenState();
}

class _ObjectWritingLessonScreenState extends State<ObjectWritingLessonScreen> {
  static const _sceneImageAsset =
      'assets/object_lessons/images/words_around_us.jpeg';

  static const List<ObjectLessonItem> _items = <ObjectLessonItem>[
    ObjectLessonItem(
      word: 'SUN',
      icon: Icons.wb_sunny_rounded,
      hotspot: Rect.fromLTWH(0.20, 0.12, 0.22, 0.12),
      color: AppTheme.gold,
      encouragement: 'Great! Now you try. Write SUN.',
      media: ObjectLessonMedia(
        imageAsset: 'assets/object_lessons/images/sun_crop.jpeg',
        tracingVideoAsset: 'assets/object_lessons/videos/sun_trace.mp4',
      ),
    ),
    ObjectLessonItem(
      word: 'MOM',
      icon: Icons.face_3_rounded,
      hotspot: Rect.fromLTWH(0.18, 0.46, 0.27, 0.16),
      color: AppTheme.blue,
      encouragement: 'Write MOM with round curves and straight lines.',
      media: ObjectLessonMedia(
        imageAsset: 'assets/object_lessons/images/mom_crop.jpeg',
        tracingVideoAsset: 'assets/object_lessons/videos/mom_trace.mp4',
      ),
    ),
    ObjectLessonItem(
      word: 'BOY',
      icon: Icons.face_rounded,
      hotspot: Rect.fromLTWH(0.54, 0.47, 0.22, 0.15),
      color: AppTheme.coral,
      encouragement: 'Write BOY slowly and steady.',
      media: ObjectLessonMedia(
        imageAsset: 'assets/object_lessons/images/boy_crop.jpeg',
        tracingVideoAsset: 'assets/object_lessons/videos/boy_trace.mp4',
      ),
    ),
    ObjectLessonItem(
      word: 'DOG',
      icon: Icons.pets_rounded,
      hotspot: Rect.fromLTWH(0.70, 0.61, 0.24, 0.14),
      color: AppTheme.teal,
      encouragement: 'Write DOG slowly and steady.',
      media: ObjectLessonMedia(
        imageAsset: 'assets/object_lessons/images/dog_crop.jpeg',
        tracingVideoAsset: 'assets/object_lessons/videos/dog_trace.mp4',
      ),
    ),
    ObjectLessonItem(
      word: 'BOX',
      icon: Icons.inventory_2_rounded,
      hotspot: Rect.fromLTWH(0.33, 0.77, 0.19, 0.10),
      color: AppTheme.gold,
      encouragement: 'Write BOX with careful straight lines.',
      media: ObjectLessonMedia(
        imageAsset: 'assets/object_lessons/images/box_crop.jpeg',
        tracingVideoAsset: 'assets/object_lessons/videos/box_trace.mp4',
      ),
    ),
    ObjectLessonItem(
      word: 'POT',
      icon: Icons.local_florist_rounded,
      hotspot: Rect.fromLTWH(0.05, 0.74, 0.30, 0.16),
      color: AppTheme.coral,
      encouragement: 'Write POT with one round letter and two tall letters.',
      media: ObjectLessonMedia(
        imageAsset: 'assets/object_lessons/images/pot_crop.jpeg',
        tracingVideoAsset: 'assets/object_lessons/videos/pot_trace.mp4',
      ),
    ),
    ObjectLessonItem(
      word: 'CAT',
      icon: Icons.pets_rounded,
      hotspot: Rect.fromLTWH(0.66, 0.76, 0.25, 0.12),
      color: AppTheme.blue,
      encouragement: 'Write CAT slowly and steady.',
      media: ObjectLessonMedia(
        imageAsset: 'assets/object_lessons/images/cat_crop.jpeg',
        tracingVideoAsset: 'assets/object_lessons/videos/cat_trace.mp4',
      ),
    ),
    ObjectLessonItem(
      word: 'BUG',
      icon: Icons.bug_report_rounded,
      hotspot: Rect.fromLTWH(0.66, 0.87, 0.23, 0.09),
      color: AppTheme.mint,
      encouragement: 'Write BUG with strong straight lines and curves.',
      media: ObjectLessonMedia(
        imageAsset: 'assets/object_lessons/images/bug_crop.jpeg',
        tracingVideoAsset: 'assets/object_lessons/videos/bug_trace.mp4',
      ),
    ),
  ];

  ObjectWritingStage stage = ObjectWritingStage.choose;
  int currentIndex = 0;
  bool traceComplete = false;
  int traceResetCount = 0;
  final Set<String> completedWords = <String>{};

  ObjectLessonItem? get _currentItemOrNull =>
      stage == ObjectWritingStage.choose ? null : _items[currentIndex];

  void _selectItem(ObjectLessonItem item) {
    final index = _items.indexOf(item);
    if (index == -1) return;
    setState(() {
      currentIndex = index;
      stage = ObjectWritingStage.observe;
      traceComplete = false;
      traceResetCount = 0;
    });
  }

  void _goToTrace() {
    setState(() {
      stage = ObjectWritingStage.trace;
      traceComplete = false;
      traceResetCount = 0;
    });
  }

  void _watchAgain() {
    setState(() {
      stage = ObjectWritingStage.observe;
      traceComplete = false;
    });
  }

  void _handleDone() {
    final item = _currentItemOrNull;
    if (item == null) return;
    if (!traceComplete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trace the full word first.')),
      );
      return;
    }
    setState(() {
      completedWords.add(item.word);
      stage = ObjectWritingStage.celebrate;
    });
  }

  void _resetToChoose() {
    setState(() {
      stage = ObjectWritingStage.choose;
      traceComplete = false;
    });
  }

  void _goToNextWord() {
    final nextIndex = (currentIndex + 1) % _items.length;
    setState(() {
      currentIndex = nextIndex;
      stage = ObjectWritingStage.observe;
      traceComplete = false;
      traceResetCount = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = _currentItemOrNull;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lesson: Objects'),
        backgroundColor: AppTheme.cream,
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedHomeBackdrop()),
          SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: switch (stage) {
                ObjectWritingStage.choose => _buildChooseStage(),
                ObjectWritingStage.observe =>
                  _buildObserveStage(context, item!),
                ObjectWritingStage.trace => _buildTraceStage(context, item!),
                ObjectWritingStage.celebrate =>
                  _buildCelebrateStage(context, item!),
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChooseStage() {
    return ListView(
      key: const ValueKey('object-stage-choose'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        const _ObjectLessonProgressIndicator(
          currentStep: 0,
          label: 'Choose an object',
        ),
        const SizedBox(height: 18),
        _ObjectScene(
          items: _items,
          selected: _currentItemOrNull,
          completed: completedWords,
          onSelect: _selectItem,
        ),
        const SizedBox(height: 22),
        const _LumioHint(
          text: 'Look at the picture. Tap on an object you want to learn.',
        ),
        if (completedWords.isNotEmpty) ...[
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Completed words',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final word in completedWords)
                        Chip(
                          avatar: const Icon(Icons.check_rounded,
                              color: Colors.white),
                          label: Text(word,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white)),
                          backgroundColor: AppTheme.teal,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildObserveStage(BuildContext context, ObjectLessonItem item) {
    return ListView(
      key: const ValueKey('object-stage-observe'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        const _ObjectLessonProgressIndicator(
          currentStep: 1,
          label: 'See the word & watch tracing',
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                _ObjectLessonImage(item: item),
                const SizedBox(height: 16),
                Text(
                  item.word,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TracingVideoSlot(item: item),
                const SizedBox(height: 14),
                Text(
                  'Let\'s write it! Watch carefully.',
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _goToTrace,
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('I\'m ready to write'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        TextButton.icon(
          onPressed: _resetToChoose,
          icon: const Icon(Icons.arrow_back_rounded),
          label: const Text('Choose another object'),
        ),
      ],
    );
  }

  Widget _buildTraceStage(BuildContext context, ObjectLessonItem item) {
    return ListView(
      key: const ValueKey('object-stage-trace'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        const _ObjectLessonProgressIndicator(
          currentStep: 2,
          label: 'Write on canvas',
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  item.encouragement,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _ObjectWordTracingGame(
                  key: ValueKey(
                      'object-word-trace-${item.word}-$traceResetCount'),
                  word: item.word,
                  complete: traceComplete,
                  onFinished: () {
                    if (!traceComplete) {
                      setState(() => traceComplete = true);
                    }
                  },
                  onClear: () {
                    setState(() {
                      traceComplete = false;
                      traceResetCount += 1;
                    });
                  },
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  key: const ValueKey('object-trace-done'),
                  onPressed: _handleDone,
                  icon: const Icon(Icons.check_circle_rounded),
                  label: const Text('Done'),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: _watchAgain,
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Watch again'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCelebrateStage(BuildContext context, ObjectLessonItem item) {
    return Center(
      key: const ValueKey('object-stage-celebrate'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LumioMascot(
                  size: 120,
                  variant: LumioVariant.celebrate,
                ),
                const SizedBox(height: 16),
                Text(
                  'Awesome!',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'You wrote ${item.word}!',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  key: const ValueKey('object-next-word'),
                  onPressed: _goToNextWord,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Next word'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _resetToChoose,
                  icon: const Icon(Icons.map_rounded),
                  label: const Text('Choose another object'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ObjectLessonImage extends StatelessWidget {
  const _ObjectLessonImage({required this.item});

  final ObjectLessonItem item;

  @override
  Widget build(BuildContext context) {
    final asset = item.media.imageAsset;
    return Container(
      height: 160,
      width: 190,
      decoration: BoxDecoration(
        color: item.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.ink, width: 3),
      ),
      clipBehavior: Clip.antiAlias,
      child: asset == null
          ? Icon(item.icon, size: 72, color: item.color)
          : Image.asset(
              asset,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              semanticLabel: item.word,
            ),
    );
  }
}

class _ObjectScene extends StatelessWidget {
  const _ObjectScene({
    required this.items,
    required this.selected,
    required this.completed,
    required this.onSelect,
  });

  final List<ObjectLessonItem> items;
  final ObjectLessonItem? selected;
  final Set<String> completed;
  final ValueChanged<ObjectLessonItem> onSelect;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AspectRatio(
          aspectRatio: 714 / 1280,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    _ObjectWritingLessonScreenState._sceneImageAsset,
                    fit: BoxFit.cover,
                  ),
                  for (final item in items)
                    _ObjectImageHotspot(
                      item: item,
                      size: constraints.biggest,
                      selected: selected?.word == item.word,
                      completed: completed.contains(item.word),
                      onTap: () => onSelect(item),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ObjectImageHotspot extends StatelessWidget {
  const _ObjectImageHotspot({
    required this.item,
    required this.size,
    required this.selected,
    required this.completed,
    required this.onTap,
  });

  final ObjectLessonItem item;
  final Size size;
  final bool selected;
  final bool completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rect = Rect.fromLTWH(
      item.hotspot.left * size.width,
      item.hotspot.top * size.height,
      item.hotspot.width * size.width,
      item.hotspot.height * size.height,
    );

    return Positioned.fromRect(
      rect: rect,
      child: Semantics(
        button: true,
        label: 'Learn ${item.word}',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: ValueKey('object-marker-${item.word}'),
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.16)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected
                      ? AppTheme.teal
                      : completed
                          ? AppTheme.mint
                          : Colors.transparent,
                  width: selected || completed ? 3 : 0,
                ),
              ),
              child: completed
                  ? Align(
                      alignment: Alignment.topRight,
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: AppTheme.teal,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}

class _ObjectLessonProgressIndicator extends StatelessWidget {
  const _ObjectLessonProgressIndicator({
    required this.currentStep,
    required this.label,
  });

  final int currentStep;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Row(
          children: [
            for (var i = 0; i < 3; i++)
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  margin: EdgeInsets.only(left: i == 0 ? 0 : 6),
                  height: 8,
                  decoration: BoxDecoration(
                    color:
                        i <= currentStep ? AppTheme.teal : AppTheme.purpleWash,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _LumioHint extends StatelessWidget {
  const _LumioHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LumioMascot(size: 92, variant: LumioVariant.happy),
        const SizedBox(width: 12),
        Expanded(child: _SpeechBubble(text: text)),
      ],
    );
  }
}

class _TracingVideoSlot extends StatelessWidget {
  const _TracingVideoSlot({required this.item});

  final ObjectLessonItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('object-tracing-video-${item.word}'),
      height: 220,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.ink, width: 3),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(19),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: item.color,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.ink, width: 3),
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Watch ${item.word}',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                if (item.media.tracingVideoAsset != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Tracing video',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ObjectWordTracingGame extends StatelessWidget {
  const _ObjectWordTracingGame({
    required this.word,
    required this.complete,
    required this.onFinished,
    required this.onClear,
    super.key,
  });

  final String word;
  final bool complete;
  final VoidCallback onFinished;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: ValueKey('guided-word-trace-$word'),
          height: 250,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppTheme.ink, width: 3),
          ),
          child: TracingWordGame(
            showAnchor: true,
            loadingIndictor: const Center(child: CircularProgressIndicator()),
            words: [
              TraceWordModel(
                word: word,
                traceShapeOptions: TraceShapeOptions(
                  dottedColor: AppTheme.ink.withValues(alpha: 0.22),
                  indexColor: AppTheme.purpleDark,
                  innerPaintColor: AppTheme.teal,
                  outerPaintColor: AppTheme.ink.withValues(alpha: 0.06),
                ),
              ),
            ],
            onGameFinished: (_) async => onFinished(),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: complete
                ? AppTheme.mint.withValues(alpha: 0.28)
                : AppTheme.purpleSoft,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: complete ? AppTheme.teal : AppTheme.blue,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Icon(
                complete ? Icons.check_circle_rounded : Icons.touch_app_rounded,
                color: complete ? AppTheme.teal : AppTheme.blue,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  complete
                      ? 'Word traced. Tap Done.'
                      : 'Follow the dots in order.',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: OutlinedButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.cleaning_services_rounded),
            label: const Text('Clear'),
          ),
        ),
      ],
    );
  }
}

class ResponsiveAppFrame extends StatelessWidget {
  const ResponsiveAppFrame({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width <= 540) return child;
    const appWidth = 430.0;
    return ColoredBox(
      color: const Color(0xFFE9F6F7),
      child: Center(
        child: Container(
          width: appWidth,
          height: media.size.height,
          decoration: BoxDecoration(
            color: AppTheme.cream,
            boxShadow: [
              BoxShadow(
                color: AppTheme.ink.withValues(alpha: 0.18),
                blurRadius: 36,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: MediaQuery(
            data: media.copyWith(
              size: Size(appWidth, media.size.height),
              padding: media.padding.copyWith(left: 0, right: 0),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class AppTheme {
  static const ink = Color(0xFF1E1030);
  static const deepInk = Color(0xFF26215C);
  static const teal = Color(0xFF8A12BE);
  static const coral = Color(0xFFEF7D4F);
  static const gold = Color(0xFFFAC775);
  static const mint = Color(0xFF5DCAA5);
  static const cream = Color(0xFFFAFAFA);
  static const blue = Color(0xFF534AB7);
  static const purpleDark = Color(0xFF6408A0);
  static const lavender = Color(0xFFC5AEF0);
  static const lavenderBorder = Color(0xFFC8BDE0);
  static const purpleSoft = Color(0xFFEEEDFE);
  static const purpleWash = Color(0xFFEDE0FA);
  static const goldWash = Color(0xFFFFF0B3);
  static const textMuted = Color(0xFF9F8CC0);

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: teal,
        brightness: Brightness.light,
        primary: teal,
        secondary: blue,
        tertiary: gold,
        surface: cream,
        onSurface: ink,
      ),
      scaffoldBackgroundColor: cream,
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        headlineLarge:
            TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: ink),
        headlineMedium:
            TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: ink),
        titleLarge:
            TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: ink),
        titleMedium:
            TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: ink),
        bodyLarge:
            TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: ink),
        bodyMedium:
            TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: ink),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(56, 56),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          backgroundColor: teal,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(56, 56),
          side: const BorderSide(color: lavenderBorder, width: 2),
          foregroundColor: deepInk,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: lavenderBorder, width: 1.4),
        ),
      ),
    );
  }
}

class AppState extends ChangeNotifier {
  static const _pathKey = 'selected_path';
  static const _pointsKey = 'points';
  static const _streakKey = 'streak';
  static const _completedKey = 'completed_lessons';
  static const _scoresKey = 'lesson_scores';
  static const _bestCorrectKey = 'lesson_best_correct';
  static const _learnerNameKey = 'learner_name';
  static const _parentNameKey = 'parent_name';
  static const _parentRelationKey = 'parent_relation';
  static const _dailyGoalKey = 'daily_goal';
  static const _dailyStreakKey = 'daily_streak';
  static const _bestDailyStreakKey = 'best_daily_streak';
  static const _lastPracticeDayKey = 'last_practice_day';
  static const _lessonsTodayKey = 'lessons_today';
  static const _placementCompleteKey = 'placement_complete';
  static const _placementStageKey = 'placement_stage';
  static const _placementScoresKey = 'placement_scores';

  bool loaded = false;
  LearningPath selectedPath = LearningPath.core;
  bool placementComplete = false;
  PlacementStage placementStage = PlacementStage.buildingBlocks;
  final Map<String, int> placementScores = <String, int>{};
  String learnerName = 'Avi';
  String parentName = 'Parent';
  String parentRelation = 'Caregiver';
  int dailyGoal = 2;
  int dailyStreak = 0;
  int bestDailyStreak = 0;
  int lessonsToday = 0;
  String? lastPracticeDay;
  int points = 0;
  int streak = 0;
  final Set<String> completedLessonIds = <String>{};
  final Map<String, int> lessonScores = <String, int>{};
  final Map<String, int> lessonBestCorrect = <String, int>{};

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPath = prefs.getString(_pathKey);
    selectedPath = savedPath == LearningPath.adult.name
        ? LearningPath.adult
        : LearningPath.core;
    placementComplete = prefs.getBool(_placementCompleteKey) ?? false;
    placementStage = _decodePlacementStage(prefs.getString(_placementStageKey));
    placementScores
      ..clear()
      ..addAll(_decodeIntMap(prefs.getString(_placementScoresKey)));
    learnerName = prefs.getString(_learnerNameKey) ?? learnerName;
    parentName = prefs.getString(_parentNameKey) ?? parentName;
    parentRelation = prefs.getString(_parentRelationKey) ?? parentRelation;
    dailyGoal = prefs.getInt(_dailyGoalKey) ?? dailyGoal;
    dailyStreak = prefs.getInt(_dailyStreakKey) ?? dailyStreak;
    bestDailyStreak = prefs.getInt(_bestDailyStreakKey) ?? bestDailyStreak;
    lastPracticeDay = prefs.getString(_lastPracticeDayKey);
    lessonsToday = prefs.getInt(_lessonsTodayKey) ?? lessonsToday;
    _rollTodayIfNeeded();
    points = prefs.getInt(_pointsKey) ?? 0;
    streak = prefs.getInt(_streakKey) ?? 0;
    completedLessonIds
      ..clear()
      ..addAll(prefs.getStringList(_completedKey) ?? const <String>[]);
    lessonScores
      ..clear()
      ..addAll(_decodeIntMap(prefs.getString(_scoresKey)));
    lessonBestCorrect
      ..clear()
      ..addAll(_decodeIntMap(prefs.getString(_bestCorrectKey)));
    loaded = true;
    notifyListeners();
  }

  Future<void> saveParentProfile({
    required String learner,
    required String parent,
    required String relation,
    required int goal,
  }) async {
    learnerName = learner.trim().isEmpty ? 'Learner' : learner.trim();
    parentName = parent.trim().isEmpty ? 'Parent' : parent.trim();
    parentRelation = relation.trim().isEmpty ? 'Caregiver' : relation.trim();
    dailyGoal = goal.clamp(1, 8);
    notifyListeners();
    await _persist();
  }

  Future<void> setPath(LearningPath path) async {
    selectedPath = path;
    notifyListeners();
    await _persist();
  }

  Future<void> completePlacement(PlacementResult result) async {
    placementComplete = true;
    placementStage = result.stage;
    placementScores
      ..clear()
      ..addAll(result.skillScores);
    selectedPath = LearningPath.core;
    notifyListeners();
    await _persist();
  }

  Future<void> retakePlacement() async {
    placementComplete = false;
    notifyListeners();
    await _persist();
  }

  bool isLessonUnlocked(Lesson lesson) {
    final lessons = LessonCatalog.lessonsForPath(lesson.path);
    final index = lessons.indexWhere((item) => item.id == lesson.id);
    if (index <= 0) return true;
    if (completedLessonIds.contains(lesson.id)) return true;
    final startIndex = _placementStartIndex(lesson.path);
    if (index <= startIndex) return true;
    return completedLessonIds.contains(lessons[index - 1].id);
  }

  Lesson? nextLessonAfter(Lesson lesson) {
    final lessons = LessonCatalog.lessonsForPath(lesson.path);
    final index = lessons.indexWhere((item) => item.id == lesson.id);
    if (index == -1 || index + 1 >= lessons.length) return null;
    return lessons[index + 1];
  }

  int progressForPath(LearningPath path) {
    final lessons = LessonCatalog.lessonsForPath(path);
    if (lessons.isEmpty) return 0;
    final done = lessons
        .where((lesson) => completedLessonIds.contains(lesson.id))
        .length;
    return ((done / lessons.length) * 100).round();
  }

  int completedCountForPath(LearningPath path) {
    return LessonCatalog.lessonsForPath(path)
        .where((lesson) => completedLessonIds.contains(lesson.id))
        .length;
  }

  Future<LessonResult> completeLesson({
    required Lesson lesson,
    required int correctAnswers,
    required int totalQuestions,
  }) async {
    final accuracy = ((correctAnswers / totalQuestions) * 100).round();
    final passed = accuracy >= 80;
    final previousBest = lessonBestCorrect[lesson.id] ?? 0;
    final extraCorrect = math.max(0, correctAnswers - previousBest);
    final pointsEarned = extraCorrect * 10;

    points += pointsEarned;
    lessonBestCorrect[lesson.id] = math.max(previousBest, correctAnswers);
    lessonScores[lesson.id] = math.max(lessonScores[lesson.id] ?? 0, accuracy);
    if (passed) {
      completedLessonIds.add(lesson.id);
      streak += 1;
      _markPracticeDay();
    } else {
      streak = 0;
    }
    notifyListeners();
    await _persist();
    return LessonResult(
      accuracy: accuracy,
      passed: passed,
      pointsEarned: pointsEarned,
      nextLesson: passed ? nextLessonAfter(lesson) : null,
    );
  }

  Future<void> resetProgress() async {
    points = 0;
    streak = 0;
    dailyStreak = 0;
    bestDailyStreak = 0;
    lessonsToday = 0;
    lastPracticeDay = null;
    completedLessonIds.clear();
    lessonScores.clear();
    lessonBestCorrect.clear();
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pathKey, selectedPath.name);
    await prefs.setBool(_placementCompleteKey, placementComplete);
    await prefs.setString(_placementStageKey, placementStage.name);
    await prefs.setString(_placementScoresKey, jsonEncode(placementScores));
    await prefs.setString(_learnerNameKey, learnerName);
    await prefs.setString(_parentNameKey, parentName);
    await prefs.setString(_parentRelationKey, parentRelation);
    await prefs.setInt(_dailyGoalKey, dailyGoal);
    await prefs.setInt(_dailyStreakKey, dailyStreak);
    await prefs.setInt(_bestDailyStreakKey, bestDailyStreak);
    await prefs.setInt(_lessonsTodayKey, lessonsToday);
    if (lastPracticeDay == null) {
      await prefs.remove(_lastPracticeDayKey);
    } else {
      await prefs.setString(_lastPracticeDayKey, lastPracticeDay!);
    }
    await prefs.setInt(_pointsKey, points);
    await prefs.setInt(_streakKey, streak);
    await prefs.setStringList(
        _completedKey, completedLessonIds.toList()..sort());
    await prefs.setString(_scoresKey, jsonEncode(lessonScores));
    await prefs.setString(_bestCorrectKey, jsonEncode(lessonBestCorrect));
  }

  static Map<String, int> _decodeIntMap(String? source) {
    if (source == null || source.isEmpty) return <String, int>{};
    final decoded = jsonDecode(source) as Map<String, dynamic>;
    return decoded.map((key, value) => MapEntry(key, value as int));
  }

  int _placementStartIndex(LearningPath path) {
    if (path == LearningPath.adult || !placementComplete) return 0;
    final lessons = LessonCatalog.lessonsForPath(path);
    final targetId = switch (placementStage) {
      PlacementStage.buildingBlocks => 'core-building-1-lesson-1',
      PlacementStage.vocabulary => 'core-building-2-lesson-1',
      PlacementStage.grammar => 'core-beginner-1-lesson-1',
      PlacementStage.sentences => 'core-beginner-2-lesson-1',
    };
    final index = lessons.indexWhere((lesson) => lesson.id == targetId);
    return math.max(0, index);
  }

  Lesson recommendedLesson() {
    final lessons = LessonCatalog.lessonsForPath(LearningPath.core);
    final index = _placementStartIndex(LearningPath.core);
    return lessons[math.min(index, lessons.length - 1)];
  }

  static PlacementStage _decodePlacementStage(String? value) {
    return PlacementStage.values.firstWhere(
      (stage) => stage.name == value,
      orElse: () => PlacementStage.buildingBlocks,
    );
  }

  void _rollTodayIfNeeded() {
    final today = _dayStamp(DateTime.now());
    if (lastPracticeDay != today) {
      lessonsToday = 0;
    }
  }

  void _markPracticeDay() {
    final now = DateTime.now();
    final today = _dayStamp(now);
    final yesterday = _dayStamp(now.subtract(const Duration(days: 1)));
    if (lastPracticeDay == today) {
      lessonsToday += 1;
    } else {
      dailyStreak = lastPracticeDay == yesterday ? dailyStreak + 1 : 1;
      lessonsToday = 1;
      lastPracticeDay = today;
    }
    bestDailyStreak = math.max(bestDailyStreak, dailyStreak);
  }

  static String _dayStamp(DateTime value) {
    final local = value.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }
}

class LessonResult {
  const LessonResult({
    required this.accuracy,
    required this.passed,
    required this.pointsEarned,
    required this.nextLesson,
  });

  final int accuracy;
  final bool passed;
  final int pointsEarned;
  final Lesson? nextLesson;
}

class PlacementResult {
  const PlacementResult({
    required this.stage,
    required this.skillScores,
  });

  final PlacementStage stage;
  final Map<String, int> skillScores;
}

enum PlacementQuestionType { age, level, spell, arrange, errors }

class PlacementQuestion {
  const PlacementQuestion({
    required this.id,
    required this.skill,
    required this.type,
    required this.title,
    required this.prompt,
    required this.icon,
    required this.options,
    required this.correctAnswer,
    this.prefilled = const <String>[],
  });

  final String id;
  final String skill;
  final PlacementQuestionType type;
  final String title;
  final String prompt;
  final IconData icon;
  final List<String> options;
  final String correctAnswer;
  final List<String> prefilled;
}

class PlacementCheck {
  static const questions = <PlacementQuestion>[
    PlacementQuestion(
      id: 'age-group',
      skill: 'profile',
      type: PlacementQuestionType.age,
      title: 'What is your age?',
      prompt: 'Helps us personalise your path',
      icon: Icons.cake_rounded,
      options: <String>[
        '3 - 5 years',
        '5 - 8 years',
        '8 - 12 years',
        '12 - 18 years',
        'Above 18',
      ],
      correctAnswer: '',
    ),
    PlacementQuestion(
      id: 'english-level',
      skill: 'vocabulary',
      type: PlacementQuestionType.level,
      title: 'How much English do you know?',
      prompt: 'Pick what best describes you',
      icon: Icons.menu_book_rounded,
      options: <String>[
        'New to English',
        'I am a Beginner',
        'Intermediate',
        'Advanced level',
      ],
      correctAnswer: '',
    ),
    PlacementQuestion(
      id: 'spell-umbrella',
      skill: 'letters',
      type: PlacementQuestionType.spell,
      title: 'What is this?',
      prompt: 'Tap letters to complete the word',
      icon: Icons.umbrella_rounded,
      options: <String>['R', 'E', 'L', 'L', 'A'],
      prefilled: <String>['U', 'M', 'B'],
      correctAnswer: 'umbrella',
    ),
    PlacementQuestion(
      id: 'sentence-order',
      skill: 'sentences',
      type: PlacementQuestionType.arrange,
      title: 'Put the words in the right order',
      prompt: 'Tap a word to place it',
      icon: Icons.view_column_rounded,
      options: <String>['every', 'school', 'day', 'to', 'She', 'goes'],
      correctAnswer: 'She goes to school every day',
    ),
    PlacementQuestion(
      id: 'error-fix',
      skill: 'grammar',
      type: PlacementQuestionType.errors,
      title: 'Find the errors',
      prompt: 'Tap the words that need fixing',
      icon: Icons.search_rounded,
      options: <String>[
        'childrens',
        'runned',
        'quick',
        'was',
        'happily',
        'were',
        'sunnily',
      ],
      correctAnswer: 'childrens|happily|quick|runned|sunnily|was|were',
    ),
  ];

  static const skillTotals = <String, int>{
    'letters': 1,
    'vocabulary': 2,
    'grammar': 1,
    'sentences': 1,
  };

  static PlacementResult score(Map<String, String> answers) {
    final scores = <String, int>{
      'letters': 0,
      'vocabulary': 0,
      'grammar': 0,
      'sentences': 0,
    };

    final level = answers['english-level'];
    if (level == 'Advanced level') {
      scores['vocabulary'] = 1;
      scores['grammar'] = 1;
      scores['sentences'] = 1;
    } else if (level == 'Intermediate') {
      scores['vocabulary'] = 1;
      scores['sentences'] = 1;
    } else if (level == 'I am a Beginner') {
      scores['vocabulary'] = 1;
    }

    if (_normalize(answers['spell-umbrella'] ?? '') == 'umbrella') {
      scores['letters'] = 1;
      scores['vocabulary'] = math.min(2, (scores['vocabulary'] ?? 0) + 1);
    }
    if (_normalize(answers['sentence-order'] ?? '') ==
        _normalize('She goes to school every day')) {
      scores['sentences'] = 1;
    }
    if ((answers['error-fix'] ?? '') ==
        'childrens|happily|quick|runned|sunnily|was|were') {
      scores['grammar'] = 1;
    }

    final stage = _stageFromScores(scores);
    return PlacementResult(stage: stage, skillScores: scores);
  }

  static PlacementStage _stageFromScores(Map<String, int> scores) {
    if ((scores['letters'] ?? 0) < 1) return PlacementStage.buildingBlocks;
    if ((scores['vocabulary'] ?? 0) < 2) return PlacementStage.vocabulary;
    if ((scores['grammar'] ?? 0) < 1) return PlacementStage.grammar;
    if ((scores['sentences'] ?? 0) < 1) return PlacementStage.sentences;
    return PlacementStage.sentences;
  }

  static String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z ]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}

class PlacementScreen extends StatefulWidget {
  const PlacementScreen({required this.state, super.key});

  final AppState state;

  @override
  State<PlacementScreen> createState() => _PlacementScreenState();
}

class _PlacementScreenState extends State<PlacementScreen> {
  bool introVisible = true;
  int index = 0;
  Timer? introTimer;
  final Map<String, String> answers = <String, String>{};
  final List<String> spellLetters = <String>[];
  final List<String> sentenceWords = <String>[];
  final Set<String> errorWords = <String>{};
  PlacementResult? result;

  @override
  void initState() {
    super.initState();
    introTimer = Timer(const Duration(seconds: 5), () {
      if (mounted && introVisible) setState(() => introVisible = false);
    });
  }

  @override
  void dispose() {
    introTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.state.loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (result != null) return _buildResult(context, result!);
    if (introVisible) {
      return _PlacementIntroScreen(
        onStart: () => setState(() => introVisible = false),
        onSkip: _skipAll,
      );
    }

    final question = PlacementCheck.questions[index];
    return Scaffold(
      body: _PlacementScaffold(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              _AssessmentProgress(
                current: index + 1,
                total: PlacementCheck.questions.length,
              ),
              const SizedBox(height: 18),
              _PlacementQuestionCard(
                question: question,
                index: index,
                answer: answers[question.id],
                spellLetters: spellLetters,
                sentenceWords: sentenceWords,
                errorWords: errorWords,
                onOption: (value) => setState(() {
                  answers[question.id] = value;
                }),
                onSpellLetter: _addSpellLetter,
                onRemoveSpellLetter: (letterIndex) => setState(() {
                  spellLetters.removeAt(letterIndex);
                }),
                onSentenceWord: _addSentenceWord,
                onRemoveSentenceWord: (wordIndex) => setState(() {
                  sentenceWords.removeAt(wordIndex);
                }),
                onErrorWord: (word) => setState(() {
                  if (!errorWords.add(word)) errorWords.remove(word);
                }),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _skipQuestion,
                      icon: const Icon(Icons.skip_next_rounded),
                      label: const Text('Skip'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _currentAnswered() ? _next : null,
                      icon: Icon(index + 1 == PlacementCheck.questions.length
                          ? Icons.auto_awesome_rounded
                          : Icons.arrow_forward_rounded),
                      label: Text(index + 1 == PlacementCheck.questions.length
                          ? 'Show path'
                          : 'Next'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _skipAll,
                child: const Text('Skip assessment'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResult(BuildContext context, PlacementResult result) {
    final stage = result.stage;
    return Scaffold(
      body: _PlacementScaffold(
        goldWash: true,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
            children: [
              const Center(
                child: LumioMascot(
                  size: 132,
                  variant: LumioVariant.celebrate,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Amazing work',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .headlineLarge
                    ?.copyWith(color: AppTheme.teal),
              ),
              const SizedBox(height: 8),
              Text(
                'Based on your answers, you will start at',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: AppTheme.textMuted),
              ),
              const SizedBox(height: 18),
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppTheme.teal, AppTheme.purpleDark],
                    ),
                  ),
                  child: Icon(stage.icon, size: 52, color: Colors.white),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.purpleSoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.lavender, width: 1.6),
                  ),
                  child: Text(
                    stage.label,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(color: AppTheme.blue),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                stage.shortHint,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 22),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      for (final entry in PlacementCheck.skillTotals.entries)
                        _PlacementScoreRow(
                          label: _skillLabel(entry.key),
                          score: result.skillScores[entry.key] ?? 0,
                          total: entry.value,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => widget.state.completePlacement(result),
                icon: const Icon(Icons.map_rounded),
                label: const Text('Start learning'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  this.result = null;
                  introVisible = true;
                  index = 0;
                  answers.clear();
                  spellLetters.clear();
                  sentenceWords.clear();
                  errorWords.clear();
                }),
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Try check again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addSpellLetter(String value) {
    if (_usedCount(spellLetters, value) >= _bankCount(_spellBank, value)) {
      return;
    }
    if (spellLetters.length >= 5) return;
    setState(() => spellLetters.add(value));
  }

  void _addSentenceWord(String value) {
    if (_usedCount(sentenceWords, value) >=
        _bankCount(PlacementCheck.questions[3].options, value)) {
      return;
    }
    if (sentenceWords.length >= 6) return;
    setState(() => sentenceWords.add(value));
  }

  bool _currentAnswered() {
    final question = PlacementCheck.questions[index];
    return switch (question.type) {
      PlacementQuestionType.age ||
      PlacementQuestionType.level =>
        answers.containsKey(question.id),
      PlacementQuestionType.spell => spellLetters.length == 5,
      PlacementQuestionType.arrange => sentenceWords.length == 6,
      PlacementQuestionType.errors => errorWords.isNotEmpty,
    };
  }

  void _next() {
    _syncCurrentAnswer();
    if (index + 1 == PlacementCheck.questions.length) {
      setState(() => result = PlacementCheck.score(answers));
    } else {
      setState(() => index += 1);
    }
  }

  void _skipQuestion() {
    final question = PlacementCheck.questions[index];
    answers.remove(question.id);
    _clearCurrentInteraction(question.type);
    if (index + 1 == PlacementCheck.questions.length) {
      setState(() => result = PlacementCheck.score(answers));
    } else {
      setState(() => index += 1);
    }
  }

  void _skipAll() {
    widget.state.completePlacement(
      const PlacementResult(
        stage: PlacementStage.buildingBlocks,
        skillScores: <String, int>{
          'letters': 0,
          'vocabulary': 0,
          'grammar': 0,
          'sentences': 0,
        },
      ),
    );
  }

  void _syncCurrentAnswer() {
    final question = PlacementCheck.questions[index];
    switch (question.type) {
      case PlacementQuestionType.spell:
        answers[question.id] =
            '${question.prefilled.join()}${spellLetters.join()}';
        break;
      case PlacementQuestionType.arrange:
        answers[question.id] = sentenceWords.join(' ');
        break;
      case PlacementQuestionType.errors:
        answers[question.id] = (errorWords.toList()..sort()).join('|');
        break;
      case PlacementQuestionType.age:
      case PlacementQuestionType.level:
        break;
    }
  }

  void _clearCurrentInteraction(PlacementQuestionType type) {
    switch (type) {
      case PlacementQuestionType.spell:
        spellLetters.clear();
        break;
      case PlacementQuestionType.arrange:
        sentenceWords.clear();
        break;
      case PlacementQuestionType.errors:
        errorWords.clear();
        break;
      case PlacementQuestionType.age:
      case PlacementQuestionType.level:
        break;
    }
  }

  String _skillLabel(String skill) {
    return switch (skill) {
      'letters' => 'Letters',
      'vocabulary' => 'Vocabulary',
      'grammar' => 'Grammar',
      'sentences' => 'Sentences',
      _ => skill,
    };
  }

  static const _spellBank = <String>['R', 'E', 'L', 'L', 'A'];

  int _usedCount(List<String> values, String value) {
    return values.where((item) => item == value).length;
  }

  int _bankCount(List<String> values, String value) {
    return values.where((item) => item == value).length;
  }
}

class _PlacementScaffold extends StatelessWidget {
  const _PlacementScaffold({
    required this.child,
    this.goldWash = false,
  });

  final Widget child;
  final bool goldWash;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppTheme.cream,
              gradient: RadialGradient(
                center: const Alignment(0, -1.08),
                radius: 0.82,
                colors: [
                  goldWash ? AppTheme.goldWash : AppTheme.purpleWash,
                  AppTheme.cream,
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _PlacementIntroScreen extends StatelessWidget {
  const _PlacementIntroScreen({
    required this.onStart,
    required this.onSkip,
  });

  final VoidCallback onStart;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _PlacementScaffold(
        goldWash: true,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
            children: [
              const Center(
                child: LumioMascot(
                  size: 152,
                  variant: LumioVariant.happy,
                ),
              ),
              const SizedBox(height: 10),
              const _SpeechBubble(
                text: "Hi! I'm Lumio.\nLet's find your starting level.",
              ),
              const SizedBox(height: 18),
              Text(
                'Coming up: 5 quick questions',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.teal,
                      letterSpacing: 0.4,
                    ),
              ),
              const SizedBox(height: 12),
              const _PreviewTaskRow(
                icon: Icons.cake_rounded,
                label: 'Your age group',
                color: AppTheme.blue,
              ),
              const _PreviewTaskRow(
                icon: Icons.menu_book_rounded,
                label: 'Your English level',
                color: Color(0xFF3B6D11),
              ),
              const _PreviewTaskRow(
                icon: Icons.umbrella_rounded,
                label: 'Spell a word',
                color: Color(0xFF633806),
              ),
              const _PreviewTaskRow(
                icon: Icons.view_column_rounded,
                label: 'Arrange a sentence',
                color: Color(0xFF0F6E56),
              ),
              const _PreviewTaskRow(
                icon: Icons.search_rounded,
                label: 'Find errors',
                color: Color(0xFF72243E),
              ),
              const SizedBox(height: 22),
              const _AssessmentTimerBar(),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onStart,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Start check'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: onSkip,
                icon: const Icon(Icons.skip_next_rounded),
                label: const Text('Skip assessment'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlacementQuestionCard extends StatelessWidget {
  const _PlacementQuestionCard({
    required this.question,
    required this.index,
    required this.answer,
    required this.spellLetters,
    required this.sentenceWords,
    required this.errorWords,
    required this.onOption,
    required this.onSpellLetter,
    required this.onRemoveSpellLetter,
    required this.onSentenceWord,
    required this.onRemoveSentenceWord,
    required this.onErrorWord,
  });

  final PlacementQuestion question;
  final int index;
  final String? answer;
  final List<String> spellLetters;
  final List<String> sentenceWords;
  final Set<String> errorWords;
  final ValueChanged<String> onOption;
  final ValueChanged<String> onSpellLetter;
  final ValueChanged<int> onRemoveSpellLetter;
  final ValueChanged<String> onSentenceWord;
  final ValueChanged<int> onRemoveSentenceWord;
  final ValueChanged<String> onErrorWord;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: LumioMascot(
                size: 92,
                variant: switch (question.type) {
                  PlacementQuestionType.level => LumioVariant.thinking,
                  PlacementQuestionType.errors => LumioVariant.focused,
                  _ => LumioVariant.happy,
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              question.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(
              question.prompt,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppTheme.textMuted),
            ),
            const SizedBox(height: 18),
            _buildExercise(context),
          ],
        ),
      ),
    );
  }

  Widget _buildExercise(BuildContext context) {
    return switch (question.type) {
      PlacementQuestionType.age || PlacementQuestionType.level => Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                for (final option in question.options) ...[
                  _PlacementOption(
                    label: option,
                    selected: answer == option,
                    onTap: () => onOption(option),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
            if (answer == null)
              const Positioned(
                right: 12,
                top: 18,
                child: ShadowHandGuide(
                  begin: Offset(0, 0),
                  end: Offset(-18, 36),
                  size: 54,
                ),
              ),
          ],
        ),
      PlacementQuestionType.spell => _SpellPlacementExercise(
          question: question,
          letters: spellLetters,
          onLetter: onSpellLetter,
          onRemoveLetter: onRemoveSpellLetter,
        ),
      PlacementQuestionType.arrange => _ArrangePlacementExercise(
          question: question,
          selectedWords: sentenceWords,
          onWord: onSentenceWord,
          onRemoveWord: onRemoveSentenceWord,
        ),
      PlacementQuestionType.errors => _ErrorPlacementExercise(
          selectedWords: errorWords,
          onWord: onErrorWord,
        ),
    };
  }
}

class _PlacementOption extends StatelessWidget {
  const _PlacementOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTheme.purpleSoft : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppTheme.teal : AppTheme.lavenderBorder,
              width: selected ? 2.6 : 1.6,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppTheme.teal : Colors.white,
                  border: Border.all(
                    color: selected ? AppTheme.teal : AppTheme.lavenderBorder,
                    width: 2,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: AppTheme.deepInk),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpellPlacementExercise extends StatelessWidget {
  const _SpellPlacementExercise({
    required this.question,
    required this.letters,
    required this.onLetter,
    required this.onRemoveLetter,
  });

  final PlacementQuestion question;
  final List<String> letters;
  final ValueChanged<String> onLetter;
  final ValueChanged<int> onRemoveLetter;

  @override
  Widget build(BuildContext context) {
    final display = <String>[
      ...question.prefilled,
      ...letters,
      for (var i = 0; i < 5 - letters.length; i++) '_',
    ];
    return Column(
      children: [
        Container(
          width: 112,
          height: 88,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F3FF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.lavenderBorder, width: 2),
          ),
          child: const Icon(Icons.umbrella_rounded,
              color: AppTheme.teal, size: 58),
        ),
        const SizedBox(height: 10),
        Text(
          '8 letters',
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: AppTheme.textMuted),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < display.length; i++)
              _LetterBox(
                label: display[i],
                filled: display[i] != '_',
                locked: i < question.prefilled.length,
                onTap: i >= question.prefilled.length && display[i] != '_'
                    ? () => onRemoveLetter(i - question.prefilled.length)
                    : null,
              ),
          ],
        ),
        const SizedBox(height: 16),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final letter in question.options)
                  _MiniLetterChip(
                    label: letter,
                    disabled: _usedCount(letter) >= _bankCount(letter),
                    onTap: () => onLetter(letter),
                  ),
              ],
            ),
            if (letters.isEmpty)
              const Positioned(
                right: 18,
                top: -10,
                child: ShadowHandGuide(
                  begin: Offset(0, 0),
                  end: Offset(-30, 18),
                ),
              ),
          ],
        ),
      ],
    );
  }

  int _usedCount(String value) {
    return letters.where((item) => item == value).length;
  }

  int _bankCount(String value) {
    return question.options.where((item) => item == value).length;
  }
}

class _ArrangePlacementExercise extends StatelessWidget {
  const _ArrangePlacementExercise({
    required this.question,
    required this.selectedWords,
    required this.onWord,
    required this.onRemoveWord,
  });

  final PlacementQuestion question;
  final List<String> selectedWords;
  final ValueChanged<String> onWord;
  final ValueChanged<int> onRemoveWord;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Your sentence:',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppTheme.textMuted)),
        const SizedBox(height: 8),
        Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.lavenderBorder, width: 1.6),
          ),
          child: Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (var i = 0; i < 6; i++)
                _DropBox(
                  label: i < selectedWords.length ? selectedWords[i] : null,
                  onTap:
                      i < selectedWords.length ? () => onRemoveWord(i) : null,
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('Word bank:',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppTheme.textMuted)),
        const SizedBox(height: 8),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final word in question.options)
                  _PlacementWordChip(
                    label: word,
                    disabled: _usedCount(word) >= _bankCount(word),
                    onTap: () => onWord(word),
                  ),
              ],
            ),
            if (selectedWords.isEmpty)
              const Positioned(
                right: 22,
                top: -18,
                child: ShadowHandGuide(
                  begin: Offset(0, 56),
                  end: Offset(-66, -22),
                  dragTrail: true,
                ),
              ),
          ],
        ),
      ],
    );
  }

  int _usedCount(String value) {
    return selectedWords.where((item) => item == value).length;
  }

  int _bankCount(String value) {
    return question.options.where((item) => item == value).length;
  }
}

class _ErrorPlacementExercise extends StatelessWidget {
  const _ErrorPlacementExercise({
    required this.selectedWords,
    required this.onWord,
  });

  final Set<String> selectedWords;
  final ValueChanged<String> onWord;

  @override
  Widget build(BuildContext context) {
    const words = <String>[
      'The',
      'childrens',
      'runned',
      'to',
      'the',
      'park',
      'quick',
      'They',
      'was',
      'very',
      'happily',
      'because',
      'it',
      'were',
      'a',
      'sunnily',
      'day',
    ];
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.lavenderBorder, width: 1.6),
              ),
              child: Wrap(
                spacing: 6,
                runSpacing: 8,
                children: [
                  for (final word in words)
                    _ErrorWordChip(
                      label: word,
                      selected: selectedWords.contains(word),
                      onTap: () => onWord(word),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F3FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.lavenderBorder, width: 1.6),
              ),
              child: Text(
                selectedWords.isEmpty
                    ? 'Selected error words appear here.'
                    : (selectedWords.toList()..sort()).join(', '),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: selectedWords.isEmpty
                          ? AppTheme.textMuted
                          : AppTheme.deepInk,
                    ),
              ),
            ),
          ],
        ),
        if (selectedWords.isEmpty)
          const Positioned(
            right: 18,
            top: 28,
            child: ShadowHandGuide(
              begin: Offset(0, 0),
              end: Offset(-42, 26),
            ),
          ),
      ],
    );
  }
}

class _AssessmentProgress extends StatelessWidget {
  const _AssessmentProgress({
    required this.current,
    required this.total,
  });

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '$current of $total',
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: AppTheme.textMuted),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: current / total,
            minHeight: 8,
            color: AppTheme.teal,
            backgroundColor: const Color(0xFFE8E0F0),
          ),
        ),
      ],
    );
  }
}

class _AssessmentTimerBar extends StatefulWidget {
  const _AssessmentTimerBar();

  @override
  State<_AssessmentTimerBar> createState() => _AssessmentTimerBarState();
}

class _AssessmentTimerBarState extends State<_AssessmentTimerBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..forward();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: 1 - controller.value,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    gradient: const LinearGradient(
                      colors: [AppTheme.teal, AppTheme.lavender],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Starting automatically',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppTheme.textMuted),
            ),
          ],
        );
      },
    );
  }
}

class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
            bottomLeft: Radius.circular(6),
          ),
          border: Border.all(color: AppTheme.lavender, width: 2),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(color: AppTheme.deepInk),
        ),
      ),
    );
  }
}

class _PreviewTaskRow extends StatelessWidget {
  const _PreviewTaskRow({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E0F0), width: 1.4),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.14),
            foregroundColor: color,
            child: Icon(icon, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.titleMedium),
          ),
        ],
      ),
    );
  }
}

class _LetterBox extends StatelessWidget {
  const _LetterBox({
    required this.label,
    required this.filled,
    required this.locked,
    this.onTap,
  });

  final String label;
  final bool filled;
  final bool locked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 36,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? AppTheme.purpleSoft : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: filled ? AppTheme.teal : AppTheme.lavenderBorder,
            width: 1.8,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: locked ? AppTheme.deepInk : AppTheme.teal,
              ),
        ),
      ),
    );
  }
}

class _MiniLetterChip extends StatelessWidget {
  const _MiniLetterChip({
    required this.label,
    required this.disabled,
    required this.onTap,
  });

  final String label;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _PlacementChip(
      label: label,
      disabled: disabled,
      onTap: onTap,
      minWidth: 42,
    );
  }
}

class _PlacementWordChip extends StatelessWidget {
  const _PlacementWordChip({
    required this.label,
    required this.disabled,
    required this.onTap,
  });

  final String label;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _PlacementChip(label: label, disabled: disabled, onTap: onTap);
  }
}

class _PlacementChip extends StatelessWidget {
  const _PlacementChip({
    required this.label,
    required this.disabled,
    required this.onTap,
    this.minWidth,
  });

  final String label;
  final bool disabled;
  final VoidCallback onTap;
  final double? minWidth;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: disabled ? const Color(0xFFF5F3FF) : AppTheme.purpleSoft,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: BoxConstraints(minWidth: minWidth ?? 0),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: disabled ? AppTheme.lavenderBorder : AppTheme.lavender,
              width: disabled ? 1.2 : 1.6,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: disabled ? AppTheme.textMuted : AppTheme.blue,
                ),
          ),
        ),
      ),
    );
  }
}

class _DropBox extends StatelessWidget {
  const _DropBox({
    required this.label,
    this.onTap,
  });

  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final placed = label != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        constraints: const BoxConstraints(minWidth: 52, minHeight: 36),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: placed ? AppTheme.purpleSoft : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: placed ? AppTheme.teal : AppTheme.lavenderBorder,
            width: placed ? 1.8 : 1.4,
          ),
        ),
        child: Text(
          label ?? '',
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: AppTheme.blue),
        ),
      ),
    );
  }
}

class _ErrorWordChip extends StatelessWidget {
  const _ErrorWordChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFAEEDA) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: selected
              ? Border.all(color: const Color(0xFFD85A30), width: 1.5)
              : null,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: selected ? const Color(0xFF993C1D) : AppTheme.deepInk,
                decoration: selected ? TextDecoration.underline : null,
                decorationColor: const Color(0xFFD85A30),
              ),
        ),
      ),
    );
  }
}

class _PlacementScoreRow extends StatelessWidget {
  const _PlacementScoreRow({
    required this.label,
    required this.score,
    required this.total,
  });

  final String label;
  final int score;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.titleMedium),
          ),
          Text('$score/$total', style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

enum LumioVariant { happy, thinking, focused, celebrate }

class LumioMascot extends StatefulWidget {
  const LumioMascot({
    required this.size,
    required this.variant,
    super.key,
  });

  final double size;
  final LumioVariant variant;

  @override
  State<LumioMascot> createState() => _LumioMascotState();
}

class _LumioMascotState extends State<LumioMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: widget.variant == LumioVariant.celebrate
          ? const Duration(milliseconds: 760)
          : const Duration(milliseconds: 2200),
    )..repeat(reverse: widget.variant != LumioVariant.celebrate);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final bob = math.sin(controller.value * math.pi * 2) * 4;
        final rotate = widget.variant == LumioVariant.celebrate
            ? math.sin(controller.value * math.pi * 2) * 0.10
            : 0.0;
        return Transform.translate(
          offset: Offset(0, bob),
          child: Transform.rotate(
            angle: rotate,
            child: CustomPaint(
              painter: LumioPainter(
                progress: controller.value,
                variant: widget.variant,
              ),
              size: Size.square(widget.size),
            ),
          ),
        );
      },
    );
  }
}

class LumioPainter extends CustomPainter {
  const LumioPainter({
    required this.progress,
    required this.variant,
  });

  final double progress;
  final LumioVariant variant;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 90;
    canvas.save();
    canvas.scale(scale);
    final glow = Paint()..color = AppTheme.gold.withValues(alpha: 0.48);
    final wing = Paint()..color = AppTheme.lavender.withValues(alpha: 0.88);
    final body = Paint()..color = AppTheme.goldWash;
    final dark = Paint()..color = AppTheme.deepInk;
    final cheek = Paint()
      ..color = const Color(0xFFF0997B).withValues(alpha: .65);
    final bulb = Paint()..color = const Color(0xFFEF9F27);
    final wingLift = math.sin(progress * math.pi * 2) * 8;

    canvas.drawOval(const Rect.fromLTWH(9, 8, 72, 72), glow);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(20, 52 - wingLift * 0.28),
        width: 30,
        height: 14,
      ),
      wing,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(70, 52 + wingLift * 0.28),
        width: 30,
        height: 14,
      ),
      wing,
    );
    canvas.drawOval(const Rect.fromLTWH(21, 18, 48, 52), body);
    canvas.drawOval(
      const Rect.fromLTWH(32, 26, 14, 18),
      Paint()..color = Colors.white.withValues(alpha: 0.48),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(33, 64, 24, 7),
        const Radius.circular(3),
      ),
      bulb,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(36, 71, 18, 5),
        const Radius.circular(2.5),
      ),
      Paint()..color = const Color(0xFFBA7517),
    );
    canvas.drawOval(const Rect.fromLTWH(24, 50, 10, 6), cheek);
    canvas.drawOval(const Rect.fromLTWH(56, 50, 10, 6), cheek);

    final eyeHeight = variant == LumioVariant.focused ? 10.0 : 15.0;
    canvas.drawOval(
      Rect.fromCenter(
          center: const Offset(37, 47), width: 13, height: eyeHeight),
      dark,
    );
    canvas.drawOval(
      Rect.fromCenter(
          center: const Offset(53, 47), width: 13, height: eyeHeight),
      dark,
    );
    canvas.drawCircle(
        const Offset(39.6, 44.4), 2.2, Paint()..color = Colors.white);
    canvas.drawCircle(
        const Offset(55.6, 44.4), 2.2, Paint()..color = Colors.white);

    final mouth = Path();
    if (variant == LumioVariant.focused) {
      canvas.drawLine(
        const Offset(39, 58),
        const Offset(51, 58),
        Paint()
          ..color = AppTheme.deepInk
          ..strokeWidth = 2.3
          ..strokeCap = StrokeCap.round,
      );
    } else {
      mouth.moveTo(38, 57);
      mouth.quadraticBezierTo(
        45,
        variant == LumioVariant.celebrate ? 70 : 64,
        52,
        57,
      );
      canvas.drawPath(
        mouth,
        Paint()
          ..color = AppTheme.deepInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
    }

    if (variant == LumioVariant.thinking) {
      canvas.drawCircle(
        const Offset(70, 30),
        7,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill,
      );
      final textPainter = TextPainter(
        text: const TextSpan(
          text: '?',
          style: TextStyle(
            color: AppTheme.teal,
            fontWeight: FontWeight.w900,
            fontSize: 13,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, const Offset(66.4, 22.5));
    }

    if (variant == LumioVariant.celebrate) {
      _drawSpark(canvas, const Offset(76, 18), AppTheme.gold);
      _drawSpark(canvas, const Offset(10, 24), AppTheme.mint);
      _drawSpark(canvas, const Offset(80, 52), AppTheme.lavender);
    }
    canvas.restore();
  }

  void _drawSpark(Canvas canvas, Offset center, Color color) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(center.dx, center.dy - 7)
      ..lineTo(center.dx + 2, center.dy - 2)
      ..lineTo(center.dx + 7, center.dy)
      ..lineTo(center.dx + 2, center.dy + 2)
      ..lineTo(center.dx, center.dy + 7)
      ..lineTo(center.dx - 2, center.dy + 2)
      ..lineTo(center.dx - 7, center.dy)
      ..lineTo(center.dx - 2, center.dy - 2)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant LumioPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.variant != variant;
  }
}

class ShadowHandGuide extends StatefulWidget {
  const ShadowHandGuide({
    this.begin = Offset.zero,
    this.end = const Offset(36, 0),
    this.size = 58,
    this.dragTrail = false,
    super.key,
  });

  final Offset begin;
  final Offset end;
  final double size;
  final bool dragTrail;

  @override
  State<ShadowHandGuide> createState() => _ShadowHandGuideState();
}

class _ShadowHandGuideState extends State<ShadowHandGuide>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final curved = Curves.easeInOut.transform(controller.value);
          final offset = Offset.lerp(widget.begin, widget.end, curved)!;
          return Transform.translate(
            offset: offset,
            child: CustomPaint(
              painter: ShadowHandPainter(
                progress: controller.value,
                dragTrail: widget.dragTrail,
              ),
              size: Size.square(widget.size),
            ),
          );
        },
      ),
    );
  }
}

class ShadowHandPainter extends CustomPainter {
  const ShadowHandPainter({
    required this.progress,
    required this.dragTrail,
  });

  final double progress;
  final bool dragTrail;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 64;
    canvas.save();
    canvas.scale(scale);
    if (dragTrail) {
      final trail = Paint()
        ..color = AppTheme.teal.withValues(alpha: 0.18)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(8, 54), const Offset(42, 18), trail);
    }
    final opacity = 0.36 + math.sin(progress * math.pi) * 0.18;
    final shadow = Paint()
      ..color = AppTheme.ink.withValues(alpha: opacity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    final hand = Path()
      ..moveTo(28, 7)
      ..quadraticBezierTo(34, 6, 35, 13)
      ..lineTo(35, 30)
      ..lineTo(41, 25)
      ..quadraticBezierTo(47, 24, 47, 31)
      ..lineTo(45, 47)
      ..quadraticBezierTo(43, 58, 31, 59)
      ..lineTo(23, 59)
      ..quadraticBezierTo(14, 58, 12, 49)
      ..lineTo(8, 35)
      ..quadraticBezierTo(7, 30, 12, 29)
      ..lineTo(22, 40)
      ..lineTo(22, 14)
      ..quadraticBezierTo(22, 8, 28, 7)
      ..close();
    canvas.drawPath(hand.shift(const Offset(3, 3)), shadow);
    canvas.drawPath(
      hand,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.84)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      hand,
      Paint()
        ..color = AppTheme.deepInk.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(
      const Offset(28, 16),
      4 + math.sin(progress * math.pi) * 2,
      Paint()..color = AppTheme.teal.withValues(alpha: 0.24),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ShadowHandPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.dragTrail != dragTrail;
  }
}

class Course {
  const Course({
    required this.id,
    required this.path,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.chapters,
  });

  final String id;
  final LearningPath path;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<Chapter> chapters;

  int get lessonCount =>
      chapters.fold(0, (sum, chapter) => sum + chapter.lessons.length);
}

class Chapter {
  const Chapter({
    required this.id,
    required this.title,
    required this.lessons,
  });

  final String id;
  final String title;
  final List<Lesson> lessons;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.path,
    required this.courseId,
    required this.chapterId,
    required this.title,
    required this.keyword,
    required this.usage,
    required this.focus,
    required this.pattern,
    required this.storyBeats,
    required this.scene,
    required this.questions,
  });

  final String id;
  final LearningPath path;
  final String courseId;
  final String chapterId;
  final String title;
  final String keyword;
  final String usage;
  final String focus;
  final String pattern;
  final List<String> storyBeats;
  final SceneSpec scene;
  final List<ExerciseQuestion> questions;
}

class SceneSpec {
  const SceneSpec({
    required this.title,
    required this.caption,
    required this.icon,
    required this.color,
  });

  final String title;
  final String caption;
  final IconData icon;
  final Color color;
}

class ExerciseQuestion {
  const ExerciseQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    required this.options,
    required this.correctOrder,
    required this.correctText,
    required this.explanation,
  });

  final String id;
  final ExerciseType type;
  final String prompt;
  final List<String> options;
  final List<String> correctOrder;
  final String correctText;
  final String explanation;

  String get answerLabel =>
      correctOrder.isNotEmpty ? correctOrder.join(' ') : correctText;
}

class LessonSeed {
  const LessonSeed({
    required this.title,
    required this.keyword,
    required this.usage,
    required this.type,
    required this.tokens,
    required this.options,
    required this.sceneTitle,
    required this.sceneCaption,
    required this.icon,
  });

  final String title;
  final String keyword;
  final String usage;
  final ExerciseType type;
  final List<String> tokens;
  final List<String> options;
  final String sceneTitle;
  final String sceneCaption;
  final IconData icon;
}

class LessonCatalog {
  static final List<Course> courses = _buildCourses();

  static List<Course> coursesForPath(LearningPath path) {
    return courses
        .where((course) => course.path == path)
        .toList(growable: false);
  }

  static List<Lesson> lessonsForPath(LearningPath path) {
    return coursesForPath(path)
        .expand((course) => course.chapters)
        .expand((chapter) => chapter.lessons)
        .toList(growable: false);
  }

  static int get coreLessonCount => lessonsForPath(LearningPath.core).length;

  static int get adultLessonCount => lessonsForPath(LearningPath.adult).length;

  static List<Course> _buildCourses() {
    return <Course>[
      _buildCourse(
        path: LearningPath.core,
        id: 'core-building-1',
        title: 'Building Blocks 1',
        subtitle: 'Letters and written shapes',
        icon: Icons.text_fields_rounded,
        color: AppTheme.teal,
        chapters: const <String>['Letters', 'First words'],
        seeds: const <LessonSeed>[
          LessonSeed(
            title: 'Trace A',
            keyword: 'A',
            usage: 'A is a written shape.',
            type: ExerciseType.trace,
            tokens: <String>['A'],
            options: <String>['A', 'B', 'M', 'S'],
            sceneTitle: 'Big letter',
            sceneCaption: 'Look at the shape.',
            icon: Icons.edit_rounded,
          ),
          LessonSeed(
            title: 'Trace B',
            keyword: 'B',
            usage: 'B is a written shape.',
            type: ExerciseType.trace,
            tokens: <String>['B'],
            options: <String>['B', 'A', 'S', 'M'],
            sceneTitle: 'Round letter',
            sceneCaption: 'Follow the shape.',
            icon: Icons.gesture_rounded,
          ),
          LessonSeed(
            title: 'Word: bag',
            keyword: 'bag',
            usage: 'This is a bag.',
            type: ExerciseType.match,
            tokens: <String>['bag'],
            options: <String>['bag', 'sun', 'mat', 'book'],
            sceneTitle: 'School bag',
            sceneCaption: 'A bag is on the floor.',
            icon: Icons.backpack_rounded,
          ),
          LessonSeed(
            title: 'Word: mat',
            keyword: 'mat',
            usage: 'The mat is flat.',
            type: ExerciseType.fillBlank,
            tokens: <String>['mat'],
            options: <String>['mat', 'bag', 'pen', 'cup'],
            sceneTitle: 'Floor mat',
            sceneCaption: 'A mat is under the cup.',
            icon: Icons.crop_square_rounded,
          ),
          LessonSeed(
            title: 'Word: sun',
            keyword: 'sun',
            usage: 'The sun is bright.',
            type: ExerciseType.match,
            tokens: <String>['sun'],
            options: <String>['sun', 'bag', 'book', 'mat'],
            sceneTitle: 'Bright sky',
            sceneCaption: 'A yellow sun is high.',
            icon: Icons.wb_sunny_rounded,
          ),
          LessonSeed(
            title: 'Trace M',
            keyword: 'M',
            usage: 'M is a written shape.',
            type: ExerciseType.trace,
            tokens: <String>['M'],
            options: <String>['M', 'A', 'B', 'S'],
            sceneTitle: 'Tall lines',
            sceneCaption: 'Trace the letter.',
            icon: Icons.draw_rounded,
          ),
          LessonSeed(
            title: 'Trace S',
            keyword: 'S',
            usage: 'S is a written shape.',
            type: ExerciseType.trace,
            tokens: <String>['S'],
            options: <String>['S', 'M', 'A', 'B'],
            sceneTitle: 'Curved line',
            sceneCaption: 'Trace the curve.',
            icon: Icons.route_rounded,
          ),
          LessonSeed(
            title: 'Word: book',
            keyword: 'book',
            usage: 'The book is open.',
            type: ExerciseType.match,
            tokens: <String>['book'],
            options: <String>['book', 'cup', 'mat', 'sun'],
            sceneTitle: 'Open book',
            sceneCaption: 'A book is on the table.',
            icon: Icons.menu_book_rounded,
          ),
        ],
      ),
      _buildCourse(
        path: LearningPath.core,
        id: 'core-building-2',
        title: 'Building Blocks 2',
        subtitle: 'Small words and grammar',
        icon: Icons.extension_rounded,
        color: AppTheme.coral,
        chapters: const <String>['Small words', 'People and actions'],
        seeds: const <LessonSeed>[
          LessonSeed(
            title: 'Use: a',
            keyword: 'a',
            usage: 'a bag',
            type: ExerciseType.fillBlank,
            tokens: <String>['a'],
            options: <String>['a', 'the', 'is', 'are'],
            sceneTitle: 'One bag',
            sceneCaption: 'One new thing.',
            icon: Icons.filter_1_rounded,
          ),
          LessonSeed(
            title: 'Use: an',
            keyword: 'an',
            usage: 'an apple',
            type: ExerciseType.fillBlank,
            tokens: <String>['an'],
            options: <String>['an', 'a', 'the', 'are'],
            sceneTitle: 'One apple',
            sceneCaption: 'One new thing.',
            icon: Icons.circle_rounded,
          ),
          LessonSeed(
            title: 'Use: the',
            keyword: 'the',
            usage: 'the book',
            type: ExerciseType.fillBlank,
            tokens: <String>['the'],
            options: <String>['the', 'a', 'an', 'is'],
            sceneTitle: 'Known book',
            sceneCaption: 'The book you can see.',
            icon: Icons.visibility_rounded,
          ),
          LessonSeed(
            title: 'Use: is',
            keyword: 'is',
            usage: 'The bag is red.',
            type: ExerciseType.fillBlank,
            tokens: <String>['is'],
            options: <String>['is', 'are', 'the', 'a'],
            sceneTitle: 'One bag',
            sceneCaption: 'One thing now.',
            icon: Icons.looks_one_rounded,
          ),
          LessonSeed(
            title: 'Use: are',
            keyword: 'are',
            usage: 'The bags are red.',
            type: ExerciseType.fillBlank,
            tokens: <String>['are'],
            options: <String>['are', 'is', 'an', 'the'],
            sceneTitle: 'Two bags',
            sceneCaption: 'More than one thing.',
            icon: Icons.groups_2_rounded,
          ),
          LessonSeed(
            title: 'Person: girl',
            keyword: 'girl',
            usage: 'The girl is reading.',
            type: ExerciseType.match,
            tokens: <String>['girl'],
            options: <String>['girl', 'book', 'bag', 'sun'],
            sceneTitle: 'Person card',
            sceneCaption: 'A girl holds a book.',
            icon: Icons.face_3_rounded,
          ),
          LessonSeed(
            title: 'Action: read',
            keyword: 'read',
            usage: 'I read the book.',
            type: ExerciseType.match,
            tokens: <String>['read'],
            options: <String>['read', 'bag', 'the', 'cup'],
            sceneTitle: 'Action card',
            sceneCaption: 'Eyes on a book.',
            icon: Icons.auto_stories_rounded,
          ),
          LessonSeed(
            title: 'Place: in',
            keyword: 'in',
            usage: 'The pen is in the box.',
            type: ExerciseType.fillBlank,
            tokens: <String>['in'],
            options: <String>['in', 'the', 'is', 'are'],
            sceneTitle: 'Inside box',
            sceneCaption: 'A pen is inside.',
            icon: Icons.inventory_2_rounded,
          ),
        ],
      ),
      _buildCourse(
        path: LearningPath.core,
        id: 'core-beginner-1',
        title: 'Beginner 1',
        subtitle: 'Build simple sentences',
        icon: Icons.view_column_rounded,
        color: AppTheme.blue,
        chapters: const <String>['Who plus action', 'Where things go'],
        seeds: const <LessonSeed>[
          LessonSeed(
            title: 'I see a bag',
            keyword: 'see',
            usage: 'I see a bag.',
            type: ExerciseType.arrangeSentence,
            tokens: <String>['I', 'see', 'a', 'bag.'],
            options: <String>[
              'I see a bag.',
              'Bag see I.',
              'I bag a see.',
              'See I bag.'
            ],
            sceneTitle: 'Looking',
            sceneCaption: 'A learner sees a bag.',
            icon: Icons.remove_red_eye_rounded,
          ),
          LessonSeed(
            title: 'The girl is reading',
            keyword: 'is',
            usage: 'The girl is reading.',
            type: ExerciseType.dragDrop,
            tokens: <String>['The', 'girl', 'is', 'reading.'],
            options: <String>[
              'The girl is reading.',
              'Girl reading.',
              'The is girl reading.',
              'Reading girl the.'
            ],
            sceneTitle: 'Reading',
            sceneCaption: 'The girl has a book.',
            icon: Icons.local_library_rounded,
          ),
          LessonSeed(
            title: 'The boy is drawing',
            keyword: 'drawing',
            usage: 'The boy is drawing.',
            type: ExerciseType.dragDrop,
            tokens: <String>['The', 'boy', 'is', 'drawing.'],
            options: <String>[
              'The boy is drawing.',
              'Boy drawing.',
              'The drawing boy.',
              'Is boy the drawing.'
            ],
            sceneTitle: 'Drawing',
            sceneCaption: 'A pencil moves on paper.',
            icon: Icons.brush_rounded,
          ),
          LessonSeed(
            title: 'Book on table',
            keyword: 'on',
            usage: 'The book is on the table.',
            type: ExerciseType.arrangeSentence,
            tokens: <String>['The', 'book', 'is', 'on', 'the', 'table.'],
            options: <String>[
              'The book is on the table.',
              'Book table on.',
              'The table is on book.',
              'On book table.'
            ],
            sceneTitle: 'Table',
            sceneCaption: 'A book rests on top.',
            icon: Icons.table_bar_rounded,
          ),
          LessonSeed(
            title: 'We are in class',
            keyword: 'are',
            usage: 'We are in class.',
            type: ExerciseType.arrangeSentence,
            tokens: <String>['We', 'are', 'in', 'class.'],
            options: <String>[
              'We are in class.',
              'We in class.',
              'Class are we.',
              'Are class we.'
            ],
            sceneTitle: 'Class',
            sceneCaption: 'Learners sit together.',
            icon: Icons.school_rounded,
          ),
          LessonSeed(
            title: 'Red pen',
            keyword: 'has',
            usage: 'She has a red pen.',
            type: ExerciseType.dragDrop,
            tokens: <String>['She', 'has', 'a', 'red', 'pen.'],
            options: <String>[
              'She has a red pen.',
              'She pen red.',
              'A red has pen.',
              'Pen has she.'
            ],
            sceneTitle: 'Red pen',
            sceneCaption: 'A pen is in her hand.',
            icon: Icons.edit_note_rounded,
          ),
          LessonSeed(
            title: 'Cup on mat',
            keyword: 'on',
            usage: 'Put the cup on the mat.',
            type: ExerciseType.arrangeSentence,
            tokens: <String>['Put', 'the', 'cup', 'on', 'the', 'mat.'],
            options: <String>[
              'Put the cup on the mat.',
              'Cup mat put.',
              'Put cup the mat on.',
              'Mat on cup put.'
            ],
            sceneTitle: 'Cup',
            sceneCaption: 'A cup sits on a mat.',
            icon: Icons.coffee_rounded,
          ),
          LessonSeed(
            title: 'Bright sun',
            keyword: 'bright',
            usage: 'The sun is bright.',
            type: ExerciseType.dragDrop,
            tokens: <String>['The', 'sun', 'is', 'bright.'],
            options: <String>[
              'The sun is bright.',
              'Sun bright.',
              'The bright is sun.',
              'Bright sun the.'
            ],
            sceneTitle: 'Sunny',
            sceneCaption: 'A bright sky.',
            icon: Icons.light_mode_rounded,
          ),
        ],
      ),
      _buildCourse(
        path: LearningPath.core,
        id: 'core-beginner-2',
        title: 'Beginner 2',
        subtitle: 'Write and ask questions',
        icon: Icons.question_answer_rounded,
        color: AppTheme.gold,
        chapters: const <String>['Questions', 'Useful sentences'],
        seeds: const <LessonSeed>[
          LessonSeed(
            title: 'Where is the book?',
            keyword: 'Where',
            usage: 'Where is the book?',
            type: ExerciseType.arrangeSentence,
            tokens: <String>['Where', 'is', 'the', 'book?'],
            options: <String>[
              'Where is the book?',
              'Book where is?',
              'Where book?',
              'The book where?'
            ],
            sceneTitle: 'Find book',
            sceneCaption: 'The book is missing.',
            icon: Icons.search_rounded,
          ),
          LessonSeed(
            title: 'What is your name?',
            keyword: 'What',
            usage: 'What is your name?',
            type: ExerciseType.dragDrop,
            tokens: <String>['What', 'is', 'your', 'name?'],
            options: <String>[
              'What is your name?',
              'Your name what?',
              'What your name?',
              'Name is what?'
            ],
            sceneTitle: 'Name card',
            sceneCaption: 'A learner points to a name card.',
            icon: Icons.badge_rounded,
          ),
          LessonSeed(
            title: 'Happy today',
            keyword: 'am',
            usage: 'I am happy today.',
            type: ExerciseType.arrangeSentence,
            tokens: <String>['I', 'am', 'happy', 'today.'],
            options: <String>[
              'I am happy today.',
              'I happy today.',
              'Today happy I.',
              'Am I today happy.'
            ],
            sceneTitle: 'Happy face',
            sceneCaption: 'A learner smiles.',
            icon: Icons.sentiment_satisfied_alt_rounded,
          ),
          LessonSeed(
            title: 'Going home',
            keyword: 'going',
            usage: 'She is going home.',
            type: ExerciseType.dragDrop,
            tokens: <String>['She', 'is', 'going', 'home.'],
            options: <String>[
              'She is going home.',
              'She going home.',
              'Home going she.',
              'Is going home she.'
            ],
            sceneTitle: 'Home path',
            sceneCaption: 'A path leads home.',
            icon: Icons.home_rounded,
          ),
          LessonSeed(
            title: 'Are you ready?',
            keyword: 'Are',
            usage: 'Are you ready?',
            type: ExerciseType.arrangeSentence,
            tokens: <String>['Are', 'you', 'ready?'],
            options: <String>[
              'Are you ready?',
              'You ready?',
              'Ready are you?',
              'Are ready you?'
            ],
            sceneTitle: 'Ready card',
            sceneCaption: 'A learner sees a green check.',
            icon: Icons.task_alt_rounded,
          ),
          LessonSeed(
            title: 'The form is here',
            keyword: 'form',
            usage: 'The form is here.',
            type: ExerciseType.dragDrop,
            tokens: <String>['The', 'form', 'is', 'here.'],
            options: <String>[
              'The form is here.',
              'Form here.',
              'Here form is.',
              'The here is form.'
            ],
            sceneTitle: 'Paper form',
            sceneCaption: 'A paper is on the desk.',
            icon: Icons.description_rounded,
          ),
          LessonSeed(
            title: 'I want water',
            keyword: 'want',
            usage: 'I want water.',
            type: ExerciseType.arrangeSentence,
            tokens: <String>['I', 'want', 'water.'],
            options: <String>[
              'I want water.',
              'Want water I.',
              'I water want.',
              'Water I want.'
            ],
            sceneTitle: 'Water',
            sceneCaption: 'A glass of water.',
            icon: Icons.water_drop_rounded,
          ),
          LessonSeed(
            title: 'Please help me',
            keyword: 'Please',
            usage: 'Please help me.',
            type: ExerciseType.dragDrop,
            tokens: <String>['Please', 'help', 'me.'],
            options: <String>[
              'Please help me.',
              'Help me please.',
              'Me help please.',
              'Please me help.'
            ],
            sceneTitle: 'Help card',
            sceneCaption: 'A hand points to a help card.',
            icon: Icons.volunteer_activism_rounded,
          ),
        ],
      ),
      _buildCourse(
        path: LearningPath.adult,
        id: 'adult-workplace',
        title: 'Workplace Bonus',
        subtitle: 'Useful job and work sentences',
        icon: Icons.work_rounded,
        color: const Color(0xFF3D405B),
        chapters: const <String>['Interview', 'At work'],
        seeds: const <LessonSeed>[
          LessonSeed(
            title: 'Available tomorrow',
            keyword: 'available',
            usage: 'I am available tomorrow.',
            type: ExerciseType.arrangeSentence,
            tokens: <String>['I', 'am', 'available', 'tomorrow.'],
            options: <String>[
              'I am available tomorrow.',
              'I available tomorrow.',
              'Tomorrow available I.',
              'Am I tomorrow available.'
            ],
            sceneTitle: 'Calendar',
            sceneCaption: 'A date is marked.',
            icon: Icons.calendar_month_rounded,
          ),
          LessonSeed(
            title: 'Join Monday',
            keyword: 'join',
            usage: 'I can join on Monday.',
            type: ExerciseType.dragDrop,
            tokens: <String>['I', 'can', 'join', 'on', 'Monday.'],
            options: <String>[
              'I can join on Monday.',
              'I join Monday.',
              'Monday can I join.',
              'Can Monday join I.'
            ],
            sceneTitle: 'Start date',
            sceneCaption: 'Monday is highlighted.',
            icon: Icons.event_available_rounded,
          ),
          LessonSeed(
            title: 'Send the form',
            keyword: 'send',
            usage: 'Please send the form.',
            type: ExerciseType.arrangeSentence,
            tokens: <String>['Please', 'send', 'the', 'form.'],
            options: <String>[
              'Please send the form.',
              'Send form please.',
              'Please form send.',
              'The send form please.'
            ],
            sceneTitle: 'Form',
            sceneCaption: 'A form moves to a box.',
            icon: Icons.outbox_rounded,
          ),
          LessonSeed(
            title: 'Interview place',
            keyword: 'Where',
            usage: 'Where is the interview?',
            type: ExerciseType.dragDrop,
            tokens: <String>['Where', 'is', 'the', 'interview?'],
            options: <String>[
              'Where is the interview?',
              'Interview where?',
              'Where interview is?',
              'The interview where?'
            ],
            sceneTitle: 'Office',
            sceneCaption: 'A marker points to an office.',
            icon: Icons.location_on_rounded,
          ),
          LessonSeed(
            title: 'Fair salary',
            keyword: 'salary',
            usage: 'The salary is fair.',
            type: ExerciseType.arrangeSentence,
            tokens: <String>['The', 'salary', 'is', 'fair.'],
            options: <String>[
              'The salary is fair.',
              'Salary fair.',
              'Fair is salary.',
              'The fair salary is.'
            ],
            sceneTitle: 'Pay slip',
            sceneCaption: 'A document shows salary.',
            icon: Icons.payments_rounded,
          ),
          LessonSeed(
            title: 'Clear instructions',
            keyword: 'clear',
            usage: 'I need clear instructions.',
            type: ExerciseType.dragDrop,
            tokens: <String>['I', 'need', 'clear', 'instructions.'],
            options: <String>[
              'I need clear instructions.',
              'Need instructions clear.',
              'I instructions need.',
              'Clear I need instructions.'
            ],
            sceneTitle: 'Checklist',
            sceneCaption: 'Steps are shown in order.',
            icon: Icons.checklist_rounded,
          ),
          LessonSeed(
            title: 'Task completed',
            keyword: 'completed',
            usage: 'I completed the task.',
            type: ExerciseType.arrangeSentence,
            tokens: <String>['I', 'completed', 'the', 'task.'],
            options: <String>[
              'I completed the task.',
              'Task completed I.',
              'I task completed.',
              'Completed task the I.'
            ],
            sceneTitle: 'Done task',
            sceneCaption: 'A check appears on a task.',
            icon: Icons.fact_check_rounded,
          ),
          LessonSeed(
            title: 'Thank you',
            keyword: 'Thank',
            usage: 'Thank you for the opportunity.',
            type: ExerciseType.dragDrop,
            tokens: <String>['Thank', 'you', 'for', 'the', 'opportunity.'],
            options: <String>[
              'Thank you for the opportunity.',
              'Thank opportunity you.',
              'You thank for opportunity.',
              'The opportunity thank you.'
            ],
            sceneTitle: 'Handshake card',
            sceneCaption: 'Two hands meet on a card.',
            icon: Icons.handshake_rounded,
          ),
        ],
      ),
    ];
  }

  static Course _buildCourse({
    required LearningPath path,
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required List<String> chapters,
    required List<LessonSeed> seeds,
  }) {
    final builtChapters = <Chapter>[];
    for (var chapterIndex = 0; chapterIndex < chapters.length; chapterIndex++) {
      final start = chapterIndex * 4;
      final lessonSeeds = seeds.skip(start).take(4).toList(growable: false);
      final chapterId = '$id-chapter-${chapterIndex + 1}';
      builtChapters.add(
        Chapter(
          id: chapterId,
          title: chapters[chapterIndex],
          lessons: [
            for (var lessonIndex = 0;
                lessonIndex < lessonSeeds.length;
                lessonIndex++)
              _buildLesson(
                path: path,
                courseId: id,
                chapterId: chapterId,
                lessonNumber: start + lessonIndex + 1,
                seed: lessonSeeds[lessonIndex],
                color: color,
              ),
          ],
        ),
      );
    }
    return Course(
      id: id,
      path: path,
      title: title,
      subtitle: subtitle,
      icon: icon,
      color: color,
      chapters: builtChapters,
    );
  }

  static Lesson _buildLesson({
    required LearningPath path,
    required String courseId,
    required String chapterId,
    required int lessonNumber,
    required LessonSeed seed,
    required Color color,
  }) {
    final lessonId = '$courseId-lesson-$lessonNumber';
    final text = seed.tokens.join(' ');
    final choiceOptions = _choiceOptions(seed);
    return Lesson(
      id: lessonId,
      path: path,
      courseId: courseId,
      chapterId: chapterId,
      title: seed.title,
      keyword: seed.keyword,
      usage: seed.usage,
      focus: _focusFor(seed),
      pattern: _patternFor(seed.tokens),
      storyBeats: _storyBeatsFor(seed),
      scene: SceneSpec(
        title: seed.sceneTitle,
        caption: seed.sceneCaption,
        icon: seed.icon,
        color: color,
      ),
      questions: <ExerciseQuestion>[
        _primaryQuestion(lessonId, seed),
        ExerciseQuestion(
          id: '$lessonId-choice',
          type: ExerciseType.match,
          prompt: 'Match the picture to the written word.',
          options: choiceOptions,
          correctOrder: const <String>[],
          correctText: text,
          explanation: 'The picture connects to "$text".',
        ),
        ExerciseQuestion(
          id: '$lessonId-blank',
          type: ExerciseType.fillBlank,
          prompt: _blankPrompt(seed.tokens),
          options: _blankOptions(seed),
          correctOrder: const <String>[],
          correctText: _blankAnswer(seed.tokens),
          explanation: 'Small words make the sentence complete.',
        ),
        ExerciseQuestion(
          id: '$lessonId-arrange',
          type: ExerciseType.arrangeSentence,
          prompt: 'Put the tiles in written English order.',
          options: _tileOptions(seed.tokens),
          correctOrder: seed.tokens,
          correctText: text,
          explanation: 'English word order follows this pattern.',
        ),
        ExerciseQuestion(
          id: '$lessonId-transfer',
          type: path == LearningPath.adult
              ? ExerciseType.scenarioReply
              : ExerciseType.storySequence,
          prompt: path == LearningPath.adult
              ? _scenarioPrompt(seed)
              : 'Put the mini story in order.',
          options: path == LearningPath.adult
              ? _scenarioOptions(seed)
              : _storyOptions(seed),
          correctOrder: path == LearningPath.adult
              ? const <String>[]
              : _storyBeatsFor(seed),
          correctText:
              path == LearningPath.adult ? _scenarioAnswer(seed) : text,
          explanation: path == LearningPath.adult
              ? 'Choose the complete workplace reply.'
              : 'Stories help meaning, word order, and memory connect.',
        ),
      ],
    );
  }

  static ExerciseQuestion _primaryQuestion(String lessonId, LessonSeed seed) {
    final text = seed.tokens.join(' ');
    if (seed.type == ExerciseType.trace) {
      return ExerciseQuestion(
        id: '$lessonId-trace',
        type: ExerciseType.trace,
        prompt: 'Trace the written shape.',
        options: const <String>[],
        correctOrder: const <String>[],
        correctText: seed.tokens.first,
        explanation: 'Follow the shape with your finger.',
      );
    }
    if (seed.type == ExerciseType.match ||
        seed.type == ExerciseType.fillBlank) {
      return ExerciseQuestion(
        id: '$lessonId-primary-choice',
        type: seed.type,
        prompt: seed.type == ExerciseType.match
            ? 'Choose the matching word.'
            : _blankPrompt(seed.tokens),
        options: seed.type == ExerciseType.match
            ? _choiceOptions(seed)
            : _blankOptions(seed),
        correctOrder: const <String>[],
        correctText:
            seed.type == ExerciseType.match ? text : _blankAnswer(seed.tokens),
        explanation: 'Look at the picture, then choose the written word.',
      );
    }
    return ExerciseQuestion(
      id: '$lessonId-primary-order',
      type: seed.type,
      prompt: seed.type == ExerciseType.dragDrop
          ? 'Build the sentence with tiles.'
          : 'Arrange the sentence.',
      options: _tileOptions(seed.tokens),
      correctOrder: seed.tokens,
      correctText: text,
      explanation: 'Every tile has a place.',
    );
  }

  static List<String> _choiceOptions(LessonSeed seed) {
    final text = seed.tokens.join(' ');
    final options = <String>{text, ...seed.options};
    if (seed.tokens.length > 1) {
      options.add(seed.tokens.reversed.join(' '));
      options.add(seed.tokens
          .where((token) => !_smallWords.contains(_clean(token)))
          .join(' '));
    }
    return options.take(4).toList(growable: false);
  }

  static List<String> _blankOptions(LessonSeed seed) {
    final answer = _blankAnswer(seed.tokens);
    final options = <String>{answer};
    if (_smallWords.contains(_clean(answer))) {
      options.addAll(
          const <String>['a', 'an', 'the', 'is', 'are', 'am', 'on', 'in']);
    } else {
      options.addAll(seed.options.map((item) => item.split(' ').first));
    }
    return options.take(4).toList(growable: false);
  }

  static String _blankPrompt(List<String> tokens) {
    if (tokens.length == 1) return 'Choose the written word.';
    final index = _blankIndex(tokens);
    final copied = [...tokens];
    copied[index] = '___';
    return copied.join(' ');
  }

  static String _blankAnswer(List<String> tokens) {
    return tokens.length == 1 ? tokens.first : tokens[_blankIndex(tokens)];
  }

  static String _focusFor(LessonSeed seed) {
    if (seed.type == ExerciseType.trace) return 'See the whole written shape.';
    if (seed.tokens.length == 1) return 'Connect the picture to one word.';
    if (seed.tokens.any((token) => _smallWords.contains(_clean(token)))) {
      return 'Use grammar words that signs often skip.';
    }
    return 'Build written English word order.';
  }

  static String _patternFor(List<String> tokens) {
    if (tokens.length == 1) return 'picture -> word';
    final cleaned = tokens.map(_clean).toList(growable: false);
    if (cleaned.contains('where') || cleaned.contains('what')) {
      return 'question word + helper + noun';
    }
    if (cleaned.contains('is') ||
        cleaned.contains('are') ||
        cleaned.contains('am')) {
      return 'who/thing + helper + action/detail';
    }
    if (cleaned.contains('on') || cleaned.contains('in')) {
      return 'thing + place word + location';
    }
    return 'who/thing + action + object';
  }

  static List<String> _storyBeatsFor(LessonSeed seed) {
    if (seed.type == ExerciseType.trace) {
      return <String>[
        'Look at ${seed.keyword}',
        'Trace the shape',
        'Read: ${seed.usage}',
      ];
    }
    if (seed.tokens.length == 1) {
      return <String>[
        'See the picture',
        'Find "${seed.keyword}"',
        'Read: ${seed.usage}',
      ];
    }
    return <String>[
      'Look at the scene',
      'Build: ${seed.tokens.join(' ')}',
      'Read: ${seed.usage}',
    ];
  }

  static List<String> _storyOptions(LessonSeed seed) {
    final beats = _storyBeatsFor(seed);
    return <String>[beats[1], beats[2], beats[0]];
  }

  static String _scenarioPrompt(LessonSeed seed) {
    final cleaned = seed.title.toLowerCase();
    if (cleaned.contains('interview')) {
      return 'Interviewer asks. Choose the clear written reply.';
    }
    if (cleaned.contains('send') || cleaned.contains('form')) {
      return 'Office chat. Choose the complete message.';
    }
    if (cleaned.contains('instructions') || cleaned.contains('task')) {
      return 'Work update. Choose the clear sentence.';
    }
    return 'Roleplay chat. Choose the best written reply.';
  }

  static String _scenarioAnswer(LessonSeed seed) {
    return seed.usage;
  }

  static List<String> _scenarioOptions(LessonSeed seed) {
    final options = <String>{seed.usage, ...seed.options};
    options.add(seed.tokens
        .where((token) => !_smallWords.contains(_clean(token)))
        .join(' '));
    return options.where((option) => option.trim().isNotEmpty).take(4).toList();
  }

  static int _blankIndex(List<String> tokens) {
    final helperIndex =
        tokens.indexWhere((token) => _smallWords.contains(_clean(token)));
    if (helperIndex != -1) return helperIndex;
    return math.min(1, tokens.length - 1);
  }

  static List<String> _tileOptions(List<String> tokens) {
    if (tokens.length <= 1) return tokens;
    final options = tokens.reversed.toList(growable: false);
    if (options.join(' ') == tokens.join(' ')) return tokens;
    return options;
  }

  static String _clean(String token) {
    return token.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
  }

  static const Set<String> _smallWords = <String>{
    'a',
    'an',
    'the',
    'is',
    'are',
    'am',
    'on',
    'in',
    'can',
    'for',
    'your',
  };
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({required this.state, super.key});

  final AppState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _openTrail() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.84,
          minChildSize: 0.42,
          maxChildSize: 0.95,
          builder: (context, controller) {
            return _AdventureMapSheet(
              state: widget.state,
              scrollController: controller,
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    if (!state.loaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final completed = state.completedCountForPath(state.selectedPath);
    final total = LessonCatalog.lessonsForPath(state.selectedPath).length;
    final progress = state.progressForPath(state.selectedPath);
    final recommended = state.recommendedLesson();

    return Scaffold(
      extendBody: true,
      bottomNavigationBar: _AdventureDock(
        lesson: recommended,
        onOpenTrail: _openTrail,
        onContinue: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LessonScreen(lesson: recommended, state: state),
          ),
        ),
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedHomeBackdrop()),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 132),
              children: [
                _HomeHeader(state: state),
                const SizedBox(height: 18),
                _PathSwitch(state: state),
                const SizedBox(height: 18),
                _AdventureHeroCard(
                  lesson: recommended,
                  stage: state.placementStage,
                  onOpenTrail: _openTrail,
                  onContinue: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          LessonScreen(lesson: recommended, state: state),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _ExperienceCard(
                  onOpen: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const VisionExplorerScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _ObjectWritingCard(
                  onOpen: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ObjectWritingLessonScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _ProgressPanel(
                  progress: progress,
                  completed: completed,
                  total: total,
                  points: state.points,
                  streak: state.streak,
                  dailyStreak: state.dailyStreak,
                  bestDailyStreak: state.bestDailyStreak,
                  lessonsToday: state.lessonsToday,
                  dailyGoal: state.dailyGoal,
                ),
                const SizedBox(height: 16),
                _ParentLinkCard(state: state),
                const SizedBox(height: 18),
                _PlacementBanner(state: state, lesson: recommended),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: state.retakePlacement,
                  icon: const Icon(Icons.psychology_rounded),
                  label: const Text('Retake placement'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Reset progress?'),
                        content: const Text(
                            'This clears local points and completed lessons.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) await state.resetProgress();
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reset local progress'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdventureHeroCard extends StatelessWidget {
  const _AdventureHeroCard({
    required this.lesson,
    required this.stage,
    required this.onOpenTrail,
    required this.onContinue,
  });

  final Lesson lesson;
  final PlacementStage stage;
  final VoidCallback onOpenTrail;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        height: 236,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(24)),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: AdventureHeroPainter(color: lesson.scene.color),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              top: 18,
              child: Text(
                'Start your island trail',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            Positioned(
              left: 18,
              right: 116,
              top: 58,
              child: Text(
                '${stage.label}: ${stage.shortHint}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            Positioned(
              right: 18,
              top: 58,
              child: _AnimatedBuddy(color: lesson.scene.color),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 18,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('open-trail'),
                      onPressed: onOpenTrail,
                      icon: const Icon(Icons.map_rounded),
                      label: const Text('Map'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      key: const ValueKey('continue-lesson'),
                      onPressed: onContinue,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Start'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExperienceCard extends StatelessWidget {
  const _ExperienceCard({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        key: const ValueKey('open-object-explorer'),
        borderRadius: BorderRadius.circular(24),
        onTap: onOpen,
        child: Container(
          height: 180,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFDDF8EF),
                Color(0xFFFFF0B8),
                Color(0xFFD9F3FF),
              ],
            ),
          ),
          child: Stack(
            children: [
              const Positioned(
                right: 8,
                top: 4,
                child: Icon(Icons.camera_alt_rounded,
                    color: AppTheme.teal, size: 74),
              ),
              const Positioned(
                right: 24,
                bottom: 8,
                child: _AnimatedBuddy(color: AppTheme.blue),
              ),
              Positioned(
                left: 0,
                right: 112,
                top: 0,
                child: Text(
                  'Object Explorer',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              Positioned(
                left: 0,
                right: 132,
                top: 44,
                child: Text(
                  'Camera finds the word and spelling.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              Positioned(
                left: 0,
                bottom: 0,
                child: FilledButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.travel_explore_rounded),
                  label: const Text('Explore'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VisionExplorerScreen extends StatefulWidget {
  const VisionExplorerScreen({super.key});

  @override
  State<VisionExplorerScreen> createState() => _VisionExplorerScreenState();
}

class _VisionExplorerScreenState extends State<VisionExplorerScreen> {
  static const _demoWords = <String>[
    'bag',
    'book',
    'cup',
    'apple',
    'chair',
    'bottle',
    'pen',
    'shoe',
  ];

  final ImagePicker picker = ImagePicker();
  Uint8List? imageBytes;
  VisionWord? result;
  bool loading = false;
  String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Object Explorer'),
        backgroundColor: AppTheme.cream,
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedHomeBackdrop()),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                _ExplorerHero(
                  onCamera: () => _pick(ImageSource.camera),
                  onGallery: () => _pick(ImageSource.gallery),
                ),
                const SizedBox(height: 16),
                if (!VisionGateway.isConfigured) ...[
                  _DemoModeBanner(
                    words: _demoWords,
                    onWord: (word) => setState(() {
                      imageBytes = null;
                      errorMessage = null;
                      loading = false;
                      result = VisionGateway.demoWord(word);
                    }),
                  ),
                  const SizedBox(height: 16),
                ],
                _ImagePreviewCard(
                  imageBytes: imageBytes,
                  loading: loading,
                  errorMessage: errorMessage,
                ),
                const SizedBox(height: 16),
                _VisionResultCard(result: result, loading: loading),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pick(ImageSource source) async {
    var hadReadableImage = false;
    setState(() {
      loading = true;
      errorMessage = null;
    });
    try {
      final picked = await picker.pickImage(
        source: source,
        imageQuality: 72,
        maxWidth: 1200,
      );
      if (!mounted) return;
      if (picked == null) {
        setState(() => loading = false);
        return;
      }

      final bytes = await picked.readAsBytes();
      hadReadableImage = true;
      if (!mounted) return;
      setState(() {
        imageBytes = bytes;
        result = null;
      });

      final identified = VisionGateway.isConfigured
          ? await VisionGateway.identify(bytes)
          : VisionGateway.demoFromBytes(bytes);
      if (!mounted) return;
      setState(() {
        result = identified;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        errorMessage = hadReadableImage
            ? 'Object check did not answer. Try a clearer picture.'
            : source == ImageSource.camera
                ? 'Camera is not available here. Choose picture.'
                : 'Could not read this picture. Try another one.';
      });
    }
  }
}

class _ExplorerHero extends StatelessWidget {
  const _ExplorerHero({
    required this.onCamera,
    required this.onGallery,
  });

  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: Colors.white.withValues(alpha: 0.96),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: AppTheme.teal,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.ink, width: 3),
                  ),
                  child: const Icon(Icons.image_search_rounded,
                      color: Colors.white, size: 38),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('See first',
                          style: Theme.of(context).textTheme.headlineMedium),
                      Text('Object -> word -> spelling -> sentence',
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    key: const ValueKey('vision-camera'),
                    onPressed: onCamera,
                    icon: const Icon(Icons.camera_alt_rounded),
                    label: const Text('Camera'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const ValueKey('vision-gallery'),
                    onPressed: onGallery,
                    icon: const Icon(Icons.photo_rounded),
                    label: const Text('Picture'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoModeBanner extends StatelessWidget {
  const _DemoModeBanner({
    required this.words,
    required this.onWord,
  });

  final List<String> words;
  final ValueChanged<String> onWord;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.science_rounded, color: AppTheme.coral),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Demo mode',
                      style: Theme.of(context).textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Add Vision credentials to identify real objects. Try sample words now.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final word in words)
                  ActionChip(
                    label: Text(word),
                    avatar: const Icon(Icons.abc_rounded),
                    onPressed: () => onWord(word),
                    backgroundColor: AppTheme.gold.withValues(alpha: 0.35),
                    side: const BorderSide(color: AppTheme.ink, width: 1.5),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePreviewCard extends StatelessWidget {
  const _ImagePreviewCard({
    required this.imageBytes,
    required this.loading,
    required this.errorMessage,
  });

  final Uint8List? imageBytes;
  final bool loading;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: _content(context),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    if (imageBytes != null) {
      return Column(
        key: const ValueKey('image-preview'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.memory(
              imageBytes!,
              height: 230,
              fit: BoxFit.cover,
              gaplessPlayback: true,
            ),
          ),
          if (loading) ...[
            const SizedBox(height: 14),
            const LinearProgressIndicator(
              minHeight: 10,
              color: AppTheme.teal,
            ),
          ],
          if (errorMessage != null) ...[
            const SizedBox(height: 14),
            _InlineNotice(
              icon: Icons.error_outline_rounded,
              text: errorMessage!,
              color: AppTheme.coral,
            ),
          ],
        ],
      );
    }
    return Container(
      key: const ValueKey('empty-preview'),
      height: 190,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.ink.withValues(alpha: 0.16)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            errorMessage == null
                ? Icons.add_a_photo_rounded
                : Icons.error_outline_rounded,
            color: errorMessage == null ? AppTheme.teal : AppTheme.coral,
            size: 54,
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Text(
              errorMessage ?? 'Take or choose a picture.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineNotice extends StatelessWidget {
  const _InlineNotice({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _VisionResultCard extends StatelessWidget {
  const _VisionResultCard({
    required this.result,
    required this.loading,
  });

  final VisionWord? result;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final word = result;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: loading && word == null
              ? const _VisionLoading()
              : word == null
                  ? const _VisionEmptyResult()
                  : _VisionWordResult(word: word),
        ),
      ),
    );
  }
}

class _VisionLoading extends StatelessWidget {
  const _VisionLoading();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      key: ValueKey('vision-loading'),
      height: 144,
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _VisionEmptyResult extends StatelessWidget {
  const _VisionEmptyResult();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('vision-empty'),
      height: 144,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.touch_app_rounded, color: AppTheme.blue, size: 42),
          const SizedBox(height: 10),
          Text(
            'Point, capture, and learn the word.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

class _VisionWordResult extends StatelessWidget {
  const _VisionWordResult({required this.word});

  final VisionWord word;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: ValueKey('vision-word-${word.word}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppTheme.gold,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.ink, width: 3),
              ),
              child:
                  const Icon(Icons.abc_rounded, color: AppTheme.ink, size: 44),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(word.word,
                      style: Theme.of(context).textTheme.headlineLarge),
                  Text(
                    '${(word.confidence * 100).round()}% ${word.source}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _ExplorerLearningRow(
          icon: Icons.spellcheck_rounded,
          label: 'Spell',
          value: word.spelling,
          color: AppTheme.teal,
        ),
        const SizedBox(height: 10),
        _ExplorerLearningRow(
          icon: Icons.chat_bubble_rounded,
          label: 'Use',
          value: word.sentence,
          color: AppTheme.coral,
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _WordTile(
              label: '${word.article} ${word.word}',
              color: AppTheme.gold,
              onTap: null,
            ),
            _WordTile(
              label: 'the ${word.word}',
              color: AppTheme.teal,
              onTap: null,
            ),
            _WordTile(
              label: 'I see ${word.article} ${word.word}.',
              color: AppTheme.blue,
              onTap: null,
            ),
          ],
        ),
      ],
    );
  }
}

class _ExplorerLearningRow extends StatelessWidget {
  const _ExplorerLearningRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.55), width: 2),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color,
            foregroundColor: Colors.white,
            child: Icon(icon, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodyMedium),
                Text(value, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class VisionWord {
  const VisionWord({
    required this.word,
    required this.confidence,
    required this.source,
  });

  final String word;
  final double confidence;
  final String source;

  String get article {
    final cleaned = word.trim().toLowerCase();
    if (cleaned.isEmpty) return 'a';
    return 'aeiou'.contains(cleaned[0]) ? 'an' : 'a';
  }

  String get sentence => 'This is $article $word.';

  String get spelling {
    return word
        .toUpperCase()
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => part.split('').join(' '))
        .join('   ');
  }
}

class VisionGateway {
  const VisionGateway._();

  static const endpoint = String.fromEnvironment('VISION_ENDPOINT');
  static const googleCloudVisionApiKey =
      String.fromEnvironment('GOOGLE_CLOUD_VISION_API_KEY');

  static bool get isConfigured =>
      endpoint.trim().isNotEmpty || googleCloudVisionApiKey.trim().isNotEmpty;

  static Future<VisionWord> identify(Uint8List bytes) async {
    if (endpoint.trim().isEmpty) {
      return _identifyWithGoogleCloudVision(bytes);
    }
    final response = await http
        .post(
          Uri.parse(endpoint),
          headers: const {'content-type': 'application/json'},
          body: jsonEncode({'imageBase64': base64Encode(bytes)}),
        )
        .timeout(const Duration(seconds: 12));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const VisionException('Vision endpoint failed.');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const VisionException('Vision endpoint returned unreadable data.');
    }
    return parseResponse(decoded);
  }

  static Future<VisionWord> _identifyWithGoogleCloudVision(
    Uint8List bytes,
  ) async {
    if (googleCloudVisionApiKey.trim().isEmpty) {
      throw const VisionException('Vision is not configured.');
    }
    final response = await http
        .post(
          Uri.https(
            'vision.googleapis.com',
            '/v1/images:annotate',
            {'key': googleCloudVisionApiKey},
          ),
          headers: const {'content-type': 'application/json'},
          body: jsonEncode({
            'requests': [
              {
                'image': {'content': base64Encode(bytes)},
                'features': [
                  {'type': 'OBJECT_LOCALIZATION', 'maxResults': 5},
                  {'type': 'LABEL_DETECTION', 'maxResults': 5},
                ],
              },
            ],
          }),
        )
        .timeout(const Duration(seconds: 12));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const VisionException('Google Cloud Vision failed.');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const VisionException(
          'Google Cloud Vision returned unreadable data.');
    }
    return parseResponse(decoded);
  }

  static VisionWord parseResponse(Map<String, dynamic> payload) {
    final direct = _wordFromMap(payload, 'vision');
    if (direct != null) return direct;

    final objects = _wordFromList(payload['objects'], 'object');
    if (objects != null) return objects;

    final localized = _wordFromList(
      payload['localizedObjectAnnotations'],
      'object',
    );
    if (localized != null) return localized;

    final labels = _wordFromList(payload['labels'], 'label');
    if (labels != null) return labels;

    final labelAnnotations =
        _wordFromList(payload['labelAnnotations'], 'label');
    if (labelAnnotations != null) return labelAnnotations;

    final response = _firstMap(payload['responses']);
    if (response != null) {
      final responseObject = _wordFromList(
        response['localizedObjectAnnotations'],
        'object',
      );
      if (responseObject != null) return responseObject;

      final responseLabel =
          _wordFromList(response['labelAnnotations'], 'label');
      if (responseLabel != null) return responseLabel;
    }

    throw const VisionException('No clear object label was found.');
  }

  static VisionWord demoFromBytes(Uint8List bytes) {
    const words = <String>[
      'bag',
      'book',
      'cup',
      'apple',
      'chair',
      'bottle',
      'pen',
      'shoe',
    ];
    return demoWord(words[bytes.length % words.length]);
  }

  static VisionWord demoWord(String word) {
    return VisionWord(
      word: _cleanLabel(word),
      confidence: 1,
      source: 'demo',
    );
  }

  static VisionWord? _wordFromMap(Map<String, dynamic> map, String source) {
    final label = _labelValue(map);
    if (label == null) return null;
    return VisionWord(
      word: _cleanLabel(label),
      confidence: _scoreValue(map) ?? 1,
      source: source,
    );
  }

  static VisionWord? _wordFromList(dynamic value, String source) {
    if (value is! List) return null;
    VisionWord? best;
    for (final item in value) {
      if (item is! Map) continue;
      final word = _wordFromMap(item.cast<String, dynamic>(), source);
      if (word == null) continue;
      if (best == null || word.confidence > best.confidence) {
        best = word;
      }
    }
    return best;
  }

  static Map<String, dynamic>? _firstMap(dynamic value) {
    if (value is! List) return null;
    for (final item in value) {
      if (item is Map) return item.cast<String, dynamic>();
    }
    return null;
  }

  static String? _labelValue(Map<String, dynamic> map) {
    for (final key in const ['word', 'label', 'name', 'description']) {
      final value = map[key];
      if (value is String && value.trim().isNotEmpty) return value;
    }
    return null;
  }

  static double? _scoreValue(Map<String, dynamic> map) {
    for (final key in const ['confidence', 'score']) {
      final value = map[key];
      if (value is num) return value.toDouble().clamp(0, 1).toDouble();
      if (value is String) {
        final parsed = double.tryParse(value);
        if (parsed != null) return parsed.clamp(0, 1).toDouble();
      }
    }
    return null;
  }

  static String _cleanLabel(String value) {
    final cleaned = value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z ]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) return 'object';
    final parts = cleaned.split(' ');
    return parts.take(3).join(' ');
  }
}

class VisionException implements Exception {
  const VisionException(this.message);

  final String message;

  @override
  String toString() => message;
}

class _AdventureDock extends StatelessWidget {
  const _AdventureDock({
    required this.lesson,
    required this.onOpenTrail,
    required this.onContinue,
  });

  final Lesson lesson;
  final VoidCallback onOpenTrail;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(18, 0, 18, 14),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppTheme.ink.withValues(alpha: 0.12)),
          boxShadow: [
            BoxShadow(
              color: AppTheme.ink.withValues(alpha: 0.16),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('dock-open-trail'),
                onPressed: onOpenTrail,
                icon: const Icon(Icons.travel_explore_rounded),
                label: const Text('Map'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                key: const ValueKey('dock-continue-lesson'),
                onPressed: onContinue,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Start'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdventureMapSheet extends StatelessWidget {
  const _AdventureMapSheet({
    required this.state,
    required this.scrollController,
  });

  final AppState state;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        children: [
          Center(
            child: Container(
              width: 54,
              height: 5,
              decoration: BoxDecoration(
                color: AppTheme.ink.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.travel_explore_rounded,
                  color: AppTheme.teal, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Adventure Trail',
                    style: Theme.of(context).textTheme.headlineMedium),
              ),
              IconButton.filledTonal(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GoaLevelMap(state: state),
        ],
      ),
    );
  }
}

class AnimatedHomeBackdrop extends StatefulWidget {
  const AnimatedHomeBackdrop({super.key});

  @override
  State<AnimatedHomeBackdrop> createState() => _AnimatedHomeBackdropState();
}

class _AnimatedHomeBackdropState extends State<AnimatedHomeBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return CustomPaint(
            painter: HomeBackdropPainter(progress: controller.value),
          );
        },
      ),
    );
  }
}

class HomeBackdropPainter extends CustomPainter {
  const HomeBackdropPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFE6F8FF), AppTheme.cream],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);

    final sunCenter = Offset(size.width - 70, 92);
    final sun = Paint()..color = const Color(0xFFFFD166);
    canvas.drawCircle(sunCenter, 30, sun);
    final ray = Paint()
      ..color = const Color(0xFFE9A93D)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 10; i++) {
      final angle = progress * math.pi * 2 + i * math.pi / 5;
      final start = sunCenter + Offset(math.cos(angle), math.sin(angle)) * 38;
      final end = sunCenter + Offset(math.cos(angle), math.sin(angle)) * 48;
      canvas.drawLine(start, end, ray);
    }

    _drawCloud(canvas, size, 38, 92, 0.0);
    _drawCloud(canvas, size, 260, 174, 0.28);
    _drawCloud(canvas, size, 108, 348, 0.58);

    final hill = Paint()..color = const Color(0xFFBDE7D8);
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.62)
        ..quadraticBezierTo(size.width * 0.22, size.height * 0.55,
            size.width * 0.48, size.height * 0.62)
        ..quadraticBezierTo(size.width * 0.78, size.height * 0.70, size.width,
            size.height * 0.58)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      hill,
    );

    final pathPaint = Paint()
      ..color = const Color(0xFFFFE5A8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 54
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(size.width * 0.15, size.height)
      ..cubicTo(size.width * 0.42, size.height * 0.83, size.width * 0.20,
          size.height * 0.66, size.width * 0.52, size.height * 0.48)
      ..cubicTo(size.width * 0.78, size.height * 0.34, size.width * 0.52,
          size.height * 0.24, size.width * 0.80, size.height * 0.12);
    canvas.drawPath(path, pathPaint);
  }

  void _drawCloud(
    Canvas canvas,
    Size size,
    double baseX,
    double y,
    double phase,
  ) {
    final drift = ((progress + phase) % 1) * (size.width + 140) - 70;
    final x = (baseX + drift) % (size.width + 140) - 70;
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.72);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, 86, 28),
        const Radius.circular(99),
      ),
      paint,
    );
    canvas.drawCircle(Offset(x + 24, y + 6), 19, paint);
    canvas.drawCircle(Offset(x + 52, y), 24, paint);
  }

  @override
  bool shouldRepaint(covariant HomeBackdropPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class AdventureHeroPainter extends CustomPainter {
  const AdventureHeroPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color.withValues(alpha: 0.18),
          const Color(0xFFFFF1BC),
          const Color(0xFFCCF1F3),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, background);

    final sea = Paint()..color = const Color(0xFF6AC6D8);
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.54)
        ..quadraticBezierTo(size.width * 0.26, size.height * 0.46,
            size.width * 0.54, size.height * 0.55)
        ..quadraticBezierTo(size.width * 0.78, size.height * 0.63, size.width,
            size.height * 0.50)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      sea,
    );

    final trail = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(size.width * 0.10, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.40, size.height * 0.58,
          size.width * 0.30, size.height * 0.42)
      ..quadraticBezierTo(size.width * 0.52, size.height * 0.22,
          size.width * 0.80, size.height * 0.34);
    canvas.drawPath(path, trail);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );

    final pinPaint = Paint()..color = AppTheme.gold;
    for (final point in <Offset>[
      Offset(size.width * 0.12, size.height * 0.72),
      Offset(size.width * 0.30, size.height * 0.42),
      Offset(size.width * 0.80, size.height * 0.34),
    ]) {
      canvas.drawCircle(point, 13, pinPaint);
      canvas.drawCircle(
        point,
        13,
        Paint()
          ..color = AppTheme.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(covariant AdventureHeroPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _AnimatedBuddy extends StatefulWidget {
  const _AnimatedBuddy({required this.color});

  final Color color;

  @override
  State<_AnimatedBuddy> createState() => _AnimatedBuddyState();
}

class _AnimatedBuddyState extends State<_AnimatedBuddy>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final lift = math.sin(controller.value * math.pi) * 8;
        return Transform.translate(
          offset: Offset(0, -lift),
          child: child,
        );
      },
      child: Container(
        width: 86,
        height: 92,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppTheme.lavender, width: 2),
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.18),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Center(
          child: LumioMascot(
            size: 76,
            variant: LumioVariant.happy,
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Atypical English',
                  style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 6),
              Text('${state.learnerName}: Read. Build. Write.',
                  style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ParentDashboardScreen(state: state),
            ),
          ),
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: AppTheme.gold,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppTheme.ink, width: 3),
            ),
            child: const Icon(Icons.supervisor_account_rounded,
                color: AppTheme.ink, size: 42),
          ),
        ),
      ],
    );
  }
}

class _PathSwitch extends StatelessWidget {
  const _PathSwitch({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<LearningPath>(
      segments: [
        for (final path in LearningPath.values)
          ButtonSegment<LearningPath>(
            value: path,
            icon: Icon(path == LearningPath.core
                ? Icons.auto_stories_rounded
                : Icons.work_rounded),
            label: Text(path.label),
          ),
      ],
      selected: {state.selectedPath},
      onSelectionChanged: (selection) => state.setPath(selection.first),
      style: ButtonStyle(
        visualDensity: VisualDensity.comfortable,
        textStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
        minimumSize: WidgetStateProperty.all(const Size(120, 54)),
      ),
    );
  }
}

class _ProgressPanel extends StatelessWidget {
  const _ProgressPanel({
    required this.progress,
    required this.completed,
    required this.total,
    required this.points,
    required this.streak,
    required this.dailyStreak,
    required this.bestDailyStreak,
    required this.lessonsToday,
    required this.dailyGoal,
  });

  final int progress;
  final int completed;
  final int total;
  final int points;
  final int streak;
  final int dailyStreak;
  final int bestDailyStreak;
  final int lessonsToday;
  final int dailyGoal;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.insights_rounded,
                    color: AppTheme.teal, size: 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('$progress% complete',
                      style: Theme.of(context).textTheme.titleLarge),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : completed / total,
                minHeight: 16,
                backgroundColor: AppTheme.ink.withValues(alpha: 0.12),
                color: AppTheme.teal,
              ),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: dailyGoal == 0
                    ? 0
                    : (lessonsToday / dailyGoal).clamp(0.0, 1.0),
                minHeight: 12,
                backgroundColor: AppTheme.gold.withValues(alpha: 0.24),
                color: AppTheme.coral,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$lessonsToday/$dailyGoal lessons today',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _MetricChip(
                    icon: Icons.task_alt_rounded, label: '$completed/$total'),
                const SizedBox(width: 10),
                _MetricChip(icon: Icons.stars_rounded, label: '$points pts'),
                const SizedBox(width: 10),
                _MetricChip(
                    icon: Icons.local_fire_department_rounded,
                    label: '$dailyStreak day'),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _MetricChip(
                    icon: Icons.bolt_rounded, label: '$streak lesson run'),
                const SizedBox(width: 10),
                _MetricChip(
                    icon: Icons.workspace_premium_rounded,
                    label: '$bestDailyStreak best'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ParentLinkCard extends StatelessWidget {
  const _ParentLinkCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ParentDashboardScreen(state: state),
        ),
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: AppTheme.blue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.family_restroom_rounded,
                    color: Colors.white, size: 34),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Parent Check-in',
                        style: Theme.of(context).textTheme.titleMedium),
                    Text('${state.parentName} linked to ${state.learnerName}'),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppTheme.ink,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 19),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlacementBanner extends StatelessWidget {
  const _PlacementBanner({
    required this.state,
    required this.lesson,
  });

  final AppState state;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: AppTheme.coral,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(state.placementStage.icon,
                  color: Colors.white, size: 34),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Start: ${state.placementStage.label}',
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(lesson.title),
                ],
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LessonScreen(lesson: lesson, state: state),
                ),
              ),
              child: const Icon(Icons.play_arrow_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class GoaLevelMap extends StatelessWidget {
  const GoaLevelMap({required this.state, super.key});

  final AppState state;

  static const _places = <String>[
    'Beach Gate',
    'Panjim Steps',
    'Mandovi Bridge',
    'Fontainhas Lane',
    'Coconut Grove',
    'Market Square',
    'River Bend',
    'Lighthouse',
  ];

  @override
  Widget build(BuildContext context) {
    final lessons = LessonCatalog.lessonsForPath(state.selectedPath);
    return ClipRRect(
      borderRadius: BorderRadius.circular(34),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.ink.withValues(alpha: 0.12)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            const rowHeight = 108.0;
            const nodeSize = 76.0;
            final height = lessons.length * rowHeight + 120;
            return SizedBox(
              height: height,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: GoaWorldPainter(count: lessons.length),
                    ),
                  ),
                  Positioned(
                    left: 18,
                    top: 18,
                    right: 18,
                    child: _MapTitlePill(path: state.selectedPath),
                  ),
                  for (var i = 0; i < lessons.length; i++)
                    Positioned(
                      left: _nodeLeft(width, nodeSize, i),
                      top: 86 + i * rowHeight,
                      child: _LevelNode(
                        index: i,
                        lesson: lessons[i],
                        place: _places[i % _places.length],
                        unlocked: state.isLessonUnlocked(lessons[i]),
                        completed:
                            state.completedLessonIds.contains(lessons[i].id),
                        recommended:
                            lessons[i].id == state.recommendedLesson().id,
                        onTap: () {
                          if (state.isLessonUnlocked(lessons[i])) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LessonScreen(
                                  lesson: lessons[i],
                                  state: state,
                                ),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text('Clear the previous level first.'),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  double _nodeLeft(double width, double nodeWidth, int index) {
    final slots = <double>[0.22, 0.66, 0.36, 0.74, 0.16, 0.58];
    final raw = width * slots[index % slots.length] - nodeWidth / 2;
    return raw.clamp(18.0, width - nodeWidth - 18);
  }
}

class _MapTitlePill extends StatelessWidget {
  const _MapTitlePill({required this.path});

  final LearningPath path;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.ink.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: [
          const Icon(Icons.map_rounded, color: AppTheme.teal),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              path == LearningPath.core
                  ? 'Goa Learning Trail'
                  : 'Workplace Trail',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const Icon(Icons.waves_rounded, color: AppTheme.blue),
        ],
      ),
    );
  }
}

class _LevelNode extends StatelessWidget {
  const _LevelNode({
    required this.index,
    required this.lesson,
    required this.place,
    required this.unlocked,
    required this.completed,
    required this.recommended,
    required this.onTap,
  });

  final int index;
  final Lesson lesson;
  final String place;
  final bool unlocked;
  final bool completed;
  final bool recommended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = completed
        ? AppTheme.teal
        : recommended
            ? AppTheme.coral
            : unlocked
                ? lesson.scene.color
                : Colors.grey.shade400;
    return Semantics(
      label: 'Level ${index + 1}: ${lesson.title}',
      button: true,
      enabled: unlocked,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            key: ValueKey('level-${index + 1}'),
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: unlocked
                    ? RadialGradient(
                        colors: [Colors.white, color],
                        center: const Alignment(-0.4, -0.5),
                        radius: 1.05,
                      )
                    : null,
                color: unlocked ? null : Colors.grey.shade400,
                border: Border.all(
                  color: recommended ? AppTheme.gold : AppTheme.ink,
                  width: recommended ? 5 : 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                        AppTheme.ink.withValues(alpha: unlocked ? 0.24 : 0.10),
                    blurRadius: unlocked ? 16 : 6,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (recommended)
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.88),
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                  Icon(
                    completed
                        ? Icons.check_rounded
                        : unlocked
                            ? lesson.scene.icon
                            : Icons.lock_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                  Positioned(
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.ink.withValues(alpha: 0.74),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              recommended ? 'Start' : place,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: recommended ? AppTheme.coral : AppTheme.ink,
                fontWeight: FontWeight.w900,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                Icon(
                  completed ? Icons.star_rounded : Icons.star_border_rounded,
                  size: 15,
                  color: completed ? AppTheme.gold : Colors.white,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class GoaWorldPainter extends CustomPainter {
  const GoaWorldPainter({required this.count});

  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF87D7F5), Color(0xFFFFE6A9)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);

    final sea = Paint()..color = const Color(0xFF51B7CF);
    final sand = Paint()..color = const Color(0xFFFFD66B);
    final white = Paint()..color = Colors.white.withValues(alpha: 0.86);

    for (var y = 130.0; y < size.height; y += 300) {
      final wave = Path()
        ..moveTo(0, y)
        ..quadraticBezierTo(size.width * 0.25, y - 48, size.width * 0.52, y)
        ..quadraticBezierTo(size.width * 0.78, y + 44, size.width, y - 8)
        ..lineTo(size.width, y + 104)
        ..quadraticBezierTo(
            size.width * 0.68, y + 142, size.width * 0.45, y + 96)
        ..quadraticBezierTo(size.width * 0.18, y + 48, 0, y + 100)
        ..close();
      canvas.drawPath(
          wave,
          sea
            ..color = Color.lerp(const Color(0xFF51B7CF),
                const Color(0xFF8FDDE8), (y / size.height).clamp(0, 1))!);
      canvas.drawPath(
        Path()
          ..moveTo(0, y + 82)
          ..quadraticBezierTo(
              size.width * 0.28, y + 34, size.width * 0.55, y + 78)
          ..quadraticBezierTo(size.width * 0.78, y + 116, size.width, y + 62)
          ..lineTo(size.width, y + 150)
          ..lineTo(0, y + 150)
          ..close(),
        sand,
      );
    }

    for (var y = 64.0; y < size.height; y += 430) {
      _drawPalm(canvas, Offset(42, y + 64));
      _drawHut(canvas, Offset(size.width - 84, y + 178));
      _drawBoat(canvas, Offset(size.width * 0.58, y + 268));
    }

    if (count < 2) return;
    const rowHeight = 108.0;
    final points = <Offset>[];
    final slots = <double>[0.22, 0.66, 0.36, 0.74, 0.16, 0.58];
    for (var i = 0; i < count; i++) {
      final x =
          (size.width * slots[i % slots.length]).clamp(56.0, size.width - 56);
      final y = 124 + i * rowHeight;
      points.add(Offset(x, y));
    }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFF5A65B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final dashPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i + 1 < points.length; i++) {
      final start = points[i];
      final end = points[i + 1];
      for (var t = 0.15; t < 1; t += 0.24) {
        final a = Offset.lerp(start, end, t)!;
        final b = Offset.lerp(start, end, t + 0.09)!;
        canvas.drawLine(a, b, dashPaint);
      }
    }

    for (var y = 106.0; y < size.height; y += 260) {
      canvas.drawCircle(Offset(size.width - 34, y), 5, white);
      canvas.drawCircle(Offset(30, y + 100), 4, white);
      canvas.drawCircle(Offset(size.width * 0.5, y + 54), 3, white);
    }
  }

  void _drawPalm(Canvas canvas, Offset base) {
    final trunk = Paint()
      ..color = const Color(0xFF8B5E3C)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    final leaf = Paint()..color = const Color(0xFF2E8B57);
    canvas.drawLine(base, base.translate(9, -44), trunk);
    final crown = base.translate(9, -48);
    for (final rect in <Rect>[
      Rect.fromCenter(center: crown.translate(-18, -4), width: 44, height: 16),
      Rect.fromCenter(center: crown.translate(3, -16), width: 48, height: 17),
      Rect.fromCenter(center: crown.translate(24, -2), width: 42, height: 16),
      Rect.fromCenter(center: crown.translate(4, 9), width: 42, height: 15),
    ]) {
      canvas.drawOval(rect, leaf);
    }
  }

  void _drawHut(Canvas canvas, Offset topLeft) {
    final wall = Paint()..color = const Color(0xFFFFF4D4);
    final roof = Paint()..color = const Color(0xFFB65D3B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(topLeft.dx + 8, topLeft.dy + 22, 62, 44),
        const Radius.circular(10),
      ),
      wall,
    );
    final roofPath = Path()
      ..moveTo(topLeft.dx, topLeft.dy + 28)
      ..lineTo(topLeft.dx + 39, topLeft.dy)
      ..lineTo(topLeft.dx + 82, topLeft.dy + 28)
      ..close();
    canvas.drawPath(roofPath, roof);
  }

  void _drawBoat(Canvas canvas, Offset center) {
    final hull = Paint()..color = const Color(0xFF9B4D36);
    final sail = Paint()..color = Colors.white.withValues(alpha: 0.88);
    final hullPath = Path()
      ..moveTo(center.dx - 36, center.dy)
      ..quadraticBezierTo(center.dx, center.dy + 28, center.dx + 42, center.dy)
      ..close();
    canvas.drawPath(hullPath, hull);
    canvas.drawPath(
      Path()
        ..moveTo(center.dx - 4, center.dy - 42)
        ..lineTo(center.dx - 4, center.dy)
        ..lineTo(center.dx + 28, center.dy)
        ..close(),
      sail,
    );
  }

  @override
  bool shouldRepaint(covariant GoaWorldPainter oldDelegate) {
    return oldDelegate.count != count;
  }
}

class CourseMapCard extends StatelessWidget {
  const CourseMapCard({
    required this.course,
    required this.index,
    required this.state,
    super.key,
  });

  final Course course;
  final int index;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final firstLesson = course.chapters.first.lessons.first;
    final unlocked = state.isLessonUnlocked(firstLesson);
    final completed = course.chapters
        .expand((chapter) => chapter.lessons)
        .where((lesson) => state.completedLessonIds.contains(lesson.id))
        .length;
    final total = course.lessonCount;

    return InkWell(
      borderRadius: BorderRadius.circular(26),
      onTap: unlocked
          ? () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CourseScreen(course: course, state: state),
                ),
              )
          : () => _showLocked(context),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: unlocked ? course.color : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.ink, width: 3),
                ),
                child: Icon(unlocked ? course.icon : Icons.lock_rounded,
                    color: Colors.white, size: 38),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.title,
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(course.subtitle),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: total == 0 ? 0 : completed / total,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(99),
                      color: course.color,
                      backgroundColor: AppTheme.ink.withValues(alpha: 0.1),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                children: [
                  Text('$completed/$total',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Icon(unlocked
                      ? Icons.arrow_forward_rounded
                      : Icons.lock_rounded),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLocked(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Finish the previous lesson first.')),
    );
  }
}

class ParentDashboardScreen extends StatefulWidget {
  const ParentDashboardScreen({required this.state, super.key});

  final AppState state;

  @override
  State<ParentDashboardScreen> createState() => _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends State<ParentDashboardScreen> {
  late final TextEditingController learnerController;
  late final TextEditingController parentController;
  late final TextEditingController relationController;
  late int dailyGoal;

  @override
  void initState() {
    super.initState();
    learnerController = TextEditingController(text: widget.state.learnerName);
    parentController = TextEditingController(text: widget.state.parentName);
    relationController =
        TextEditingController(text: widget.state.parentRelation);
    dailyGoal = widget.state.dailyGoal;
  }

  @override
  void dispose() {
    learnerController.dispose();
    parentController.dispose();
    relationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Parent Profile'),
        backgroundColor: AppTheme.cream,
      ),
      body: AnimatedBuilder(
        animation: widget.state,
        builder: (context, _) {
          final completedCore =
              widget.state.completedCountForPath(LearningPath.core);
          final nextLesson = _nextOpenLesson();
          final reviewLessons =
              LessonCatalog.lessonsForPath(widget.state.selectedPath)
                  .where((lesson) =>
                      (widget.state.lessonScores[lesson.id] ?? 100) < 80)
                  .take(3)
                  .toList(growable: false);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _ParentSummaryCard(
                learnerName: widget.state.learnerName,
                parentName: widget.state.parentName,
                relation: widget.state.parentRelation,
                dailyGoal: widget.state.dailyGoal,
                lessonsToday: widget.state.lessonsToday,
                dailyStreak: widget.state.dailyStreak,
                bestDailyStreak: widget.state.bestDailyStreak,
                points: widget.state.points,
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Linked Accounts',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 14),
                      TextField(
                        controller: learnerController,
                        decoration: const InputDecoration(
                          labelText: 'Learner name',
                          prefixIcon: Icon(Icons.person_rounded),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: parentController,
                        decoration: const InputDecoration(
                          labelText: 'Parent name',
                          prefixIcon: Icon(Icons.supervisor_account_rounded),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: relationController,
                        decoration: const InputDecoration(
                          labelText: 'Relation',
                          prefixIcon: Icon(Icons.family_restroom_rounded),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Text('Daily goal: $dailyGoal lessons',
                                style: Theme.of(context).textTheme.titleMedium),
                          ),
                          IconButton.filledTonal(
                            onPressed: dailyGoal > 1
                                ? () => setState(() => dailyGoal -= 1)
                                : null,
                            icon: const Icon(Icons.remove_rounded),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            onPressed: dailyGoal < 8
                                ? () => setState(() => dailyGoal += 1)
                                : null,
                            icon: const Icon(Icons.add_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: () async {
                          await widget.state.saveParentProfile(
                            learner: learnerController.text,
                            parent: parentController.text,
                            relation: relationController.text,
                            goal: dailyGoal,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Parent profile saved.')),
                          );
                        },
                        icon: const Icon(Icons.save_rounded),
                        label: const Text('Save profile'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Learning Check',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      _ParentInsightRow(
                        icon: Icons.route_rounded,
                        label: 'Core lessons complete',
                        value:
                            '$completedCore/${LessonCatalog.coreLessonCount}',
                      ),
                      _ParentInsightRow(
                        icon: widget.state.placementStage.icon,
                        label: 'Placement',
                        value: widget.state.placementStage.label,
                      ),
                      _ParentInsightRow(
                        icon: Icons.play_circle_rounded,
                        label: 'Next lesson',
                        value: nextLesson?.title ?? 'All done',
                      ),
                      _ParentInsightRow(
                        icon: Icons.link_rounded,
                        label: 'Family link',
                        value: _familyCode(widget.state.learnerName),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Review Queue',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 10),
                      if (reviewLessons.isEmpty)
                        const Text('No low-score lessons yet.')
                      else
                        for (final lesson in reviewLessons)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.replay_rounded,
                                color: AppTheme.coral),
                            title: Text(lesson.title),
                            subtitle: Text(
                                'Best score: ${widget.state.lessonScores[lesson.id]}%'),
                          ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Lesson? _nextOpenLesson() {
    for (final lesson
        in LessonCatalog.lessonsForPath(widget.state.selectedPath)) {
      if (widget.state.isLessonUnlocked(lesson) &&
          !widget.state.completedLessonIds.contains(lesson.id)) {
        return lesson;
      }
    }
    return null;
  }

  String _familyCode(String learnerName) {
    final clean = learnerName
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]'), '')
        .padRight(3, 'X');
    return 'AE-${clean.substring(0, 3)}';
  }
}

class _ParentSummaryCard extends StatelessWidget {
  const _ParentSummaryCard({
    required this.learnerName,
    required this.parentName,
    required this.relation,
    required this.dailyGoal,
    required this.lessonsToday,
    required this.dailyStreak,
    required this.bestDailyStreak,
    required this.points,
  });

  final String learnerName;
  final String parentName;
  final String relation;
  final int dailyGoal;
  final int lessonsToday;
  final int dailyStreak;
  final int bestDailyStreak;
  final int points;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppTheme.gold,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.ink, width: 3),
                  ),
                  child: const Icon(Icons.family_restroom_rounded,
                      color: AppTheme.ink, size: 40),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$parentName + $learnerName',
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(relation),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: dailyGoal == 0
                    ? 0
                    : (lessonsToday / dailyGoal).clamp(0.0, 1.0),
                minHeight: 16,
                color: AppTheme.coral,
                backgroundColor: AppTheme.coral.withValues(alpha: 0.16),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _MiniStat(
                    label: '$lessonsToday/$dailyGoal',
                    icon: Icons.today_rounded),
                const SizedBox(width: 8),
                _MiniStat(
                    label: '$dailyStreak day',
                    icon: Icons.local_fire_department_rounded),
                const SizedBox(width: 8),
                _MiniStat(
                    label: '$bestDailyStreak best',
                    icon: Icons.workspace_premium_rounded),
                const SizedBox(width: 8),
                _MiniStat(label: '$points pts', icon: Icons.stars_rounded),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.ink,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParentInsightRow extends StatelessWidget {
  const _ParentInsightRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.teal),
          const SizedBox(width: 10),
          Expanded(child: Text(label)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class CourseScreen extends StatelessWidget {
  const CourseScreen({
    required this.course,
    required this.state,
    super.key,
  });

  final Course course;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(course.title),
        backgroundColor: AppTheme.cream,
      ),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SceneCard(
                scene: SceneSpec(
                  title: course.title,
                  caption: course.subtitle,
                  icon: course.icon,
                  color: course.color,
                ),
              ),
              const SizedBox(height: 20),
              for (final chapter in course.chapters)
                _ChapterCard(chapter: chapter, course: course, state: state),
            ],
          );
        },
      ),
    );
  }
}

class _ChapterCard extends StatelessWidget {
  const _ChapterCard({
    required this.chapter,
    required this.course,
    required this.state,
  });

  final Chapter chapter;
  final Course course;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final completed = chapter.lessons
        .where((lesson) => state.completedLessonIds.contains(lesson.id))
        .length;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        initiallyExpanded: true,
        tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
        leading: CircleAvatar(
          backgroundColor: course.color,
          foregroundColor: Colors.white,
          child: const Icon(Icons.map_rounded),
        ),
        title:
            Text(chapter.title, style: Theme.of(context).textTheme.titleLarge),
        subtitle: Text('$completed/${chapter.lessons.length} lessons'),
        children: [
          for (final lesson in chapter.lessons)
            _LessonRow(lesson: lesson, state: state, color: course.color),
        ],
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.lesson,
    required this.state,
    required this.color,
  });

  final Lesson lesson;
  final AppState state;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final unlocked = state.isLessonUnlocked(lesson);
    final completed = state.completedLessonIds.contains(lesson.id);
    final score = state.lessonScores[lesson.id];
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: unlocked
            ? () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LessonScreen(lesson: lesson, state: state),
                  ),
                )
            : () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Score 80% to unlock the next lesson.')),
                ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: completed ? color.withValues(alpha: 0.12) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: unlocked ? color : Colors.grey.shade400, width: 2),
          ),
          child: Row(
            children: [
              Icon(
                completed
                    ? Icons.check_circle_rounded
                    : (unlocked
                        ? Icons.play_circle_rounded
                        : Icons.lock_rounded),
                color: unlocked ? color : Colors.grey,
                size: 34,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lesson.title,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 3),
                    Text(score == null ? lesson.keyword : 'Best: $score%'),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class LessonScreen extends StatefulWidget {
  const LessonScreen({
    required this.lesson,
    required this.state,
    super.key,
  });

  final Lesson lesson;
  final AppState state;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int stage = 0;
  int questionIndex = 0;
  int correctAnswers = 0;
  bool meaningRevealed = false;
  bool usedRetry = false;
  bool answerChecked = false;
  bool lastAnswerCorrect = false;
  String? selectedChoice;
  List<String> selectedTiles = <String>[];
  List<String> availableTiles = <String>[];
  List<Offset> tracePoints = <Offset>[];

  ExerciseQuestion get question => widget.lesson.questions[questionIndex];

  @override
  void initState() {
    super.initState();
    _resetQuestion();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lesson.title),
        backgroundColor: AppTheme.cream,
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: switch (stage) {
            0 => _ConceptStage(
                key: const ValueKey('concept'),
                lesson: widget.lesson,
                onNext: () => setState(() => stage = 1)),
            1 => _MeaningStage(
                key: const ValueKey('meaning'),
                lesson: widget.lesson,
                revealed: meaningRevealed,
                onReveal: () => setState(() => meaningRevealed = true),
                onNext: () => setState(() => stage = 2),
              ),
            _ => _PracticeStage(
                key: ValueKey(question.id),
                lesson: widget.lesson,
                question: question,
                questionNumber: questionIndex + 1,
                totalQuestions: widget.lesson.questions.length,
                selectedChoice: selectedChoice,
                selectedTiles: selectedTiles,
                availableTiles: availableTiles,
                tracePoints: tracePoints,
                answerChecked: answerChecked,
                lastAnswerCorrect: lastAnswerCorrect,
                usedRetry: usedRetry,
                onChoice: answerChecked
                    ? null
                    : (value) => setState(() => selectedChoice = value),
                onTileSelected: answerChecked ? null : _selectTile,
                onTileRemoved: answerChecked ? null : _removeTile,
                onTraceChanged: answerChecked
                    ? null
                    : (points) => setState(() => tracePoints = points),
                onClearTrace: answerChecked
                    ? null
                    : () => setState(() => tracePoints = <Offset>[]),
                onCheck: _canCheck() && !answerChecked ? _checkAnswer : null,
                onNext: answerChecked ? _next : null,
              ),
          },
        ),
      ),
    );
  }

  void _resetQuestion() {
    final current = widget.lesson.questions[questionIndex];
    selectedChoice = null;
    selectedTiles = <String>[];
    availableTiles = [...current.options];
    tracePoints = <Offset>[];
    usedRetry = false;
    answerChecked = false;
    lastAnswerCorrect = false;
  }

  bool _canCheck() {
    return switch (question.type) {
      ExerciseType.match ||
      ExerciseType.fillBlank ||
      ExerciseType.scenarioReply =>
        selectedChoice != null,
      ExerciseType.trace =>
        TraceCoach.evaluate(question.correctText, tracePoints).canSubmit,
      ExerciseType.dragDrop ||
      ExerciseType.arrangeSentence ||
      ExerciseType.storySequence =>
        selectedTiles.isNotEmpty,
    };
  }

  bool _isAnswerCorrect() {
    return switch (question.type) {
      ExerciseType.match ||
      ExerciseType.fillBlank ||
      ExerciseType.scenarioReply =>
        AccuracyCoach.matchesText(selectedChoice, question.correctText),
      ExerciseType.trace =>
        TraceCoach.evaluate(question.correctText, tracePoints).isCorrect,
      ExerciseType.dragDrop ||
      ExerciseType.arrangeSentence ||
      ExerciseType.storySequence =>
        AccuracyCoach.matchesOrder(selectedTiles, question.correctOrder),
    };
  }

  void _checkAnswer() {
    final correct = _isAnswerCorrect();
    if (correct) {
      setState(() {
        correctAnswers += 1;
        answerChecked = true;
        lastAnswerCorrect = true;
      });
      return;
    }
    if (!usedRetry) {
      final retryMessage = question.type == ExerciseType.trace
          ? TraceCoach.evaluate(question.correctText, tracePoints).message
          : 'Try once more.';
      setState(() {
        usedRetry = true;
        selectedChoice = null;
        selectedTiles = <String>[];
        availableTiles = [...question.options];
        tracePoints = <Offset>[];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(retryMessage)),
      );
      return;
    }
    setState(() {
      answerChecked = true;
      lastAnswerCorrect = false;
    });
  }

  Future<void> _next() async {
    if (questionIndex + 1 < widget.lesson.questions.length) {
      setState(() {
        questionIndex += 1;
        _resetQuestion();
      });
      return;
    }
    final result = await widget.state.completeLesson(
      lesson: widget.lesson,
      correctAnswers: correctAnswers,
      totalQuestions: widget.lesson.questions.length,
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ScoreScreen(
          lesson: widget.lesson,
          state: widget.state,
          result: result,
          correctAnswers: correctAnswers,
          totalQuestions: widget.lesson.questions.length,
        ),
      ),
    );
  }

  void _selectTile(String tile) {
    setState(() {
      availableTiles.remove(tile);
      selectedTiles.add(tile);
    });
  }

  void _removeTile(String tile) {
    setState(() {
      selectedTiles.remove(tile);
      availableTiles.add(tile);
    });
  }
}

class _ConceptStage extends StatelessWidget {
  const _ConceptStage({
    required this.lesson,
    required this.onNext,
    super.key,
  });

  final Lesson lesson;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        SceneCard(scene: lesson.scene),
        const SizedBox(height: 24),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.ink, width: 3),
            ),
            child: Text(
              lesson.keyword,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.ink),
            ),
          ),
        ),
        const SizedBox(height: 26),
        _LessonCompass(lesson: lesson),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: onNext,
          icon: const Icon(Icons.visibility_rounded),
          label: const Text('See use'),
        ),
      ],
    );
  }
}

class _MeaningStage extends StatelessWidget {
  const _MeaningStage({
    required this.lesson,
    required this.revealed,
    required this.onReveal,
    required this.onNext,
    super.key,
  });

  final Lesson lesson;
  final bool revealed;
  final VoidCallback onReveal;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        SceneCard(scene: lesson.scene),
        const SizedBox(height: 18),
        _MeaningMap(lesson: lesson, revealed: revealed),
        if (revealed) ...[
          const SizedBox(height: 18),
          _StoryStrip(lesson: lesson),
        ],
        const SizedBox(height: 24),
        if (!revealed)
          FilledButton.icon(
            onPressed: onReveal,
            icon: const Icon(Icons.touch_app_rounded),
            label: const Text('Reveal'),
          )
        else
          FilledButton.icon(
            onPressed: onNext,
            icon: const Icon(Icons.extension_rounded),
            label: const Text('Practice'),
          ),
      ],
    );
  }
}

class _LessonCompass extends StatelessWidget {
  const _LessonCompass({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _CompassRow(
              icon: Icons.image_search_rounded,
              label: 'Meaning',
              value: lesson.focus,
              color: lesson.scene.color,
            ),
            const SizedBox(height: 10),
            _CompassRow(
              icon: Icons.schema_rounded,
              label: 'Pattern',
              value: lesson.pattern,
              color: AppTheme.coral,
            ),
            const SizedBox(height: 10),
            _CompassRow(
              icon: Icons.chat_bubble_rounded,
              label: 'Use',
              value: lesson.usage,
              color: AppTheme.teal,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompassRow extends StatelessWidget {
  const _CompassRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
              Text(value, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _MeaningMap extends StatelessWidget {
  const _MeaningMap({
    required this.lesson,
    required this.revealed,
  });

  final Lesson lesson;
  final bool revealed;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _MapNode(
                    icon: lesson.scene.icon,
                    label: 'Image',
                    color: lesson.scene.color),
                const Icon(Icons.arrow_forward_rounded, size: 32),
                _MapNode(
                    icon: Icons.abc_rounded,
                    label: lesson.keyword,
                    color: AppTheme.gold),
              ],
            ),
            const SizedBox(height: 18),
            AnimatedOpacity(
              opacity: revealed ? 1 : 0.18,
              duration: const Duration(milliseconds: 250),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: revealed
                      ? AppTheme.mint.withValues(alpha: 0.35)
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  revealed ? lesson.usage : 'Tap reveal',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryStrip extends StatelessWidget {
  const _StoryStrip({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_stories_rounded, color: AppTheme.coral),
                const SizedBox(width: 8),
                Text('Mini story',
                    style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < lesson.storyBeats.length; i++) ...[
              _StoryBeatTile(
                number: i + 1,
                text: lesson.storyBeats[i],
                color: i == 0
                    ? lesson.scene.color
                    : i == 1
                        ? AppTheme.gold
                        : AppTheme.teal,
              ),
              if (i + 1 < lesson.storyBeats.length) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _StoryBeatTile extends StatelessWidget {
  const _StoryBeatTile({
    required this.number,
    required this.text,
    required this.color,
  });

  final int number;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.55), width: 2),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: color,
            foregroundColor: Colors.white,
            child: Text(
              '$number',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}

class _MapNode extends StatelessWidget {
  const _MapNode({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 102,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppTheme.ink, width: 3),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 34),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }
}

class _PracticeStage extends StatelessWidget {
  const _PracticeStage({
    required this.lesson,
    required this.question,
    required this.questionNumber,
    required this.totalQuestions,
    required this.selectedChoice,
    required this.selectedTiles,
    required this.availableTiles,
    required this.tracePoints,
    required this.answerChecked,
    required this.lastAnswerCorrect,
    required this.usedRetry,
    required this.onChoice,
    required this.onTileSelected,
    required this.onTileRemoved,
    required this.onTraceChanged,
    required this.onClearTrace,
    required this.onCheck,
    required this.onNext,
    super.key,
  });

  final Lesson lesson;
  final ExerciseQuestion question;
  final int questionNumber;
  final int totalQuestions;
  final String? selectedChoice;
  final List<String> selectedTiles;
  final List<String> availableTiles;
  final List<Offset> tracePoints;
  final bool answerChecked;
  final bool lastAnswerCorrect;
  final bool usedRetry;
  final ValueChanged<String>? onChoice;
  final ValueChanged<String>? onTileSelected;
  final ValueChanged<String>? onTileRemoved;
  final ValueChanged<List<Offset>>? onTraceChanged;
  final VoidCallback? onClearTrace;
  final VoidCallback? onCheck;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: questionNumber / totalQuestions,
                  minHeight: 14,
                  color: lesson.scene.color,
                  backgroundColor: AppTheme.ink.withValues(alpha: 0.1),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text('$questionNumber/$totalQuestions',
                style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 18),
        SceneCard(scene: lesson.scene, compact: true),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(question.prompt,
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 18),
                _exerciseWidget(context),
                if (usedRetry && !answerChecked) ...[
                  const SizedBox(height: 14),
                  const _FeedbackBanner(
                    icon: Icons.replay_rounded,
                    label: 'Try once more',
                    color: AppTheme.gold,
                  ),
                ],
                if (answerChecked) ...[
                  const SizedBox(height: 14),
                  _FeedbackBanner(
                    icon: lastAnswerCorrect
                        ? Icons.check_circle_rounded
                        : Icons.info_rounded,
                    label: lastAnswerCorrect
                        ? 'Correct'
                        : 'Correct answer: ${question.answerLabel}',
                    detail: question.explanation,
                    color: lastAnswerCorrect ? AppTheme.teal : AppTheme.coral,
                  ),
                ],
                const SizedBox(height: 18),
                if (!answerChecked)
                  FilledButton.icon(
                    onPressed: onCheck,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Check'),
                  )
                else
                  FilledButton.icon(
                    onPressed: onNext,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(
                        questionNumber == totalQuestions ? 'Score' : 'Next'),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _exerciseWidget(BuildContext context) {
    return switch (question.type) {
      ExerciseType.match || ExerciseType.fillBlank => _ChoiceExercise(
          options: question.options,
          selected: selectedChoice,
          onSelected: onChoice,
        ),
      ExerciseType.scenarioReply => _ScenarioReplyExercise(
          prompt: question.prompt,
          options: question.options,
          selected: selectedChoice,
          onSelected: onChoice,
        ),
      ExerciseType.dragDrop ||
      ExerciseType.arrangeSentence =>
        _TileOrderExercise(
          selectedTiles: selectedTiles,
          availableTiles: availableTiles,
          onTileSelected: onTileSelected,
          onTileRemoved: onTileRemoved,
        ),
      ExerciseType.storySequence => _StorySequenceExercise(
          selectedTiles: selectedTiles,
          availableTiles: availableTiles,
          onTileSelected: onTileSelected,
          onTileRemoved: onTileRemoved,
        ),
      ExerciseType.trace => _TraceExercise(
          text: question.correctText,
          points: tracePoints,
          answerChecked: answerChecked,
          onTraceChanged: onTraceChanged,
          onClear: onClearTrace,
        ),
    };
  }
}

class _ChoiceExercise extends StatelessWidget {
  const _ChoiceExercise({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final String? selected;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final option in options)
          ChoiceChip(
            label: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Text(option,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)),
            ),
            selected: selected == option,
            onSelected: onSelected == null ? null : (_) => onSelected!(option),
            selectedColor: AppTheme.gold,
            backgroundColor: Colors.white,
            side: const BorderSide(color: AppTheme.ink, width: 2),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
      ],
    );
  }
}

class _ScenarioReplyExercise extends StatelessWidget {
  const _ScenarioReplyExercise({
    required this.prompt,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String prompt;
  final List<String> options;
  final String? selected;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.blue.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppTheme.blue.withValues(alpha: 0.45),
              width: 2,
            ),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppTheme.blue,
                foregroundColor: Colors.white,
                child: Icon(Icons.support_agent_rounded),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  prompt,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final option in options) ...[
          _ReplyOption(
            label: option,
            selected: selected == option,
            onTap: onSelected == null ? null : () => onSelected!(option),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _ReplyOption extends StatelessWidget {
  const _ReplyOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTheme.teal : AppTheme.ink;
    return Material(
      color: selected ? AppTheme.mint.withValues(alpha: 0.26) : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color, width: selected ? 3 : 2),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.chat_bubble_outline_rounded,
                color: color,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StorySequenceExercise extends StatelessWidget {
  const _StorySequenceExercise({
    required this.selectedTiles,
    required this.availableTiles,
    required this.onTileSelected,
    required this.onTileRemoved,
  });

  final List<String> selectedTiles;
  final List<String> availableTiles;
  final ValueChanged<String>? onTileSelected;
  final ValueChanged<String>? onTileRemoved;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_stories_rounded, color: AppTheme.coral),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Beginning -> middle -> end',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _TileOrderExercise(
          selectedTiles: selectedTiles,
          availableTiles: availableTiles,
          onTileSelected: onTileSelected,
          onTileRemoved: onTileRemoved,
        ),
      ],
    );
  }
}

class _TileOrderExercise extends StatelessWidget {
  const _TileOrderExercise({
    required this.selectedTiles,
    required this.availableTiles,
    required this.onTileSelected,
    required this.onTileRemoved,
  });

  final List<String> selectedTiles;
  final List<String> availableTiles;
  final ValueChanged<String>? onTileSelected;
  final ValueChanged<String>? onTileRemoved;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 92),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.mint.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.teal, width: 2),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (selectedTiles.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(14),
                  child: Text('Tap tiles in order',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              for (final tile in selectedTiles)
                _WordTile(
                  label: tile,
                  color: AppTheme.teal,
                  onTap:
                      onTileRemoved == null ? null : () => onTileRemoved!(tile),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tile in availableTiles)
                  _WordTile(
                    label: tile,
                    color: _tileColor(tile),
                    onTap: onTileSelected == null
                        ? null
                        : () => onTileSelected!(tile),
                  ),
              ],
            ),
            if (selectedTiles.isEmpty && availableTiles.isNotEmpty)
              const Positioned(
                right: 16,
                top: -12,
                child: ShadowHandGuide(
                  begin: Offset(0, 44),
                  end: Offset(-58, -56),
                  dragTrail: true,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Color _tileColor(String tile) {
    final cleaned = tile.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    if (const {'a', 'an', 'the'}.contains(cleaned)) return AppTheme.gold;
    if (const {'is', 'are', 'am', 'can'}.contains(cleaned)) {
      return AppTheme.coral;
    }
    if (const {'where', 'what', 'are', 'please', 'thank'}.contains(cleaned)) {
      return AppTheme.blue;
    }
    return AppTheme.ink;
  }
}

class _WordTile extends StatelessWidget {
  const _WordTile({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Text(
            label,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
          ),
        ),
      ),
    );
  }
}

class AccuracyCoach {
  const AccuracyCoach._();

  static bool matchesText(String? selected, String correct) {
    if (selected == null) return false;
    return normalize(selected) == normalize(correct);
  }

  static bool matchesOrder(List<String> selected, List<String> correct) {
    if (selected.length != correct.length) return false;
    for (var i = 0; i < selected.length; i++) {
      if (normalize(selected[i]) != normalize(correct[i])) return false;
    }
    return true;
  }

  static String normalize(String value) {
    return value.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  }
}

class TraceEvaluation {
  const TraceEvaluation({
    required this.message,
    required this.progress,
    required this.canSubmit,
    required this.isCorrect,
    required this.icon,
    required this.color,
  });

  final String message;
  final double progress;
  final bool canSubmit;
  final bool isCorrect;
  final IconData icon;
  final Color color;
}

class TraceCoach {
  static TraceEvaluation evaluate(String text, List<Offset> points) {
    if (points.isEmpty) {
      return const TraceEvaluation(
        message: 'Trace over the pale shape.',
        progress: 0,
        canSubmit: false,
        isCorrect: false,
        icon: Icons.touch_app_rounded,
        color: AppTheme.blue,
      );
    }
    if (points.length < 8) {
      return const TraceEvaluation(
        message: 'Keep going. Cover more of the shape.',
        progress: 0.20,
        canSubmit: false,
        isCorrect: false,
        icon: Icons.more_horiz_rounded,
        color: AppTheme.gold,
      );
    }

    final bounds = _bounds(points);
    final width = bounds.width;
    final height = bounds.height;
    final areaScore =
        ((width / 90).clamp(0.0, 1.0) + (height / 110).clamp(0.0, 1.0)) / 2;

    if (height < 90) {
      return TraceEvaluation(
        message: 'Make the shape taller.',
        progress: math.max(0.32, areaScore * 0.6),
        canSubmit: true,
        isCorrect: false,
        icon: Icons.height_rounded,
        color: AppTheme.coral,
      );
    }
    if (width < 55 && text.length <= 1) {
      return TraceEvaluation(
        message: 'Make it wider. Reach both sides.',
        progress: math.max(0.42, areaScore * 0.7),
        canSubmit: true,
        isCorrect: false,
        icon: Icons.swap_horiz_rounded,
        color: AppTheme.coral,
      );
    }
    if (text.toUpperCase() == 'A') {
      final aCheck = _evaluateA(points, bounds);
      if (aCheck != null) return aCheck;
    }
    if (text.toUpperCase() == 'B') {
      final bCheck = _evaluateB(points, bounds);
      if (bCheck != null) return bCheck;
    }
    if (text.toUpperCase() == 'M') {
      final mCheck = _evaluateM(points, bounds);
      if (mCheck != null) return mCheck;
    }
    if (text.toUpperCase() == 'S') {
      final sCheck = _evaluateS(points, bounds);
      if (sCheck != null) return sCheck;
    }
    if (_wildJumpRatio(points) > 0.40) {
      return const TraceEvaluation(
        message: 'Slow down and stay near the shape.',
        progress: 0.62,
        canSubmit: true,
        isCorrect: false,
        icon: Icons.speed_rounded,
        color: AppTheme.coral,
      );
    }
    return const TraceEvaluation(
      message: 'Good shape. Ready to check.',
      progress: 1,
      canSubmit: true,
      isCorrect: true,
      icon: Icons.check_circle_rounded,
      color: AppTheme.teal,
    );
  }

  static Rect _bounds(List<Offset> points) {
    var left = points.first.dx;
    var right = points.first.dx;
    var top = points.first.dy;
    var bottom = points.first.dy;
    for (final point in points.skip(1)) {
      left = math.min(left, point.dx);
      right = math.max(right, point.dx);
      top = math.min(top, point.dy);
      bottom = math.max(bottom, point.dy);
    }
    return Rect.fromLTRB(left, top, right, bottom);
  }

  static TraceEvaluation? _evaluateA(List<Offset> points, Rect bounds) {
    final hasApex = _hasPointInZone(points, bounds, 0.38, 0.62, 0.0, 0.24);
    if (!hasApex) {
      return const TraceEvaluation(
        message: 'Start A at the top point.',
        progress: 0.48,
        canSubmit: true,
        isCorrect: false,
        icon: Icons.change_history_rounded,
        color: AppTheme.coral,
      );
    }
    final hasLeftFoot = _hasPointInZone(points, bounds, 0.0, 0.32, 0.72, 1.0);
    final hasRightFoot = _hasPointInZone(points, bounds, 0.68, 1.0, 0.72, 1.0);
    if (!hasLeftFoot || !hasRightFoot) {
      return const TraceEvaluation(
        message: 'A needs two legs that reach both bottom corners.',
        progress: 0.58,
        canSubmit: true,
        isCorrect: false,
        icon: Icons.architecture_rounded,
        color: AppTheme.coral,
      );
    }
    if (!_hasSlantedStroke(points, bounds, leftLeg: true)) {
      return const TraceEvaluation(
        message: 'Draw the left slanted leg of A.',
        progress: 0.62,
        canSubmit: true,
        isCorrect: false,
        icon: Icons.trending_up_rounded,
        color: AppTheme.coral,
      );
    }
    if (!_hasSlantedStroke(points, bounds, leftLeg: false)) {
      return const TraceEvaluation(
        message: 'Draw the right slanted leg of A.',
        progress: 0.68,
        canSubmit: true,
        isCorrect: false,
        icon: Icons.trending_down_rounded,
        color: AppTheme.coral,
      );
    }
    if (!_hasMiddleCross(points, bounds)) {
      return const TraceEvaluation(
        message: 'Add the middle line across A.',
        progress: 0.78,
        canSubmit: true,
        isCorrect: false,
        icon: Icons.horizontal_rule_rounded,
        color: AppTheme.coral,
      );
    }
    return null;
  }

  static bool _hasMiddleCross(List<Offset> points, Rect bounds) {
    final middle = bounds.top + bounds.height * 0.55;
    final band = bounds.height * 0.14;
    final middlePoints =
        points.where((point) => (point.dy - middle).abs() <= band).toList();
    if (middlePoints.length < 3) return false;
    final left = middlePoints.map((point) => point.dx).reduce(math.min);
    final right = middlePoints.map((point) => point.dx).reduce(math.max);
    return right - left > bounds.width * 0.45;
  }

  static bool _hasSlantedStroke(
    List<Offset> points,
    Rect bounds, {
    required bool leftLeg,
  }) {
    final yBands = <int>{};
    var hasTop = false;
    var hasMiddle = false;
    var hasBottom = false;
    for (final point in points) {
      final yRatio = ((point.dy - bounds.top) / bounds.height).clamp(0.0, 1.0);
      final expectedXRatio =
          leftLeg ? 0.50 - yRatio * 0.42 : 0.50 + yRatio * 0.42;
      final xRatio = ((point.dx - bounds.left) / bounds.width).clamp(0.0, 1.0);
      final tolerance = yRatio < 0.20 ? 0.16 : 0.12;
      if ((xRatio - expectedXRatio).abs() <= tolerance) {
        yBands.add((yRatio * 5).floor().clamp(0, 4));
        hasTop = hasTop || yRatio <= 0.28;
        hasMiddle = hasMiddle || (yRatio >= 0.36 && yRatio <= 0.68);
        hasBottom = hasBottom || yRatio >= 0.74;
      }
    }
    return yBands.length >= 4 && hasTop && hasMiddle && hasBottom;
  }

  static TraceEvaluation? _evaluateB(List<Offset> points, Rect bounds) {
    if (!_hasVerticalBand(
      points,
      bounds,
      minX: bounds.left,
      maxX: bounds.left + bounds.width * 0.28,
      minYSpanRatio: 0.62,
      minPoints: 4,
    )) {
      return const TraceEvaluation(
        message: 'Start B with a tall left line.',
        progress: 0.48,
        canSubmit: true,
        isCorrect: false,
        icon: Icons.vertical_align_bottom_rounded,
        color: AppTheme.coral,
      );
    }
    if (!_hasRightBowl(points, bounds, upper: true)) {
      return const TraceEvaluation(
        message: 'Add the top round part of B.',
        progress: 0.60,
        canSubmit: true,
        isCorrect: false,
        icon: Icons.rounded_corner_rounded,
        color: AppTheme.coral,
      );
    }
    if (!_hasRightBowl(points, bounds, upper: false)) {
      return const TraceEvaluation(
        message: 'Add the bottom round part of B.',
        progress: 0.72,
        canSubmit: true,
        isCorrect: false,
        icon: Icons.rounded_corner_rounded,
        color: AppTheme.coral,
      );
    }
    if (!_hasMiddleJoin(points, bounds)) {
      return const TraceEvaluation(
        message: 'Bring B back to the middle line.',
        progress: 0.78,
        canSubmit: true,
        isCorrect: false,
        icon: Icons.keyboard_return_rounded,
        color: AppTheme.coral,
      );
    }
    return null;
  }

  static TraceEvaluation? _evaluateM(List<Offset> points, Rect bounds) {
    final leftStem = _hasVerticalBand(
      points,
      bounds,
      minX: bounds.left,
      maxX: bounds.left + bounds.width * 0.30,
      minYSpanRatio: 0.55,
      minPoints: 3,
    );
    final rightStem = _hasVerticalBand(
      points,
      bounds,
      minX: bounds.right - bounds.width * 0.30,
      maxX: bounds.right,
      minYSpanRatio: 0.55,
      minPoints: 3,
    );
    if (!leftStem || !rightStem) {
      return const TraceEvaluation(
        message: 'M needs tall lines on both sides.',
        progress: 0.62,
        canSubmit: true,
        isCorrect: false,
        icon: Icons.height_rounded,
        color: AppTheme.coral,
      );
    }
    final middleTop = points.where((point) =>
        point.dx > bounds.left + bounds.width * 0.30 &&
        point.dx < bounds.right - bounds.width * 0.30 &&
        point.dy < bounds.top + bounds.height * 0.45);
    if (middleTop.isEmpty) {
      return const TraceEvaluation(
        message: 'Add the middle point of M.',
        progress: 0.76,
        canSubmit: true,
        isCorrect: false,
        icon: Icons.change_history_rounded,
        color: AppTheme.coral,
      );
    }
    return null;
  }

  static TraceEvaluation? _evaluateS(List<Offset> points, Rect bounds) {
    final hasTopLeft = _hasPointInZone(points, bounds, 0.0, 0.45, 0.0, 0.35);
    final hasMiddle = _hasPointInZone(points, bounds, 0.25, 0.75, 0.35, 0.65);
    final hasBottomRight =
        _hasPointInZone(points, bounds, 0.55, 1.0, 0.65, 1.0);
    if (!hasTopLeft || !hasMiddle || !hasBottomRight) {
      return const TraceEvaluation(
        message: 'S needs top, middle, and bottom curves.',
        progress: 0.68,
        canSubmit: true,
        isCorrect: false,
        icon: Icons.route_rounded,
        color: AppTheme.coral,
      );
    }
    return null;
  }

  static bool _hasVerticalBand(
    List<Offset> points,
    Rect bounds, {
    required double minX,
    required double maxX,
    required double minYSpanRatio,
    required int minPoints,
  }) {
    final bandPoints =
        points.where((point) => point.dx >= minX && point.dx <= maxX).toList();
    if (bandPoints.length < minPoints) return false;
    final top = bandPoints.map((point) => point.dy).reduce(math.min);
    final bottom = bandPoints.map((point) => point.dy).reduce(math.max);
    return bottom - top >= bounds.height * minYSpanRatio;
  }

  static bool _hasRightBowl(
    List<Offset> points,
    Rect bounds, {
    required bool upper,
  }) {
    final yMin = upper ? bounds.top : bounds.top + bounds.height * 0.48;
    final yMax = upper ? bounds.top + bounds.height * 0.54 : bounds.bottom;
    final bowlPoints = points
        .where((point) =>
            point.dy >= yMin &&
            point.dy <= yMax &&
            point.dx >= bounds.left + bounds.width * 0.45)
        .toList();
    if (bowlPoints.length < 3) return false;
    final maxX = bowlPoints.map((point) => point.dx).reduce(math.max);
    return maxX >= bounds.left + bounds.width * 0.72;
  }

  static bool _hasMiddleJoin(List<Offset> points, Rect bounds) {
    final middle = bounds.top + bounds.height * 0.52;
    final band = bounds.height * 0.12;
    final middlePoints =
        points.where((point) => (point.dy - middle).abs() <= band).toList();
    if (middlePoints.length < 3) return false;
    final minX = middlePoints.map((point) => point.dx).reduce(math.min);
    final maxX = middlePoints.map((point) => point.dx).reduce(math.max);
    return minX <= bounds.left + bounds.width * 0.34 &&
        maxX >= bounds.left + bounds.width * 0.58;
  }

  static bool _hasPointInZone(
    List<Offset> points,
    Rect bounds,
    double xStart,
    double xEnd,
    double yStart,
    double yEnd,
  ) {
    return points.any((point) =>
        point.dx >= bounds.left + bounds.width * xStart &&
        point.dx <= bounds.left + bounds.width * xEnd &&
        point.dy >= bounds.top + bounds.height * yStart &&
        point.dy <= bounds.top + bounds.height * yEnd);
  }

  static double _wildJumpRatio(List<Offset> points) {
    if (points.length < 2) return 0;
    var wild = 0;
    for (var i = 1; i < points.length; i++) {
      if ((points[i] - points[i - 1]).distance > 72) wild += 1;
    }
    return wild / (points.length - 1);
  }
}

class _TraceExercise extends StatefulWidget {
  const _TraceExercise({
    required this.text,
    required this.points,
    required this.answerChecked,
    required this.onTraceChanged,
    required this.onClear,
  });

  final String text;
  final List<Offset> points;
  final bool answerChecked;
  final ValueChanged<List<Offset>>? onTraceChanged;
  final VoidCallback? onClear;

  @override
  State<_TraceExercise> createState() => _TraceExerciseState();
}

class _TraceExerciseState extends State<_TraceExercise> {
  late List<Offset> localPoints;
  late TraceEvaluation evaluation;

  @override
  void initState() {
    super.initState();
    localPoints = List<Offset>.of(widget.points);
    evaluation = TraceCoach.evaluate(widget.text, localPoints);
  }

  @override
  void didUpdateWidget(covariant _TraceExercise oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text ||
        (widget.points.isEmpty && localPoints.isNotEmpty)) {
      localPoints = List<Offset>.of(widget.points);
      evaluation = TraceCoach.evaluate(widget.text, localPoints);
    }
  }

  void _addPoint(Offset point) {
    if (widget.onTraceChanged == null) return;
    if (localPoints.isNotEmpty && (localPoints.last - point).distance < 3.5) {
      return;
    }
    setState(() {
      localPoints.add(point);
      if (localPoints.length % 3 == 0) {
        evaluation = TraceCoach.evaluate(widget.text, localPoints);
      }
    });
  }

  void _commitStroke() {
    if (widget.onTraceChanged == null) return;
    evaluation = TraceCoach.evaluate(widget.text, localPoints);
    widget.onTraceChanged!(List<Offset>.of(localPoints));
    if (mounted) setState(() {});
  }

  void _clear() {
    setState(() {
      localPoints = <Offset>[];
      evaluation = TraceCoach.evaluate(widget.text, localPoints);
    });
    widget.onClear?.call();
    widget.onTraceChanged?.call(const <Offset>[]);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onPanStart: widget.onTraceChanged == null
              ? null
              : (details) => _addPoint(details.localPosition),
          onPanUpdate: widget.onTraceChanged == null
              ? null
              : (details) => _addPoint(details.localPosition),
          onPanEnd:
              widget.onTraceChanged == null ? null : (_) => _commitStroke(),
          onPanCancel: widget.onTraceChanged == null ? null : _commitStroke,
          child: RepaintBoundary(
            child: Stack(
              children: [
                CustomPaint(
                  foregroundPainter:
                      TracePainter(text: widget.text, points: localPoints),
                  child: Container(
                    height: 220,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppTheme.ink, width: 3),
                    ),
                  ),
                ),
                if (localPoints.isEmpty && !widget.answerChecked)
                  const Positioned(
                    left: 118,
                    top: 56,
                    child: ShadowHandGuide(
                      begin: Offset(0, 0),
                      end: Offset(54, 92),
                      dragTrail: true,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (!widget.answerChecked) ...[
          _TraceCoachBanner(evaluation: evaluation),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: widget.onClear == null ? null : _clear,
            icon: const Icon(Icons.cleaning_services_rounded),
            label: const Text('Clear'),
          ),
        ],
      ],
    );
  }
}

class _TraceCoachBanner extends StatelessWidget {
  const _TraceCoachBanner({required this.evaluation});

  final TraceEvaluation evaluation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: evaluation.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: evaluation.color, width: 2),
      ),
      child: Row(
        children: [
          Icon(evaluation.icon, color: evaluation.color, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(evaluation.message,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: evaluation.progress,
                    minHeight: 8,
                    color: evaluation.color,
                    backgroundColor: evaluation.color.withValues(alpha: 0.18),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TracePainter extends CustomPainter {
  TracePainter({required this.text, required this.points});

  final String text;
  final List<Offset> points;

  @override
  void paint(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: AppTheme.ink.withValues(alpha: 0.16),
          fontSize: text.length <= 1 ? 150 : 76,
          fontWeight: FontWeight.w900,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);
    textPainter.paint(
      canvas,
      Offset((size.width - textPainter.width) / 2,
          (size.height - textPainter.height) / 2),
    );

    final paint = Paint()
      ..color = AppTheme.coral
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;
    if (points.length > 1) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    } else {
      canvas.drawPoints(ui.PointMode.points, points, paint);
    }
  }

  @override
  bool shouldRepaint(covariant TracePainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.text != text;
  }
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({
    required this.icon,
    required this.label,
    required this.color,
    this.detail,
  });

  final IconData icon;
  final String label;
  final Color color;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.titleMedium),
                if (detail != null) ...[
                  const SizedBox(height: 4),
                  Text(detail!, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ScoreScreen extends StatelessWidget {
  const ScoreScreen({
    required this.lesson,
    required this.state,
    required this.result,
    required this.correctAnswers,
    required this.totalQuestions,
    super.key,
  });

  final Lesson lesson;
  final AppState state;
  final LessonResult result;
  final int correctAnswers;
  final int totalQuestions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 20),
            RewardVisual(passed: result.passed),
            const SizedBox(height: 24),
            Text(
              result.passed ? 'Lesson complete' : 'Try again',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 10),
            Text(
              '$correctAnswers/$totalQuestions correct',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    _ScoreRow(
                        icon: Icons.percent_rounded,
                        label: 'Accuracy',
                        value: '${result.accuracy}%'),
                    const Divider(height: 24),
                    _ScoreRow(
                        icon: Icons.stars_rounded,
                        label: 'Points earned',
                        value: '+${result.pointsEarned}'),
                    const Divider(height: 24),
                    _ScoreRow(
                        icon: Icons.lock_open_rounded,
                        label: 'Unlock',
                        value: result.passed ? 'Next lesson' : 'Retry needed'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            if (result.passed && result.nextLesson != null)
              FilledButton.icon(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        LessonScreen(lesson: result.nextLesson!, state: state),
                  ),
                ),
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Next lesson'),
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => LessonScreen(lesson: lesson, state: state),
                ),
              ),
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Restart lesson'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () =>
                  Navigator.popUntil(context, (route) => route.isFirst),
              icon: const Icon(Icons.home_rounded),
              label: const Text('Home'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 30, color: AppTheme.teal),
        const SizedBox(width: 12),
        Expanded(
            child: Text(label, style: Theme.of(context).textTheme.titleMedium)),
        Text(value, style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }
}

class RewardVisual extends StatelessWidget {
  const RewardVisual({required this.passed, super.key});

  final bool passed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 190,
        height: 190,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color:
              passed ? AppTheme.gold : AppTheme.coral.withValues(alpha: 0.18),
          border: Border.all(color: AppTheme.ink, width: 4),
        ),
        child: Icon(
          passed ? Icons.emoji_events_rounded : Icons.refresh_rounded,
          size: 92,
          color: passed ? AppTheme.ink : AppTheme.coral,
        ),
      ),
    );
  }
}

class ScenePicture extends StatelessWidget {
  const ScenePicture({
    required this.scene,
    required this.size,
    required this.compact,
    super.key,
  });

  final SceneSpec scene;
  final double size;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(compact ? 24 : 32),
        border: Border.all(color: AppTheme.ink, width: 3),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: ScenePicturePainter(color: scene.color),
            ),
          ),
          Positioned.fill(
            child: Center(
              child: Container(
                width: size * 0.54,
                height: size * 0.54,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(size * 0.18),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.ink.withValues(alpha: 0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  scene.icon,
                  color: scene.color,
                  size: compact ? 38 : 58,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ScenePicturePainter extends CustomPainter {
  const ScenePicturePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.28),
          const Color(0xFFE9FAFF),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);

    final sun = Paint()..color = AppTheme.gold;
    canvas.drawCircle(
        Offset(size.width * 0.78, size.height * 0.22), size.width * 0.12, sun);

    final cloud = Paint()..color = Colors.white.withValues(alpha: 0.88);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.10, size.height * 0.20, size.width * 0.40,
            size.height * 0.14),
        const Radius.circular(99),
      ),
      cloud,
    );
    canvas.drawCircle(Offset(size.width * 0.24, size.height * 0.20),
        size.width * 0.11, cloud);
    canvas.drawCircle(Offset(size.width * 0.38, size.height * 0.18),
        size.width * 0.13, cloud);

    final ground = Paint()..color = AppTheme.mint.withValues(alpha: 0.72);
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.68)
        ..quadraticBezierTo(size.width * 0.24, size.height * 0.58,
            size.width * 0.48, size.height * 0.68)
        ..quadraticBezierTo(size.width * 0.76, size.height * 0.78, size.width,
            size.height * 0.62)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      ground,
    );

    final path = Paint()
      ..color = const Color(0xFFFFE2A8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.16
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(size.width * 0.18, size.height)
        ..quadraticBezierTo(size.width * 0.52, size.height * 0.74,
            size.width * 0.42, size.height * 0.46)
        ..quadraticBezierTo(size.width * 0.62, size.height * 0.30,
            size.width * 0.88, size.height * 0.38),
      path,
    );
  }

  @override
  bool shouldRepaint(covariant ScenePicturePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class SceneCard extends StatefulWidget {
  const SceneCard({
    required this.scene,
    this.compact = false,
    super.key,
  });

  final SceneSpec scene;
  final bool compact;

  @override
  State<SceneCard> createState() => _SceneCardState();
}

class _SceneCardState extends State<SceneCard> {
  bool explored = false;

  @override
  Widget build(BuildContext context) {
    final compact = widget.compact;
    final scene = widget.scene;
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => setState(() => explored = !explored),
      child: Card(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: double.infinity,
          padding: EdgeInsets.all(compact ? 14 : 20),
          decoration: BoxDecoration(
            color: explored
                ? scene.color.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              AnimatedScale(
                scale: explored ? 1.08 : 1,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ScenePicture(
                      scene: scene,
                      size: compact ? 86 : 128,
                      compact: compact,
                    ),
                    if (explored)
                      Positioned(
                        top: -10,
                        right: -10,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppTheme.gold,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.auto_awesome_rounded,
                              size: 18, color: AppTheme.ink),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(scene.title,
                        style: compact
                            ? Theme.of(context).textTheme.titleLarge
                            : Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 6),
                    Text(scene.caption,
                        style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: Text(
                        explored ? 'Seen in picture' : 'Tap picture',
                        key: ValueKey(explored),
                        style: TextStyle(
                          color: explored ? scene.color : AppTheme.ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
