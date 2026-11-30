import 'package:flutter_test/flutter_test.dart';
import 'package:yakku/data/datasources/ask_back_remote_data_source.dart';
import 'package:yakku/data/models/ask_back/ask_back_models.dart';
import 'package:yakku/presentation/screens/ask_back/plan_purchase_unlock.dart';

class _Remote extends Fake implements AskBackRemoteDataSource {
  final List<String> unlocked = [];
  bool fail = false;

  @override
  Future<AskBackAccess> unlock(String voteId) async {
    unlocked.add(voteId);
    if (fail) throw Exception('boom');
    return const AskBackAccess(
      unlocked: true,
      paused: false,
      planCode: 'yakku_lite',
      planName: 'Yakku Lite',
      planExpired: false,
      canUnlock: false,
      ticketsLeft: 2,
      unlockSource: 'plan',
    );
  }
}

AskBackAccess _access({required bool unlocked, required bool canUnlock}) =>
    AskBackAccess(
      unlocked: unlocked,
      paused: false,
      planCode: 'yakku_lite',
      planName: 'Yakku Lite',
      planExpired: false,
      canUnlock: canUnlock,
      ticketsLeft: 3,
    );

void main() {
  test('a locked card with a ticket is unlocked once (Lite: 3 to 2 left)', () async {
    final remote = _Remote();
    final result = await unlockCardAfterPlanPurchase(
      remote: remote,
      access: _access(unlocked: false, canUnlock: true),
      voteId: 'v1',
    );
    expect(remote.unlocked, ['v1']);
    expect(result.unlocked, isTrue);
    expect(result.access?.ticketsLeft, 2);
    expect(result.failed, isFalse);
  });

  test('an already unlocked card is left alone', () async {
    final remote = _Remote();
    final result = await unlockCardAfterPlanPurchase(
      remote: remote,
      access: _access(unlocked: true, canUnlock: false),
      voteId: 'v1',
    );
    expect(remote.unlocked, isEmpty);
    expect(result.unlocked, isFalse);
    expect(result.failed, isFalse);
  });

  test('no ticket, no access or no vote means nothing is spent', () async {
    final remote = _Remote();
    for (final input in [
      (_access(unlocked: false, canUnlock: false), 'v1'),
      (null, 'v1'),
      (_access(unlocked: false, canUnlock: true), null),
      (_access(unlocked: false, canUnlock: true), ''),
    ]) {
      final result = await unlockCardAfterPlanPurchase(
        remote: remote,
        access: input.$1,
        voteId: input.$2,
      );
      expect(result.unlocked, isFalse);
      expect(result.failed, isFalse);
    }
    expect(remote.unlocked, isEmpty);
  });

  test('a failed unlock is reported, not thrown', () async {
    final remote = _Remote()..fail = true;
    final result = await unlockCardAfterPlanPurchase(
      remote: remote,
      access: _access(unlocked: false, canUnlock: true),
      voteId: 'v1',
    );
    expect(remote.unlocked, ['v1']);
    expect(result.failed, isTrue);
    expect(result.unlocked, isFalse);
  });
}
