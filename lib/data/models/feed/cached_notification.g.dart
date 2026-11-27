// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cached_notification.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCachedNotificationCollection on Isar {
  IsarCollection<CachedNotification> get cachedNotifications =>
      this.collection();
}

const CachedNotificationSchema = CollectionSchema(
  name: r'CachedNotification',
  id: -6832697827717858657,
  properties: {
    r'body': PropertySchema(id: 0, name: r'body', type: IsarType.string),
    r'createdAt': PropertySchema(
      id: 1,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'eventType': PropertySchema(
      id: 2,
      name: r'eventType',
      type: IsarType.string,
    ),
    r'hasTarget': PropertySchema(
      id: 3,
      name: r'hasTarget',
      type: IsarType.bool,
    ),
    r'isRead': PropertySchema(id: 4, name: r'isRead', type: IsarType.bool),
    r'isSync': PropertySchema(id: 5, name: r'isSync', type: IsarType.bool),
    r'notifId': PropertySchema(id: 6, name: r'notifId', type: IsarType.string),
    r'targetContentId': PropertySchema(
      id: 7,
      name: r'targetContentId',
      type: IsarType.string,
    ),
    r'targetConversationId': PropertySchema(
      id: 8,
      name: r'targetConversationId',
      type: IsarType.string,
    ),
    r'targetIsCheck': PropertySchema(
      id: 9,
      name: r'targetIsCheck',
      type: IsarType.bool,
    ),
    r'targetIsPersonality': PropertySchema(
      id: 10,
      name: r'targetIsPersonality',
      type: IsarType.bool,
    ),
    r'targetScreen': PropertySchema(
      id: 11,
      name: r'targetScreen',
      type: IsarType.string,
    ),
    r'title': PropertySchema(id: 12, name: r'title', type: IsarType.string),
    r'type': PropertySchema(id: 13, name: r'type', type: IsarType.string),
  },

  estimateSize: _cachedNotificationEstimateSize,
  serialize: _cachedNotificationSerialize,
  deserialize: _cachedNotificationDeserialize,
  deserializeProp: _cachedNotificationDeserializeProp,
  idName: r'id',
  indexes: {
    r'notifId': IndexSchema(
      id: 3816694177820424078,
      name: r'notifId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'notifId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
    r'createdAt': IndexSchema(
      id: -3433535483987302584,
      name: r'createdAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'createdAt',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _cachedNotificationGetId,
  getLinks: _cachedNotificationGetLinks,
  attach: _cachedNotificationAttach,
  version: '3.3.2',
);

int _cachedNotificationEstimateSize(
  CachedNotification object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.body.length * 3;
  bytesCount += 3 + object.eventType.length * 3;
  bytesCount += 3 + object.notifId.length * 3;
  {
    final value = object.targetContentId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.targetConversationId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.targetScreen;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.title.length * 3;
  bytesCount += 3 + object.type.length * 3;
  return bytesCount;
}

void _cachedNotificationSerialize(
  CachedNotification object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.body);
  writer.writeDateTime(offsets[1], object.createdAt);
  writer.writeString(offsets[2], object.eventType);
  writer.writeBool(offsets[3], object.hasTarget);
  writer.writeBool(offsets[4], object.isRead);
  writer.writeBool(offsets[5], object.isSync);
  writer.writeString(offsets[6], object.notifId);
  writer.writeString(offsets[7], object.targetContentId);
  writer.writeString(offsets[8], object.targetConversationId);
  writer.writeBool(offsets[9], object.targetIsCheck);
  writer.writeBool(offsets[10], object.targetIsPersonality);
  writer.writeString(offsets[11], object.targetScreen);
  writer.writeString(offsets[12], object.title);
  writer.writeString(offsets[13], object.type);
}

CachedNotification _cachedNotificationDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CachedNotification();
  object.body = reader.readString(offsets[0]);
  object.createdAt = reader.readDateTime(offsets[1]);
  object.eventType = reader.readString(offsets[2]);
  object.hasTarget = reader.readBool(offsets[3]);
  object.id = id;
  object.isRead = reader.readBool(offsets[4]);
  object.isSync = reader.readBool(offsets[5]);
  object.notifId = reader.readString(offsets[6]);
  object.targetContentId = reader.readStringOrNull(offsets[7]);
  object.targetConversationId = reader.readStringOrNull(offsets[8]);
  object.targetIsCheck = reader.readBool(offsets[9]);
  object.targetIsPersonality = reader.readBool(offsets[10]);
  object.targetScreen = reader.readStringOrNull(offsets[11]);
  object.title = reader.readString(offsets[12]);
  object.type = reader.readString(offsets[13]);
  return object;
}

P _cachedNotificationDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readBool(offset)) as P;
    case 4:
      return (reader.readBool(offset)) as P;
    case 5:
      return (reader.readBool(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    case 8:
      return (reader.readStringOrNull(offset)) as P;
    case 9:
      return (reader.readBool(offset)) as P;
    case 10:
      return (reader.readBool(offset)) as P;
    case 11:
      return (reader.readStringOrNull(offset)) as P;
    case 12:
      return (reader.readString(offset)) as P;
    case 13:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cachedNotificationGetId(CachedNotification object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _cachedNotificationGetLinks(
  CachedNotification object,
) {
  return [];
}

void _cachedNotificationAttach(
  IsarCollection<dynamic> col,
  Id id,
  CachedNotification object,
) {
  object.id = id;
}

extension CachedNotificationByIndex on IsarCollection<CachedNotification> {
  Future<CachedNotification?> getByNotifId(String notifId) {
    return getByIndex(r'notifId', [notifId]);
  }

  CachedNotification? getByNotifIdSync(String notifId) {
    return getByIndexSync(r'notifId', [notifId]);
  }

  Future<bool> deleteByNotifId(String notifId) {
    return deleteByIndex(r'notifId', [notifId]);
  }

  bool deleteByNotifIdSync(String notifId) {
    return deleteByIndexSync(r'notifId', [notifId]);
  }

  Future<List<CachedNotification?>> getAllByNotifId(
    List<String> notifIdValues,
  ) {
    final values = notifIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'notifId', values);
  }

  List<CachedNotification?> getAllByNotifIdSync(List<String> notifIdValues) {
    final values = notifIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'notifId', values);
  }

  Future<int> deleteAllByNotifId(List<String> notifIdValues) {
    final values = notifIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'notifId', values);
  }

  int deleteAllByNotifIdSync(List<String> notifIdValues) {
    final values = notifIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'notifId', values);
  }

  Future<Id> putByNotifId(CachedNotification object) {
    return putByIndex(r'notifId', object);
  }

  Id putByNotifIdSync(CachedNotification object, {bool saveLinks = true}) {
    return putByIndexSync(r'notifId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByNotifId(List<CachedNotification> objects) {
    return putAllByIndex(r'notifId', objects);
  }

  List<Id> putAllByNotifIdSync(
    List<CachedNotification> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'notifId', objects, saveLinks: saveLinks);
  }
}

extension CachedNotificationQueryWhereSort
    on QueryBuilder<CachedNotification, CachedNotification, QWhere> {
  QueryBuilder<CachedNotification, CachedNotification, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterWhere>
  anyCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'createdAt'),
      );
    });
  }
}

