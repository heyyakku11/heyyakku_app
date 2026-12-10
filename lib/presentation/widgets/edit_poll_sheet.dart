import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yakku/core/constants/app_limits.dart';
import 'package:yakku/core/network/dio_error_mapper.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/poll/poll_option_response.dart';
import 'package:yakku/data/models/poll/poll_response.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/ui/ui.dart';
import 'package:yakku/presentation/widgets/app_toast.dart';

/// Edits a poll that has not been shared yet: its question, option texts and
/// the owner's own answer. Completes when the sheet closes; the caller reloads
/// the poll, since a save can change it even when a later step fails.
Future<void> showEditPollSheet(BuildContext context, PollResponse poll) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: YakkuPalette.cream,
    builder: (_) => _EditPollSheet(poll: poll),
  );
}

class _EditPollSheet extends StatefulWidget {
  const _EditPollSheet({required this.poll});

  final PollResponse poll;

  @override
  State<_EditPollSheet> createState() => _EditPollSheetState();
}

class _EditPollSheetState extends State<_EditPollSheet> {
  /// The options in the order shown. Editing keeps their ids.
  late final List<PollOptionResponse> _saved = [...widget.poll.options]
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  late final TextEditingController _question;
  late final List<TextEditingController> _options;

  /// Index of the owner's pick; null when none is chosen.
  int? _answer;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _question = TextEditingController(text: widget.poll.question);
    _options = [
      for (final option in _saved) TextEditingController(text: option.text),
    ];
    final index = _saved.indexWhere((o) => o.id == widget.poll.yourOptionId);
    _answer = index < 0 ? null : index;
  }

  @override
  void dispose() {
    _question.dispose();
    for (final controller in _options) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Why the card cannot be saved, or null when it can.
  String? _problem(String question, List<String> options) {
    if (question.isEmpty) return 'Write your question.';
    if (options.any((text) => text.isEmpty)) return 'Fill in every option.';
    if (options.map((text) => text.toLowerCase()).toSet().length !=
        options.length) {
      return 'Options must be different.';
    }
    if (_answer == null) return 'Pick your own answer.';
    return null;
  }

  Future<void> _save() async {
    if (_saving) return;
    final question = _question.text.trim();
    final options = [for (final c in _options) c.text.trim()];
    final problem = _problem(question, options);
    if (problem != null) {
      AppToast.show(problem);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final api = AppScope.of(context).pollApi;
    final answer = _answer!;
    try {
      final questionChanged = question != widget.poll.question;
      final optionsChanged = !listEquals(options, [
        for (final option in _saved) option.text ?? '',
      ]);
      if (questionChanged || optionsChanged) {
        await api.updatePoll(
          widget.poll.id,
          question: questionChanged ? question : null,
          options: optionsChanged ? options : null,
        );
      }

      final answerId = _saved[answer].id;
      if (answerId != widget.poll.yourOptionId) {
        await api.setMyAnswer(widget.poll.id, answerId);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppToast.show(
        DioErrorMapper.map(
          error,
          fallback: 'Could not save your changes',
        ).message,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Keeps the fields above the keyboard.
      padding: EdgeInsets.fromLTRB(
        22,
        20,
        22,
        18 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Edit your card',
            style: TextStyle(
              color: YakkuPalette.Ink,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 16),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Label('Question'),
                  _Field(
                    controller: _question,
                    hint: 'Your question',
                    maxLength: AppLimits.maxQuestionLength,
                    enabled: !_saving,
                  ),
                  const SizedBox(height: 16),
                  const _Label('Options · tap the circle for your answer'),
                  for (var i = 0; i < _options.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'My answer',
                            isSelected: _answer == i,
                            onPressed: _saving
                                ? null
                                : () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _answer = i);
                                  },
                            icon: const Icon(
                              Icons.radio_button_unchecked_rounded,
                              color: YakkuPalette.textSecondary,
                            ),
                            selectedIcon: const Icon(
                              Icons.check_circle_rounded,
                              color: YakkuPalette.primary,
                            ),
                          ),
                          Expanded(
                            child: _Field(
                              controller: _options[i],
                              hint: 'Option ${i + 1}',
                              maxLength: AppLimits.maxOptionLength,
                              enabled: !_saving,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          AppPrimaryButton(
            label: _saving ? 'Saving…' : 'Save changes',
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: YakkuPalette.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    required this.maxLength,
    required this.enabled,
  });

  final TextEditingController controller;
  final String hint;
  final int maxLength;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: YakkuPalette.Ink, width: 1.5),
    );
    return TextField(
      controller: controller,
      enabled: enabled,
      minLines: 1,
      maxLines: 3,
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.sentences,
      inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
      cursorColor: YakkuPalette.primary,
      style: const TextStyle(
        color: YakkuPalette.Ink,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: YakkuPalette.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: border,
        enabledBorder: border,
        disabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: YakkuPalette.primary, width: 2),
        ),
      ),
    );
  }
}
