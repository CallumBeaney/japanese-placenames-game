import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import './answer_result_dialog.dart';
import './manager.dart';
import './location_map.dart';
import './placenames.dart';
import './settings_dialog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // CanvasKit can't use system CJK fonts; wait for the bundled faces so the
  // first paint doesn't flash tofu while a fallback resolves.
  final loader = FontLoader('NotoSansJP')
    ..addFont(rootBundle.load('fonts/NotoSansJP-Regular.ttf'))
    ..addFont(rootBundle.load('fonts/NotoSansJP-Bold.ttf'));
  await loader.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      lazy: false,
      create: (_) => Manager(sourceLocations: placenames),
      child: MaterialApp(
        title: '発音地獄',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: .fromSeed(
            seedColor: Colors.grey,
            dynamicSchemeVariant: .monochrome,
          ),
          fontFamily: 'NotoSansJP',
        ),
        home: const MyHomePage(title: '発音地獄ゲーム'),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showResultModal(BuildContext context, Manager cubit) {
    final location = cubit.state.currentLocation;
    if (location == null) return;

    final isCorrect = cubit.answerCorrect();
    final userAnswer = List.generate(
      cubit.state.readingGroups.length,
      (i) => cubit.state.selectedReadings[i] ?? '',
    ).join();

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: '回答結果',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 350),
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
      pageBuilder: (dialogContext, animation, secondaryAnimation) =>
          AnswerResultDialog(
            location: location,
            isCorrect: isCorrect,
            userAnswer: userAnswer,
            onNext: () {
              Navigator.of(dialogContext).pop();
              cubit.nextLocation(isCorrect);
            },
          ),
    );
  }

  void _showSettingsModal(BuildContext context) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '設定',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 250),
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
      pageBuilder: (dialogContext, animation, secondaryAnimation) =>
          const SettingsDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<Manager>();
    final readingGroups = cubit.state.readingGroups;
    final allSelected =
        readingGroups.isNotEmpty &&
        cubit.state.selectedReadings.length == readingGroups.length;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isNarrow =
        screenWidth < 600 ||
        (readingGroups.isNotEmpty && screenWidth / readingGroups.length < 200);

    return BlocListener<Manager, ManagerState>(
      listenWhen: (previous, current) =>
          previous.currentLocation != current.currentLocation,
      listener: (context, state) {
        if (_scrollController.hasClients && _scrollController.offset > 0) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeInOutQuad,
          );
        }
      },
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: const .fromHeight(kToolbarHeight / 2),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => _showSettingsModal(context),
              child: AppBar(
                toolbarHeight: kToolbarHeight / 2,
                backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                title: Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            const Divider(height: 0.9, thickness: 0.6, color: Colors.black),
            SizedBox(
              height: kToolbarHeight / 2,
              child: Padding(
                padding: const .symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    if (cubit.state.correctCount > 0)
                      Row(
                        mainAxisSize: .min,
                        crossAxisAlignment: .center,
                        children: [
                          const Icon(CupertinoIcons.circle, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            '${cubit.state.correctCount}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    if (cubit.state.incorrectCount > 0)
                      Row(
                        mainAxisSize: .min,
                        crossAxisAlignment: .center,
                        children: [
                          Text(
                            '${cubit.state.incorrectCount}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(width: 4),
                          const Icon(CupertinoIcons.xmark, size: 14),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, thickness: 0.7, color: Colors.black),
            LocationMap(
              location: cubit.state.currentLocation,
              difficulty: cubit.state.difficulty,
            ),
            const Divider(height: 1, thickness: 0.7, color: Colors.black),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    controller: _scrollController,
                    padding: const .symmetric(horizontal: 16, vertical: 12),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth - 32,
                        minHeight: (constraints.maxHeight - 24).clamp(
                          0.0,
                          .infinity,
                        ),
                      ),
                      child: Center(
                        child: isNarrow
                            ? Column(
                                mainAxisSize: .min,
                                children: [
                                  for (final (index, group)
                                      in readingGroups.indexed) ...[
                                    KanaGroup(
                                      kanji: group.kanji,
                                      options: group.options,
                                      selected:
                                          cubit.state.selectedReadings[index],
                                      onSelected: (reading) =>
                                          cubit.selectReading(index, reading),
                                      horizontal: true,
                                    ),
                                    if (index < readingGroups.length - 1)
                                      const Divider(),
                                  ],
                                ],
                              )
                            : Table(
                                defaultVerticalAlignment: .top,
                                border: .symmetric(
                                  inside: BorderSide(
                                    color: Theme.of(context).dividerColor,
                                  ),
                                ),
                                children: [
                                  TableRow(
                                    children: [
                                      for (final (index, group)
                                          in readingGroups.indexed)
                                        KanaGroup(
                                          kanji: group.kanji,
                                          options: group.options,
                                          selected: cubit
                                              .state
                                              .selectedReadings[index],
                                          onSelected: (reading) => cubit
                                              .selectReading(index, reading),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 1, thickness: 0.7, color: Colors.black),
            SafeArea(
              top: false,
              child: Padding(
                padding: const .symmetric(horizontal: 16, vertical: 16),
                child: SizedBox(
                  width: .infinity,
                  child: Stack(
                    alignment: .center,
                    children: [
                      Align(
                        alignment: .centerLeft,
                        child: SizedBox(
                          height: 36,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const .symmetric(horizontal: 10),
                              minimumSize: .zero,
                              tapTargetSize: .shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: .circular(6),
                              ),
                              side: BorderSide(
                                color: cubit.state.canUseHint
                                    ? Colors.black
                                    : Theme.of(context).disabledColor,
                              ),
                            ),
                            onPressed: cubit.state.canUseHint
                                ? cubit.useHint
                                : null,
                            child: Text(isNarrow ? 'ﾋﾝﾄ' : 'ヒント'),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 36,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const .symmetric(horizontal: 24),
                            minimumSize: .zero,
                            tapTargetSize: .shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: .circular(6),
                            ),
                            side: BorderSide(
                              color: allSelected
                                  ? Colors.black
                                  : Theme.of(context).disabledColor,
                            ),
                          ),
                          onPressed: allSelected
                              ? () => _showResultModal(context, cubit)
                              : null,
                          child: const Text('回答する'),
                        ),
                      ),
                      Align(
                        alignment: .centerRight,
                        child: IconButton(
                          padding: .zero,
                          icon: const Icon(CupertinoIcons.gear),
                          style: IconButton.styleFrom(
                            padding: .zero,
                            minimumSize: .zero,
                            fixedSize: const .square(36),
                            tapTargetSize: .shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: .circular(6),
                            ),
                            side: const BorderSide(color: Colors.black),
                          ),
                          tooltip: '設定',
                          onPressed: () => _showSettingsModal(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class KanaGroup extends StatelessWidget {
  final String kanji;
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;
  final bool horizontal;

  const KanaGroup({
    super.key,
    required this.kanji,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.horizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    final kanjiText = Text(
      kanji,
      style: Theme.of(context).textTheme.headlineLarge,
    );
    final chips = Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: horizontal ? .start : .center,
      children: [
        for (final option in options)
          ChoiceChip(
            label: Text(option),
            selected: option == selected,
            onSelected: (_) => onSelected(option),
            showCheckmark: false,
          ),
      ],
    );

    return Padding(
      padding: horizontal
          ? const .symmetric(horizontal: 8, vertical: 8)
          : const .symmetric(horizontal: 30, vertical: 8),
      child: horizontal
          ? Row(
              crossAxisAlignment: .center,
              children: [
                kanjiText,
                const SizedBox(width: 20),
                Expanded(child: chips),
              ],
            )
          : Column(children: [kanjiText, const SizedBox(height: 12), chips]),
    );
  }
}
