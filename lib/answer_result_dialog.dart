import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ruby_text/ruby_text.dart';
import 'package:url_launcher/url_launcher.dart';

import 'classes.dart';

class AnswerResultDialog extends StatefulWidget {
  final Location location;
  final bool isCorrect;
  final String userAnswer;
  final VoidCallback onNext;

  const AnswerResultDialog({
    super.key,
    required this.location,
    required this.isCorrect,
    required this.userAnswer,
    required this.onNext,
  });

  @override
  State<AnswerResultDialog> createState() => _AnswerResultDialogState();
}

class _AnswerResultDialogState extends State<AnswerResultDialog> {
  bool _dismissed = false;

  void _handleNext() {
    if (_dismissed) return;
    _dismissed = true;
    widget.onNext();
  }

  List<RubyTextData> _buildRubyData() {
    final kanjis = widget.location.nameKanji.split('');
    final kanaChunks = widget.location.nameKanaBreakdown
        .split(',')
        .map(kanaKit.toHiragana)
        .where((s) => s.isNotEmpty)
        .toList();

    return [
      for (final (index, kanji) in kanjis.indexed)
        RubyTextData(
          kanji,
          ruby: index < kanaChunks.length ? kanaChunks[index] : '',
        ),
    ];
  }

  Future<void> _openWikipedia() async {
    final uri = Uri.parse(
      'https://ja.wikipedia.org/wiki/${Uri.encodeComponent(widget.location.nameKanji)}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): _handleNext,
        const SingleActivator(LogicalKeyboardKey.numpadEnter): _handleNext,
        const SingleActivator(LogicalKeyboardKey.space): _handleNext,
      },
      child: Focus(
        autofocus: true,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const .symmetric(horizontal: 24, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: .circular(6),
                side: const BorderSide(color: Colors.black, width: 1),
              ),
              child: Padding(
                padding: const .symmetric(horizontal: 24, vertical: 24),
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    Text(
                      widget.isCorrect ? '◯ 正解！' : '× 不正解！',
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 20),
                    InkWell(
                      onTap: _openWikipedia,
                      borderRadius: .circular(6),
                      child: Padding(
                        padding: const .symmetric(horizontal: 8, vertical: 4),
                        child: Row(
                          mainAxisSize: .min,
                          crossAxisAlignment: .end,
                          children: [
                            Flexible(
                              child: RubyText(
                                _buildRubyData(),
                                textAlign: .center,
                                style: const TextStyle(
                                  fontSize: 32,
                                  color: Colors.black,
                                  decoration: .underline,
                                ),
                                rubyStyle: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black87,
                                  decoration: .none,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Padding(
                              padding: .only(bottom: 6),
                              child: Icon(
                                Icons.open_in_new,
                                size: 16,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!widget.isCorrect) ...[
                      const SizedBox(height: 12),
                      Text(
                        'あなたの回答：${widget.userAnswer}',
                        textAlign: .center,
                        style: textTheme.titleMedium?.copyWith(
                          color: Colors.red,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: .circular(6),
                        ),
                        padding: const .symmetric(horizontal: 24, vertical: 14),
                        side: const BorderSide(color: Colors.black),
                      ),
                      onPressed: _handleNext,
                      child: const Text('次の問題'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