extension CachedNotificationQueryWhere
    on QueryBuilder<CachedNotification, CachedNotification, QWhereClause> {
  QueryBuilder<CachedNotification, CachedNotification, QAfterWhereClause>
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterWhereClause>
  idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterWhereClause>
  idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterWhereClause>
  notifIdEqualTo(String notifId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'notifId', value: [notifId]),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterWhereClause>
  notifIdNotEqualTo(String notifId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'notifId',
                lower: [],
                upper: [notifId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'notifId',
                lower: [notifId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'notifId',
                lower: [notifId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'notifId',
                lower: [],
                upper: [notifId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterWhereClause>
  createdAtEqualTo(DateTime createdAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'createdAt', value: [createdAt]),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterWhereClause>
  createdAtNotEqualTo(DateTime createdAt) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'createdAt',
                lower: [],
                upper: [createdAt],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'createdAt',
                lower: [createdAt],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'createdAt',
                lower: [createdAt],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'createdAt',
                lower: [],
                upper: [createdAt],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterWhereClause>
  createdAtGreaterThan(DateTime createdAt, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'createdAt',
          lower: [createdAt],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterWhereClause>
  createdAtLessThan(DateTime createdAt, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'createdAt',
          lower: [],
          upper: [createdAt],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterWhereClause>
  createdAtBetween(
    DateTime lowerCreatedAt,
    DateTime upperCreatedAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'createdAt',
          lower: [lowerCreatedAt],
          includeLower: includeLower,
          upper: [upperCreatedAt],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension CachedNotificationQueryFilter
    on QueryBuilder<CachedNotification, CachedNotification, QFilterCondition> {
  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  bodyEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'body',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  bodyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'body',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  bodyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'body',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  bodyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'body',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  bodyStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'body',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  bodyEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'body',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  bodyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'body',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  bodyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'body',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  bodyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'body', value: ''),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  bodyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'body', value: ''),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  createdAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  createdAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'createdAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  eventTypeEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'eventType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  eventTypeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'eventType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  eventTypeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'eventType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  eventTypeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'eventType',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  eventTypeStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'eventType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  eventTypeEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'eventType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  eventTypeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'eventType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  eventTypeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'eventType',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  eventTypeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'eventType', value: ''),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  eventTypeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'eventType', value: ''),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  hasTargetEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hasTarget', value: value),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  idGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  idLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  isReadEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isRead', value: value),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  isSyncEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isSync', value: value),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  notifIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'notifId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  notifIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'notifId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  notifIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'notifId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  notifIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'notifId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  notifIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'notifId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  notifIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'notifId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  notifIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'notifId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  notifIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'notifId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  notifIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'notifId', value: ''),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  notifIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'notifId', value: ''),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetContentIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'targetContentId'),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetContentIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'targetContentId'),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetContentIdEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'targetContentId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetContentIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'targetContentId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetContentIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'targetContentId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetContentIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'targetContentId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetContentIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'targetContentId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetContentIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'targetContentId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetContentIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'targetContentId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetContentIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'targetContentId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetContentIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'targetContentId', value: ''),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetContentIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'targetContentId', value: ''),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetConversationIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'targetConversationId'),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetConversationIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'targetConversationId'),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetConversationIdEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'targetConversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetConversationIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'targetConversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetConversationIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'targetConversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetConversationIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'targetConversationId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetConversationIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'targetConversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetConversationIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'targetConversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetConversationIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'targetConversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetConversationIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'targetConversationId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetConversationIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'targetConversationId', value: ''),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetConversationIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'targetConversationId',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetIsCheckEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'targetIsCheck', value: value),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetIsPersonalityEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'targetIsPersonality', value: value),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetScreenIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'targetScreen'),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetScreenIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'targetScreen'),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetScreenEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'targetScreen',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetScreenGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'targetScreen',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetScreenLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'targetScreen',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetScreenBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'targetScreen',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetScreenStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'targetScreen',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetScreenEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'targetScreen',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetScreenContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'targetScreen',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetScreenMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'targetScreen',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetScreenIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'targetScreen', value: ''),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  targetScreenIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'targetScreen', value: ''),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  titleEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  titleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  titleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  titleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'title',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  titleStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  titleEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  titleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  titleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'title',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'title', value: ''),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'title', value: ''),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  typeEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'type',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  typeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'type',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  typeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'type',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  typeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'type',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  typeStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'type',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  typeEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'type',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  typeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'type',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  typeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'type',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  typeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'type', value: ''),
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterFilterCondition>
  typeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'type', value: ''),
      );
    });
  }
}

