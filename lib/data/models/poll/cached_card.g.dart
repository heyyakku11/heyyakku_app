// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cached_card.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCachedCardCollection on Isar {
  IsarCollection<CachedCard> get cachedCards => this.collection();
}

const CachedCardSchema = CollectionSchema(
  name: r'CachedCard',
  id: -8435510633150174282,
  properties: {
    r'cardId': PropertySchema(id: 0, name: r'cardId', type: IsarType.string),
    r'checkColor': PropertySchema(
      id: 1,
      name: r'checkColor',
      type: IsarType.string,
    ),
    r'checkTitle': PropertySchema(
      id: 2,
      name: r'checkTitle',
      type: IsarType.string,
    ),
    r'closedAt': PropertySchema(
      id: 3,
      name: r'closedAt',
      type: IsarType.dateTime,
    ),
    r'expiresAt': PropertySchema(
      id: 4,
      name: r'expiresAt',
      type: IsarType.dateTime,
    ),
    r'isActive': PropertySchema(id: 5, name: r'isActive', type: IsarType.bool),
    r'isCheck': PropertySchema(id: 6, name: r'isCheck', type: IsarType.bool),
    r'isDeleted': PropertySchema(
      id: 7,
      name: r'isDeleted',
      type: IsarType.bool,
    ),
    r'isDraft': PropertySchema(id: 8, name: r'isDraft', type: IsarType.bool),
    r'isSync': PropertySchema(id: 9, name: r'isSync', type: IsarType.bool),
    r'minVotes': PropertySchema(id: 10, name: r'minVotes', type: IsarType.long),
    r'optionTexts': PropertySchema(
      id: 11,
      name: r'optionTexts',
      type: IsarType.stringList,
    ),
    r'position': PropertySchema(id: 12, name: r'position', type: IsarType.long),
    r'question': PropertySchema(
      id: 13,
      name: r'question',
      type: IsarType.string,
    ),
    r'resultsUnlocked': PropertySchema(
      id: 14,
      name: r'resultsUnlocked',
      type: IsarType.bool,
    ),
    r'shareCode': PropertySchema(
      id: 15,
      name: r'shareCode',
      type: IsarType.string,
    ),
    r'totalVoteCount': PropertySchema(
      id: 16,
      name: r'totalVoteCount',
      type: IsarType.long,
    ),
    r'uid': PropertySchema(id: 17, name: r'uid', type: IsarType.string),
    r'updatedAt': PropertySchema(
      id: 18,
      name: r'updatedAt',
      type: IsarType.dateTime,
    ),
    r'voteProgress': PropertySchema(
      id: 19,
      name: r'voteProgress',
      type: IsarType.long,
    ),
  },

  estimateSize: _cachedCardEstimateSize,
  serialize: _cachedCardSerialize,
  deserialize: _cachedCardDeserialize,
  deserializeProp: _cachedCardDeserializeProp,
  idName: r'id',
  indexes: {
    r'uid': IndexSchema(
      id: 8193695471701937315,
      name: r'uid',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'uid',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _cachedCardGetId,
  getLinks: _cachedCardGetLinks,
  attach: _cachedCardAttach,
  version: '3.3.2',
);

int _cachedCardEstimateSize(
  CachedCard object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.cardId.length * 3;
  {
    final value = object.checkColor;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.checkTitle;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.optionTexts.length * 3;
  {
    for (var i = 0; i < object.optionTexts.length; i++) {
      final value = object.optionTexts[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.question.length * 3;
  bytesCount += 3 + object.shareCode.length * 3;
  bytesCount += 3 + object.uid.length * 3;
  return bytesCount;
}

void _cachedCardSerialize(
  CachedCard object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.cardId);
  writer.writeString(offsets[1], object.checkColor);
  writer.writeString(offsets[2], object.checkTitle);
  writer.writeDateTime(offsets[3], object.closedAt);
  writer.writeDateTime(offsets[4], object.expiresAt);
  writer.writeBool(offsets[5], object.isActive);
  writer.writeBool(offsets[6], object.isCheck);
  writer.writeBool(offsets[7], object.isDeleted);
  writer.writeBool(offsets[8], object.isDraft);
  writer.writeBool(offsets[9], object.isSync);
  writer.writeLong(offsets[10], object.minVotes);
  writer.writeStringList(offsets[11], object.optionTexts);
  writer.writeLong(offsets[12], object.position);
  writer.writeString(offsets[13], object.question);
  writer.writeBool(offsets[14], object.resultsUnlocked);
  writer.writeString(offsets[15], object.shareCode);
  writer.writeLong(offsets[16], object.totalVoteCount);
  writer.writeString(offsets[17], object.uid);
  writer.writeDateTime(offsets[18], object.updatedAt);
  writer.writeLong(offsets[19], object.voteProgress);
}

CachedCard _cachedCardDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CachedCard();
  object.cardId = reader.readString(offsets[0]);
  object.checkColor = reader.readStringOrNull(offsets[1]);
  object.checkTitle = reader.readStringOrNull(offsets[2]);
  object.closedAt = reader.readDateTimeOrNull(offsets[3]);
  object.expiresAt = reader.readDateTimeOrNull(offsets[4]);
  object.id = id;
  object.isActive = reader.readBool(offsets[5]);
  object.isCheck = reader.readBool(offsets[6]);
  object.isDeleted = reader.readBool(offsets[7]);
  object.isDraft = reader.readBool(offsets[8]);
  object.isSync = reader.readBool(offsets[9]);
  object.minVotes = reader.readLong(offsets[10]);
  object.optionTexts = reader.readStringList(offsets[11]) ?? [];
  object.position = reader.readLong(offsets[12]);
  object.question = reader.readString(offsets[13]);
  object.resultsUnlocked = reader.readBool(offsets[14]);
  object.shareCode = reader.readString(offsets[15]);
  object.totalVoteCount = reader.readLong(offsets[16]);
  object.uid = reader.readString(offsets[17]);
  object.updatedAt = reader.readDateTime(offsets[18]);
  object.voteProgress = reader.readLong(offsets[19]);
  return object;
}

P _cachedCardDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 4:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 5:
      return (reader.readBool(offset)) as P;
    case 6:
      return (reader.readBool(offset)) as P;
    case 7:
      return (reader.readBool(offset)) as P;
    case 8:
      return (reader.readBool(offset)) as P;
    case 9:
      return (reader.readBool(offset)) as P;
    case 10:
      return (reader.readLong(offset)) as P;
    case 11:
      return (reader.readStringList(offset) ?? []) as P;
    case 12:
      return (reader.readLong(offset)) as P;
    case 13:
      return (reader.readString(offset)) as P;
    case 14:
      return (reader.readBool(offset)) as P;
    case 15:
      return (reader.readString(offset)) as P;
    case 16:
      return (reader.readLong(offset)) as P;
    case 17:
      return (reader.readString(offset)) as P;
    case 18:
      return (reader.readDateTime(offset)) as P;
    case 19:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cachedCardGetId(CachedCard object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _cachedCardGetLinks(CachedCard object) {
  return [];
}

void _cachedCardAttach(IsarCollection<dynamic> col, Id id, CachedCard object) {
  object.id = id;
}

extension CachedCardByIndex on IsarCollection<CachedCard> {
  Future<CachedCard?> getByUid(String uid) {
    return getByIndex(r'uid', [uid]);
  }

  CachedCard? getByUidSync(String uid) {
    return getByIndexSync(r'uid', [uid]);
  }

  Future<bool> deleteByUid(String uid) {
    return deleteByIndex(r'uid', [uid]);
  }

  bool deleteByUidSync(String uid) {
    return deleteByIndexSync(r'uid', [uid]);
  }

  Future<List<CachedCard?>> getAllByUid(List<String> uidValues) {
    final values = uidValues.map((e) => [e]).toList();
    return getAllByIndex(r'uid', values);
  }

  List<CachedCard?> getAllByUidSync(List<String> uidValues) {
    final values = uidValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'uid', values);
  }

  Future<int> deleteAllByUid(List<String> uidValues) {
    final values = uidValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'uid', values);
  }

  int deleteAllByUidSync(List<String> uidValues) {
    final values = uidValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'uid', values);
  }

  Future<Id> putByUid(CachedCard object) {
    return putByIndex(r'uid', object);
  }

  Id putByUidSync(CachedCard object, {bool saveLinks = true}) {
    return putByIndexSync(r'uid', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByUid(List<CachedCard> objects) {
    return putAllByIndex(r'uid', objects);
  }

  List<Id> putAllByUidSync(List<CachedCard> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'uid', objects, saveLinks: saveLinks);
  }
}

extension CachedCardQueryWhereSort
    on QueryBuilder<CachedCard, CachedCard, QWhere> {
  QueryBuilder<CachedCard, CachedCard, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CachedCardQueryWhere
    on QueryBuilder<CachedCard, CachedCard, QWhereClause> {
  QueryBuilder<CachedCard, CachedCard, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<CachedCard, CachedCard, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterWhereClause> idBetween(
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

  QueryBuilder<CachedCard, CachedCard, QAfterWhereClause> uidEqualTo(
    String uid,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'uid', value: [uid]),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterWhereClause> uidNotEqualTo(
    String uid,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'uid',
                lower: [],
                upper: [uid],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'uid',
                lower: [uid],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'uid',
                lower: [uid],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'uid',
                lower: [],
                upper: [uid],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension CachedCardQueryFilter
    on QueryBuilder<CachedCard, CachedCard, QFilterCondition> {
  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> cardIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'cardId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> cardIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'cardId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> cardIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'cardId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> cardIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'cardId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> cardIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'cardId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> cardIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'cardId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> cardIdContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'cardId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> cardIdMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'cardId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> cardIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'cardId', value: ''),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  cardIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'cardId', value: ''),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkColorIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'checkColor'),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkColorIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'checkColor'),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> checkColorEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'checkColor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkColorGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'checkColor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkColorLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'checkColor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> checkColorBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'checkColor',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkColorStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'checkColor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkColorEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'checkColor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkColorContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'checkColor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> checkColorMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'checkColor',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkColorIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'checkColor', value: ''),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkColorIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'checkColor', value: ''),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkTitleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'checkTitle'),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkTitleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'checkTitle'),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> checkTitleEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'checkTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkTitleGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'checkTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkTitleLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'checkTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> checkTitleBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'checkTitle',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkTitleStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'checkTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkTitleEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'checkTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkTitleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'checkTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> checkTitleMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'checkTitle',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkTitleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'checkTitle', value: ''),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  checkTitleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'checkTitle', value: ''),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> closedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'closedAt'),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  closedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'closedAt'),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> closedAtEqualTo(
    DateTime? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'closedAt', value: value),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  closedAtGreaterThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'closedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> closedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'closedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> closedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'closedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  expiresAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'expiresAt'),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  expiresAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'expiresAt'),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> expiresAtEqualTo(
    DateTime? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'expiresAt', value: value),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  expiresAtGreaterThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'expiresAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> expiresAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'expiresAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> expiresAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'expiresAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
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

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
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

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> idBetween(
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

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> isActiveEqualTo(
    bool value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isActive', value: value),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> isCheckEqualTo(
    bool value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isCheck', value: value),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> isDeletedEqualTo(
    bool value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isDeleted', value: value),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> isDraftEqualTo(
    bool value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isDraft', value: value),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> isSyncEqualTo(
    bool value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isSync', value: value),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> minVotesEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'minVotes', value: value),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  minVotesGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'minVotes',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> minVotesLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'minVotes',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> minVotesBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'minVotes',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'optionTexts',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'optionTexts',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'optionTexts',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'optionTexts',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsElementStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'optionTexts',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsElementEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'optionTexts',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'optionTexts',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'optionTexts',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'optionTexts', value: ''),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'optionTexts', value: ''),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'optionTexts', length, true, length, true);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'optionTexts', 0, true, 0, true);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'optionTexts', 0, false, 999999, true);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'optionTexts', 0, true, length, include);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'optionTexts', length, include, 999999, true);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  optionTextsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'optionTexts',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> positionEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'position', value: value),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  positionGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'position',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> positionLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'position',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> positionBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'position',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> questionEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'question',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  questionGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'question',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> questionLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'question',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> questionBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'question',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  questionStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'question',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> questionEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'question',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> questionContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'question',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> questionMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'question',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  questionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'question', value: ''),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  questionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'question', value: ''),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  resultsUnlockedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'resultsUnlocked', value: value),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> shareCodeEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'shareCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  shareCodeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'shareCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> shareCodeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'shareCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> shareCodeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'shareCode',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  shareCodeStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'shareCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> shareCodeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'shareCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> shareCodeContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'shareCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> shareCodeMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'shareCode',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  shareCodeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'shareCode', value: ''),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  shareCodeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'shareCode', value: ''),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  totalVoteCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'totalVoteCount', value: value),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  totalVoteCountGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'totalVoteCount',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  totalVoteCountLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'totalVoteCount',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  totalVoteCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'totalVoteCount',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> uidEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'uid',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> uidGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'uid',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> uidLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'uid',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> uidBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'uid',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> uidStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'uid',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> uidEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'uid',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> uidContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'uid',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> uidMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'uid',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> uidIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'uid', value: ''),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> uidIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'uid', value: ''),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> updatedAtEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'updatedAt', value: value),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  updatedAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'updatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> updatedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'updatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition> updatedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'updatedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  voteProgressEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'voteProgress', value: value),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  voteProgressGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'voteProgress',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  voteProgressLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'voteProgress',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterFilterCondition>
  voteProgressBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'voteProgress',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension CachedCardQueryObject
    on QueryBuilder<CachedCard, CachedCard, QFilterCondition> {}

extension CachedCardQueryLinks
    on QueryBuilder<CachedCard, CachedCard, QFilterCondition> {}

extension CachedCardQuerySortBy
    on QueryBuilder<CachedCard, CachedCard, QSortBy> {
  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByCardId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardId', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByCardIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardId', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByCheckColor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'checkColor', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByCheckColorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'checkColor', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByCheckTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'checkTitle', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByCheckTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'checkTitle', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByClosedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closedAt', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByClosedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closedAt', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByExpiresAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expiresAt', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByExpiresAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expiresAt', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByIsActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByIsActiveDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByIsCheck() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCheck', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByIsCheckDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCheck', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByIsDeleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByIsDeletedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByIsDraft() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDraft', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByIsDraftDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDraft', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByIsSync() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSync', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByIsSyncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSync', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByMinVotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minVotes', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByMinVotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minVotes', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByPosition() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'position', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByPositionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'position', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByQuestion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'question', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByQuestionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'question', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByResultsUnlocked() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resultsUnlocked', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy>
  sortByResultsUnlockedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resultsUnlocked', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByShareCode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shareCode', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByShareCodeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shareCode', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByTotalVoteCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalVoteCount', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy>
  sortByTotalVoteCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalVoteCount', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByUid() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByUidDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByVoteProgress() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'voteProgress', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> sortByVoteProgressDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'voteProgress', Sort.desc);
    });
  }
}

