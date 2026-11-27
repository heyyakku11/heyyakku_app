import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yakku/core/realtime/ask_back_realtime_service.dart';
import 'package:yakku/data/datasources/ask_back_remote_data_source.dart';
import 'package:yakku/data/models/Poll.dart';
import 'package:yakku/data/models/checks/user_check_response.dart';
import 'package:yakku/data/repositories/check_api_repository.dart';
import 'package:yakku/domain/enums/poll_answer_type.dart';
import 'package:yakku/domain/enums/poll_status.dart';
import 'package:yakku/presentation/screens/ask_back/ask_back_inbox_controller.dart';
import 'package:yakku/presentation/screens/profile/open_own_card.dart';
import 'package:yakku/presentation/screens/share/card_share_screen.dart';
import 'package:yakku/presentation/widgets/check_share_card.dart';

import '../helpers/app_scope_fakes.dart';

class _AskBackRemote extends Fake implements AskBackRemoteDataSource {}

class _Realtime extends Fake implements AskBackRealtime {}

class _CheckApi extends Fake implements CheckApiRepository {
  String? requestedId;

  @override
  Future<UserCheckResponse> getMyCheckById(String id) async {
    requestedId = id;
    return const UserCheckResponse(
      id: 'check-1',
      checkId: 'check-1',
      title: 'Trust Check',
      question: 'Who would keep a secret?',
      backgroundColor: '#EAF6C6',
      shareCode: 'abc123',
      isOwner: true,
      options: [
        UserCheckOptionResponse(id: 'o1', text: 'Alpha'),
        UserCheckOptionResponse(id: 'o2', text: 'Bravo'),
        UserCheckOptionResponse(id: 'o3', text: 'Charlie'),
      ],
    );
  }
}

void main() {
  testWidgets(
    'sharing a summary-only check loads its options for the preview',
    (tester) async {
      final checkApi = _CheckApi();
      // What the asks list gives for a check: no options.
      const listItem = PollModel(
        id: 'check-1',
        shareCode: 'abc123',
        question: 'Who would keep a secret?',
        answerType: PollAnswerType.singleChoice,
        allowCustomOption: false,
        status: PollStatus.active,
        options: [],
        isCheck: true,
        checkTitle: 'Trust Check',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: testAppScope(
            askBack: _AskBackRemote(),
            realtime: _Realtime(),
            inbox: AskBackInboxController(
              remote: _AskBackRemote(),
              realtime: _Realtime(),
            ),
            checkApi: checkApi,
            child: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => openOwnCardShare(context, listItem),
                  child: const Text('share'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('share'));
      await tester.pumpAndSettle();

      expect(checkApi.requestedId, 'check-1');
      expect(find.byType(CardShareScreen), findsOneWidget);
      final card = tester.widget<CheckShareCard>(find.byType(CheckShareCard));
      expect(card.options, ['Alpha', 'Bravo', 'Charlie']);
      expect(card.backgroundColor, isNotNull);
    },
  );
}