extension CachedNotificationQueryObject
    on QueryBuilder<CachedNotification, CachedNotification, QFilterCondition> {}

extension CachedNotificationQueryLinks
    on QueryBuilder<CachedNotification, CachedNotification, QFilterCondition> {}

extension CachedNotificationQuerySortBy
    on QueryBuilder<CachedNotification, CachedNotification, QSortBy> {
  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByBody() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'body', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByBodyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'body', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByEventType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eventType', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByEventTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eventType', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByHasTarget() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasTarget', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByHasTargetDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasTarget', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByIsRead() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRead', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByIsReadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRead', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByIsSync() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSync', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByIsSyncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSync', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByNotifId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notifId', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByNotifIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notifId', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByTargetContentId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetContentId', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByTargetContentIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetContentId', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByTargetConversationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetConversationId', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByTargetConversationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetConversationId', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByTargetIsCheck() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetIsCheck', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByTargetIsCheckDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetIsCheck', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByTargetIsPersonality() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetIsPersonality', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByTargetIsPersonalityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetIsPersonality', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByTargetScreen() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetScreen', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByTargetScreenDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetScreen', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  sortByTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.desc);
    });
  }
}

extension CachedNotificationQuerySortThenBy
    on QueryBuilder<CachedNotification, CachedNotification, QSortThenBy> {
  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByBody() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'body', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByBodyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'body', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByEventType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eventType', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByEventTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eventType', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByHasTarget() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasTarget', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByHasTargetDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasTarget', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByIsRead() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRead', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByIsReadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRead', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByIsSync() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSync', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByIsSyncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSync', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByNotifId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notifId', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByNotifIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notifId', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByTargetContentId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetContentId', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByTargetContentIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetContentId', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByTargetConversationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetConversationId', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByTargetConversationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetConversationId', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByTargetIsCheck() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetIsCheck', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByTargetIsCheckDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetIsCheck', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByTargetIsPersonality() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetIsPersonality', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByTargetIsPersonalityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetIsPersonality', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByTargetScreen() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetScreen', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByTargetScreenDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetScreen', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.asc);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QAfterSortBy>
  thenByTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.desc);
    });
  }
}

