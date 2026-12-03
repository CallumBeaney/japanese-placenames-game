import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import 'classes.dart';
import 'manager.dart';

class SettingsDialog extends StatelessWidget {
  const SettingsDialog({super.key});

  Future<void> _openAuthorSite() async {
    final uri = Uri.parse('https://callumbeaney.github.io');
    await launchUrl(uri, mode: .externalApplication);
  }

  String _difficultyLabel(Difficulty difficulty) => switch (difficulty) {
    .easy => '初級',
    .medium => '中級',
    .hard => '上級',
    .extraHard => '超級',
  };

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<Manager>();
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const .symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: .circular(6),
            side: const BorderSide(color: Colors.black, width: 1),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const .fromLTRB(24, 24, 24, 20),
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    Text(
                      '設定',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Text('難易度', style: textTheme.titleMedium),
                        Container(
                          padding: const .symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            borderRadius: .circular(6),
                            border: Border.all(color: Colors.black),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<Difficulty>(
                              value: cubit.state.difficulty,
                              dropdownColor: Colors.white,
                              onChanged: (value) {
                                if (value != null) {
                                  cubit.setDifficulty(value);
                                }
                              },
                              items: [
                                for (final d in Difficulty.values)
                                  DropdownMenuItem<Difficulty>(
                                    value: d,
                                    child: Text(_difficultyLabel(d)),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Divider(
                      height: 1,
                      thickness: 0.7,
                      color: Colors.black,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: .center,
                      crossAxisAlignment: .center,
                      children: [
                        Text('制作：', style: textTheme.bodyMedium),
                        InkWell(
                          onTap: _openAuthorSite,
                          borderRadius: .circular(4),
                          child: Padding(
                            padding: const .symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            child: Row(
                              mainAxisSize: .min,
                              children: [
                                Text(
                                  'Callum Beaney',
                                  style: textTheme.bodyMedium?.copyWith(
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.open_in_new,
                                  size: 14,
                                  color: Colors.black54,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(CupertinoIcons.xmark, size: 18),
                  padding: const .all(4),
                  constraints: const BoxConstraints(),
                  style: IconButton.styleFrom(tapTargetSize: .shrinkWrap),
                  tooltip: '閉じる',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
