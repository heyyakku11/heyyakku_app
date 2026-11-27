import 'package:isar_community/isar.dart';
import 'package:yakku/data/models/notification/app_notification.dart';

part 'cached_notification.g.dart';

/// One Activity notification kept on the device. [isRead] is what the user
/// sees; [isSync] is false while a local read mark has not reached the server.
@collection
class CachedNotification {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String notifId = '';

  String type = '';

  String eventType = '';

  String title = '';

  String body = '';

  bool isRead = false;

  @Index()
  DateTime createdAt = DateTime.fromMillisecondsSinceEpoch(0);

  bool hasTarget = false;

  String? targetScreen;

  String? targetConversationId;

  String? targetContentId;

  bool targetIsCheck = false;

  bool targetIsPersonality = false;

  bool isSync = true;

  CachedNotification();

  factory CachedNotification.fromNotification(AppNotification n) {
    final target = n.target;
    return CachedNotification()
      ..notifId = n.id
      ..type = n.type
      ..eventType = n.eventType
      ..title = n.title
      ..body = n.body
      ..isRead = n.isRead
      ..createdAt = n.createdAt
      ..hasTarget = target != null
      ..targetScreen = target?.screen
      ..targetConversationId = target?.conversationId
      ..targetContentId = target?.contentId
      ..targetIsCheck = target?.isCheck ?? false
      ..targetIsPersonality = target?.isPersonality ?? false
      ..isSync = true;
  }

  AppNotification toNotification() {
    return AppNotification(
      id: notifId,
      type: type,
      eventType: eventType,
      title: title,
      body: body,
      isRead: isRead,
      createdAt: createdAt,
      target: hasTarget
          ? NotificationTarget(
              screen: targetScreen,
              conversationId: targetConversationId,
              contentId: targetContentId,
              isCheck: targetIsCheck,
              isPersonality: targetIsPersonality,
            )
          : null,
    );
  }
}
