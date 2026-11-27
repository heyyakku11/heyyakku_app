import 'dart:collection';

/// How the server answered one acknowledgment.
enum AskBackAckResult {
  /// Recorded (or already recorded: acknowledging twice is harmless).
  acknowledged,

  /// Not a message delivered to this user; sending it again cannot succeed.
  rejected,
}

/// Sends one acknowledgment. Returns the server's answer, or throws when it
/// could not be sent (connection down, server error), which keeps it queued.
typedef AskBackAcknowledge =
    Future<AskBackAckResult> Function(String messageId);

/// Message ids this device received over SignalR and still has to
/// acknowledge, so an acknowledgment lost to a dropped connection is sent
/// after the reconnect. Ids already acknowledged are remembered (bounded), so
/// a message delivered twice is acknowledged once. Held in memory only.
class AskBackAckQueue {
  AskBackAckQueue({this.maxPending = 200, this.maxRemembered = 500});

  /// Oldest pending ids are dropped past this; the server times them out.
  final int maxPending;

  /// How many acknowledged ids are remembered to skip duplicate deliveries.
  final int maxRemembered;

  final LinkedHashSet<String> _pending = LinkedHashSet<String>();
  final LinkedHashSet<String> _done = LinkedHashSet<String>();
  final Set<String> _inFlight = <String>{};

  /// Ids waiting to be acknowledged, oldest first.
  List<String> get pending => List<String>.unmodifiable(_pending);

  /// Queues [messageId]. False when it is already queued or acknowledged.
  bool add(String messageId) {
    if (messageId.isEmpty ||
        _done.contains(messageId) ||
        _pending.contains(messageId)) {
      return false;
    }
    _pending.add(messageId);
    while (_pending.length > maxPending) {
      _pending.remove(_pending.first);
    }
    return true;
  }

  /// Sends every pending acknowledgment, oldest first. Stops at the first
  /// one that could not be sent, leaving it and the rest for the next flush.
  Future<void> flush(AskBackAcknowledge acknowledge) async {
    for (final id in _pending.toList()) {
      if (!_pending.contains(id) || !_inFlight.add(id)) continue;
      try {
        final result = await acknowledge(id);
        _pending.remove(id);
        if (result == AskBackAckResult.acknowledged) _remember(id);
      } catch (_) {
        return;
      } finally {
        _inFlight.remove(id);
      }
    }
  }

  /// Forgets everything (sign out: nothing is acknowledged as someone else).
  void clear() {
    _pending.clear();
    _done.clear();
    _inFlight.clear();
  }

  void _remember(String id) {
    _done.add(id);
    while (_done.length > maxRemembered) {
      _done.remove(_done.first);
    }
  }
}