extension CachedCardQuerySortThenBy
    on QueryBuilder<CachedCard, CachedCard, QSortThenBy> {
  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByCardId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardId', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByCardIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardId', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByCheckColor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'checkColor', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByCheckColorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'checkColor', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByCheckTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'checkTitle', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByCheckTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'checkTitle', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByClosedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closedAt', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByClosedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closedAt', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByExpiresAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expiresAt', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByExpiresAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expiresAt', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByIsActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByIsActiveDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByIsCheck() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCheck', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByIsCheckDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCheck', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByIsDeleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByIsDeletedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByIsDraft() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDraft', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByIsDraftDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDraft', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByIsSync() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSync', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByIsSyncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSync', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByMinVotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minVotes', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByMinVotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minVotes', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByPosition() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'position', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByPositionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'position', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByQuestion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'question', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByQuestionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'question', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByResultsUnlocked() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resultsUnlocked', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy>
  thenByResultsUnlockedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resultsUnlocked', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByShareCode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shareCode', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByShareCodeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shareCode', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByTotalVoteCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalVoteCount', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy>
  thenByTotalVoteCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalVoteCount', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByUid() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByUidDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByVoteProgress() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'voteProgress', Sort.asc);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QAfterSortBy> thenByVoteProgressDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'voteProgress', Sort.desc);
    });
  }
}

