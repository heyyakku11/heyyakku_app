import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yakku/core/network/dio_error_mapper.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/checks/user_check_response.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/ui/ui.dart';
import 'package:yakku/presentation/widgets/app_toast.dart';
import 'package:yakku/presentation/widgets/guess_flow_widgets.dart';

/// Lets the owner pick a different answer on a check they have not shared yet.
/// Returns the updated check once saved, or null when nothing was saved.
Future<UserCheckResponse?> showEditCheckAnswerSheet(
  BuildContext context,
  UserCheckResponse check,
) {
  return showModalBottomSheet<UserCheckResponse>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: YakkuPalette.cream,
    builder: (_) => _EditCheckAnswerSheet(check: check),
  );
}

class _EditCheckAnswerSheet extends StatefulWidget {
  const _EditCheckAnswerSheet({required this.check});

  final UserCheckResponse check;

  @override
  State<_EditCheckAnswerSheet> createState() => _EditCheckAnswerSheetState();
}

class _EditCheckAnswerSheetState extends State<_EditCheckAnswerSheet> {
  late String? _selectedId = widget.check.myVoteOptionId;
  bool _saving = false;

  bool get _changed =>
      _selectedId != null && _selectedId != widget.check.myVoteOptionId;

  void _select(String id) {
    if (_saving) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedId = id);
  }

  Future<void> _save() async {
    if (!_changed || _saving) return;
    setState(() => _saving = true);
    try {
      final updated = await AppScope.of(
        context,
      ).checkApi.updateMyCheckAnswer(widget.check.id, _selectedId!);
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppToast.show(
        DioErrorMapper.map(
          error,
          fallback: 'Could not change your answer',
        ).message,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final check = widget.check;
    final options = check.options;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Change your answer',
            style: TextStyle(
              color: YakkuPalette.Ink,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            check.question.trim().isNotEmpty ? check.question : check.title,
            style: const TextStyle(
              color: YakkuPalette.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (var i = 0; i < options.length; i++) ...[
                    GuessAnswerRow(
                      letter: String.fromCharCode(65 + i),
                      text: options[i].text,
                      selected: _selectedId == options[i].id,
                      onTap: () => _select(options[i].id),
                    ),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
          ),
          const GuessPrivacyNote(),
          const SizedBox(height: 12),
          AppPrimaryButton(
            label: _saving ? 'Saving…' : 'Save answer',
            onPressed: _changed && !_saving ? _save : null,
          ),
        ],
      ),
    );
  }
}