extension CachedNotificationQueryWhereDistinct
    on QueryBuilder<CachedNotification, CachedNotification, QDistinct> {
  QueryBuilder<CachedNotification, CachedNotification, QDistinct>
  distinctByBody({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'body', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QDistinct>
  distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QDistinct>
  distinctByEventType({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'eventType', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QDistinct>
  distinctByHasTarget() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasTarget');
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QDistinct>
  distinctByIsRead() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isRead');
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QDistinct>
  distinctByIsSync() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isSync');
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QDistinct>
  distinctByNotifId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'notifId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QDistinct>
  distinctByTargetContentId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'targetContentId',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QDistinct>
  distinctByTargetConversationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'targetConversationId',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QDistinct>
  distinctByTargetIsCheck() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'targetIsCheck');
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QDistinct>
  distinctByTargetIsPersonality() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'targetIsPersonality');
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QDistinct>
  distinctByTargetScreen({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'targetScreen', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QDistinct>
  distinctByTitle({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'title', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedNotification, CachedNotification, QDistinct>
  distinctByType({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'type', caseSensitive: caseSensitive);
    });
  }
}

extension CachedNotificationQueryProperty
    on QueryBuilder<CachedNotification, CachedNotification, QQueryProperty> {
  QueryBuilder<CachedNotification, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<CachedNotification, String, QQueryOperations> bodyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'body');
    });
  }

  QueryBuilder<CachedNotification, DateTime, QQueryOperations>
  createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<CachedNotification, String, QQueryOperations>
  eventTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'eventType');
    });
  }

  QueryBuilder<CachedNotification, bool, QQueryOperations> hasTargetProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasTarget');
    });
  }

  QueryBuilder<CachedNotification, bool, QQueryOperations> isReadProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isRead');
    });
  }

  QueryBuilder<CachedNotification, bool, QQueryOperations> isSyncProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isSync');
    });
  }

  QueryBuilder<CachedNotification, String, QQueryOperations> notifIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'notifId');
    });
  }

  QueryBuilder<CachedNotification, String?, QQueryOperations>
  targetContentIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'targetContentId');
    });
  }

  QueryBuilder<CachedNotification, String?, QQueryOperations>
  targetConversationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'targetConversationId');
    });
  }

  QueryBuilder<CachedNotification, bool, QQueryOperations>
  targetIsCheckProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'targetIsCheck');
    });
  }

  QueryBuilder<CachedNotification, bool, QQueryOperations>
  targetIsPersonalityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'targetIsPersonality');
    });
  }

  QueryBuilder<CachedNotification, String?, QQueryOperations>
  targetScreenProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'targetScreen');
    });
  }

  QueryBuilder<CachedNotification, String, QQueryOperations> titleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'title');
    });
  }

  QueryBuilder<CachedNotification, String, QQueryOperations> typeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'type');
    });
  }
}