extension CachedCardQueryWhereDistinct
    on QueryBuilder<CachedCard, CachedCard, QDistinct> {
  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByCardId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cardId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByCheckColor({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'checkColor', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByCheckTitle({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'checkTitle', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByClosedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'closedAt');
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByExpiresAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'expiresAt');
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByIsActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isActive');
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByIsCheck() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isCheck');
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByIsDeleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isDeleted');
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByIsDraft() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isDraft');
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByIsSync() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isSync');
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByMinVotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'minVotes');
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByOptionTexts() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'optionTexts');
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByPosition() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'position');
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByQuestion({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'question', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByResultsUnlocked() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'resultsUnlocked');
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByShareCode({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'shareCode', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByTotalVoteCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalVoteCount');
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByUid({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'uid', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }

  QueryBuilder<CachedCard, CachedCard, QDistinct> distinctByVoteProgress() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'voteProgress');
    });
  }
}

extension CachedCardQueryProperty
    on QueryBuilder<CachedCard, CachedCard, QQueryProperty> {
  QueryBuilder<CachedCard, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<CachedCard, String, QQueryOperations> cardIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cardId');
    });
  }

  QueryBuilder<CachedCard, String?, QQueryOperations> checkColorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'checkColor');
    });
  }

  QueryBuilder<CachedCard, String?, QQueryOperations> checkTitleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'checkTitle');
    });
  }

  QueryBuilder<CachedCard, DateTime?, QQueryOperations> closedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'closedAt');
    });
  }

  QueryBuilder<CachedCard, DateTime?, QQueryOperations> expiresAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'expiresAt');
    });
  }

  QueryBuilder<CachedCard, bool, QQueryOperations> isActiveProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isActive');
    });
  }

  QueryBuilder<CachedCard, bool, QQueryOperations> isCheckProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isCheck');
    });
  }

  QueryBuilder<CachedCard, bool, QQueryOperations> isDeletedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isDeleted');
    });
  }

  QueryBuilder<CachedCard, bool, QQueryOperations> isDraftProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isDraft');
    });
  }

  QueryBuilder<CachedCard, bool, QQueryOperations> isSyncProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isSync');
    });
  }

  QueryBuilder<CachedCard, int, QQueryOperations> minVotesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'minVotes');
    });
  }

  QueryBuilder<CachedCard, List<String>, QQueryOperations>
  optionTextsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'optionTexts');
    });
  }

  QueryBuilder<CachedCard, int, QQueryOperations> positionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'position');
    });
  }

  QueryBuilder<CachedCard, String, QQueryOperations> questionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'question');
    });
  }

  QueryBuilder<CachedCard, bool, QQueryOperations> resultsUnlockedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'resultsUnlocked');
    });
  }

  QueryBuilder<CachedCard, String, QQueryOperations> shareCodeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'shareCode');
    });
  }

  QueryBuilder<CachedCard, int, QQueryOperations> totalVoteCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalVoteCount');
    });
  }

  QueryBuilder<CachedCard, String, QQueryOperations> uidProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'uid');
    });
  }

  QueryBuilder<CachedCard, DateTime, QQueryOperations> updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }

  QueryBuilder<CachedCard, int, QQueryOperations> voteProgressProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'voteProgress');
    });
  }
}
