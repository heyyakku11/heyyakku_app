import 'package:flutter_test/flutter_test.dart';
import 'package:yakku/core/realtime/ask_back_ack_queue.dart';

/// A server that records acknowledgments; it can be down or refuse ids.
class FakeAckServer {
  bool down = false;
  final Set<String> refused = <String>{};
  final List<String> received = <String>[];

  Future<AskBackAckResult> call(String messageId) async {
    if (down) throw Exception('connection lost');
    received.add(messageId);
    return refused.contains(messageId)
        ? AskBackAckResult.rejected
        : AskBackAckResult.acknowledged;
  }
}

void main() {
  late AskBackAckQueue queue;
  late FakeAckServer server;

  setUp(() {
    queue = AskBackAckQueue();
    server = FakeAckServer();
  });

  test('a received message is acknowledged once', () async {
    expect(queue.add('m1'), isTrue);
    await queue.flush(server.call);

    expect(server.received, ['m1']);
    expect(queue.pending, isEmpty);
  });

  test('a duplicate delivery is not acknowledged again', () async {
    queue.add('m1');
    await queue.flush(server.call);

    expect(queue.add('m1'), isFalse);
    await queue.flush(server.call);

    expect(server.received, ['m1']);
  });

  test('a delivery queued twice before the flush is sent once', () async {
    queue
      ..add('m1')
      ..add('m1');
    await Future.wait([queue.flush(server.call), queue.flush(server.call)]);

    expect(server.received, ['m1']);
  });

  test(
    'acknowledgments that could not be sent are kept and sent after the reconnect',
    () async {
      server.down = true;
      queue
        ..add('m1')
        ..add('m2');
      await queue.flush(server.call);

      expect(queue.pending, ['m1', 'm2']);
      expect(server.received, isEmpty);

      server.down = false;
      await queue.flush(server.call);

      expect(server.received, ['m1', 'm2']);
      expect(queue.pending, isEmpty);
    },
  );

  test('a refused acknowledgment is dropped, not retried', () async {
    server.refused.add('not-mine');
    queue
      ..add('not-mine')
      ..add('m2');
    await queue.flush(server.call);
    await queue.flush(server.call);

    expect(server.received, ['not-mine', 'm2']);
    expect(queue.pending, isEmpty);
  });

  test('pending and remembered ids are bounded, oldest dropped first', () async {
    final small = AskBackAckQueue(maxPending: 2, maxRemembered: 2);
    small
      ..add('m1')
      ..add('m2')
      ..add('m3');
    expect(small.pending, ['m2', 'm3']);

    await small.flush(server.call);
    small.add('m4');
    await small.flush(server.call);
    // m2 was forgotten, so a late duplicate of it is acknowledged again (harmless).
    expect(small.add('m2'), isTrue);
    expect(small.add('m4'), isFalse);
  });

  test('clearing on sign out forgets everything', () async {
    server.down = true;
    queue.add('m1');
    await queue.flush(server.call);

    queue.clear();
    server.down = false;
    await queue.flush(server.call);

    expect(queue.pending, isEmpty);
    expect(server.received, isEmpty);
  });

  test('an empty id is ignored', () {
    expect(queue.add(''), isFalse);
    expect(queue.pending, isEmpty);
  });
}
