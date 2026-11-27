import 'dart:io';

import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:yakku/data/models/Poll.dart';
import 'package:yakku/data/models/poll/cached_card.dart';

/// On-device copy of the user's "My cards" list.
///
/// Lives in its own Isar instance so a schema change here can never wipe the
/// poll drafts, and the other way round. A deleted card stays as a tombstone
/// (`isDeleted` true, `isSync` false) until the delete reaches the server.
class MyCardsStore {
  static const _name = 'yakku_my_cards';

  Isar? _isar;

  bool get isReady => _isar != null && _isar!.isOpen;

  Future<void> open() async {
    if (isReady) return;
    final existing = Isar.getInstance(_name);
    if (existing != null && existing.isOpen) {
      _isar = existing;
      return;
    }
    final directory = await getApplicationDocumentsDirectory();
    try {
      _isar = await _openAt(directory.path);
    } on IsarError catch (error) {
      if (!error.toString().toLowerCase().contains('schema')) rethrow;
      await _deleteDatabase(directory.path);
      _isar = await _openAt(directory.path);
    }
  }

  Future<Isar> _openAt(String directory) {
    return Isar.open(
      [CachedCardSchema],
      directory: directory,
      name: _name,
      inspector: false,
    );
  }

  Future<void> _deleteDatabase(String directory) async {
    for (final name in ['$_name.isar', '$_name.isar.lock']) {
      final file = File('$directory${Platform.pathSeparator}$name');
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  /// The cards to show: everything that is not deleted, in server order.
  Future<List<PollModel>> readVisible() async {
    final isar = _requireOpen();
    final rows = await isar.cachedCards
        .filter()
        .isDeletedEqualTo(false)
        .sortByPosition()
        .findAll();
    return [for (final row in rows) row.toPollModel()];
  }

  /// Stores the list the server just returned.
  ///
  /// Rows the user deleted are never overwritten or brought back, even if the
  /// server still lists them. Synced rows the server no longer lists are
  /// removed; tombstones that still have to be sent are kept.
  Future<void> replaceFromServer(List<PollModel> polls) async {
    final isar = _requireOpen();
    await isar.writeTxn(() async {
      final existing = await isar.cachedCards.where().findAll();
      final byUid = {for (final row in existing) row.uid: row};

      final serverUids = <String>{};
      final toPut = <CachedCard>[];
      for (var i = 0; i < polls.length; i++) {
        final card = CachedCard.fromPollModel(polls[i], position: i);
        serverUids.add(card.uid);
        final local = byUid[card.uid];
        if (local != null && local.isDeleted) continue;
        if (local != null) card.id = local.id;
        toPut.add(card);
      }

      final staleIds = [
        for (final row in existing)
          if (!row.isDeleted && !serverUids.contains(row.uid)) row.id,
      ];
      await isar.cachedCards.deleteAll(staleIds);
      await isar.cachedCards.putAll(toPut);
    });
  }

  /// Flags a card as deleted and not yet synced. Creates a tombstone when the
  /// card was never cached (it can be deleted from a screen opened before the
  /// list was stored).
  Future<void> markDeleted({
    required String cardId,
    required bool isCheck,
  }) async {
    final isar = _requireOpen();
    final uid = CachedCard.uidFor(cardId: cardId, isCheck: isCheck);
    await isar.writeTxn(() async {
      final row =
          await isar.cachedCards.getByUid(uid) ??
          (CachedCard()
            ..uid = uid
            ..cardId = cardId
            ..isCheck = isCheck);
      row
        ..isDeleted = true
        ..isSync = false
        ..updatedAt = DateTime.now();
      await isar.cachedCards.putByUid(row);
    });
  }

  /// Deletes the user made that the server has not confirmed yet.
  Future<List<CachedCard>> pendingDeletes() async {
    final isar = _requireOpen();
    return isar.cachedCards
        .filter()
        .isDeletedEqualTo(true)
        .isSyncEqualTo(false)
        .findAll();
  }

  /// Ids of cards the user deleted that are still waiting to reach the server.
  Future<Set<String>> pendingDeleteIds() async {
    if (!isReady) return const {};
    final rows = await pendingDeletes();
    return {for (final row in rows) row.cardId};
  }

  /// Marks the delete as sent, then removes every row that is both deleted and
  /// synced.
  Future<void> markSynced(String uid) async {
    final isar = _requireOpen();
    await isar.writeTxn(() async {
      final row = await isar.cachedCards.getByUid(uid);
      if (row != null) {
        row.isSync = true;
        await isar.cachedCards.putByUid(row);
      }
      await isar.cachedCards
          .filter()
          .isDeletedEqualTo(true)
          .isSyncEqualTo(true)
          .deleteAll();
    });
  }

  Future<void> clearAll() async {
    final isar = _requireOpen();
    await isar.writeTxn(() => isar.cachedCards.clear());
  }

  Future<void> close() async {
    final isar = _isar;
    _isar = null;
    if (isar != null && isar.isOpen) {
      await isar.close();
    }
  }

  Isar _requireOpen() {
    final isar = _isar;
    if (isar == null || !isar.isOpen) {
      throw StateError('MyCardsStore is not open');
    }
    return isar;
  }
}
