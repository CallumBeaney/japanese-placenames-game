import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import './location_cubit.dart';
import './location_map.dart';
import './placenames.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      lazy: false,
      create: (_) => LocationCubit(sourceLocations: placenames),
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: .fromSeed(
            seedColor: Colors.grey,
            dynamicSchemeVariant: .monochrome,
          ),
        ),
        home: const MyHomePage(title: '発音拷問ゲーム'),
      ),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<LocationCubit>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(title),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final readingGroups = cubit.state.readingGroups;
          final isNarrow =
              constraints.maxWidth < 600 ||
              (readingGroups.isNotEmpty &&
                  constraints.maxWidth / readingGroups.length < 200);

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: constraints.maxWidth,
                minHeight: (constraints.maxHeight - 32).clamp(0.0, .infinity),
              ),
              child: Column(
                mainAxisAlignment: .spaceAround,
                children: [
                  const Divider(height: 1, thickness: 1, color: Colors.black),
                  LocationMap(location: cubit.state.currentLocation),
                  const Divider(height: 1, thickness: 1, color: Colors.black),
                  const SizedBox(height: 15),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        if (isNarrow)
                          Column(
                            children: [
                              for (final (index, group)
                                  in readingGroups.indexed) ...[
                                KanaGroup(
                                  kanji: group.kanji,
                                  options: group.options,
                                  selected: cubit.state.selectedReadings[index],
                                  onSelected: (reading) =>
                                      cubit.selectReading(index, reading),
                                ),
                                if (index < readingGroups.length - 1)
                                  const Divider(),
                              ],
                            ],
                          )
                        else
                          Table(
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
                                      selected:
                                          cubit.state.selectedReadings[index],
                                      onSelected: (reading) =>
                                          cubit.selectReading(index, reading),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () =>
                              context.read<LocationCubit>().nextLocation(true),
                          child: const Text('Next Location'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class KanaGroup extends StatelessWidget {
  final String kanji;
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;

  const KanaGroup({
    super.key,
    required this.kanji,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
      child: Column(
        children: [
          Text(kanji, style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: .center,
            children: [
              for (final option in options)
                ChoiceChip(
                  label: Text(option),
                  selected: option == selected,
                  onSelected: (_) => onSelected(option),
                  showCheckmark: false,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
