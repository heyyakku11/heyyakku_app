// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cached_feed_card.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCachedFeedCardCollection on Isar {
  IsarCollection<CachedFeedCard> get cachedFeedCards => this.collection();
}

const CachedFeedCardSchema = CollectionSchema(
  name: r'CachedFeedCard',
  id: -6471988053529694521,
  properties: {
    r'bucket': PropertySchema(id: 0, name: r'bucket', type: IsarType.string),
    r'checkId': PropertySchema(id: 1, name: r'checkId', type: IsarType.string),
    r'consumedByUser': PropertySchema(
      id: 2,
      name: r'consumedByUser',
      type: IsarType.bool,
    ),
    r'isSaved': PropertySchema(id: 3, name: r'isSaved', type: IsarType.bool),
    r'isSync': PropertySchema(id: 4, name: r'isSync', type: IsarType.bool),
    r'payload': PropertySchema(id: 5, name: r'payload', type: IsarType.string),
    r'position': PropertySchema(id: 6, name: r'position', type: IsarType.long),
    r'uid': PropertySchema(id: 7, name: r'uid', type: IsarType.string),
    r'updatedAt': PropertySchema(
      id: 8,
      name: r'updatedAt',
      type: IsarType.dateTime,
    ),
  },

  estimateSize: _cachedFeedCardEstimateSize,
  serialize: _cachedFeedCardSerialize,
  deserialize: _cachedFeedCardDeserialize,
  deserializeProp: _cachedFeedCardDeserializeProp,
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
    r'bucket': IndexSchema(
      id: 171316046875558403,
      name: r'bucket',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'bucket',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _cachedFeedCardGetId,
  getLinks: _cachedFeedCardGetLinks,
  attach: _cachedFeedCardAttach,
  version: '3.3.2',
);

int _cachedFeedCardEstimateSize(
  CachedFeedCard object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.bucket.length * 3;
  bytesCount += 3 + object.checkId.length * 3;
  bytesCount += 3 + object.payload.length * 3;
  bytesCount += 3 + object.uid.length * 3;
  return bytesCount;
}

void _cachedFeedCardSerialize(
  CachedFeedCard object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.bucket);
  writer.writeString(offsets[1], object.checkId);
  writer.writeBool(offsets[2], object.consumedByUser);
  writer.writeBool(offsets[3], object.isSaved);
  writer.writeBool(offsets[4], object.isSync);
  writer.writeString(offsets[5], object.payload);
  writer.writeLong(offsets[6], object.position);
  writer.writeString(offsets[7], object.uid);
  writer.writeDateTime(offsets[8], object.updatedAt);
}

CachedFeedCard _cachedFeedCardDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CachedFeedCard();
  object.bucket = reader.readString(offsets[0]);
  object.checkId = reader.readString(offsets[1]);
  object.consumedByUser = reader.readBool(offsets[2]);
  object.id = id;
  object.isSaved = reader.readBool(offsets[3]);
  object.isSync = reader.readBool(offsets[4]);
  object.payload = reader.readString(offsets[5]);
  object.position = reader.readLong(offsets[6]);
  object.uid = reader.readString(offsets[7]);
  object.updatedAt = reader.readDateTime(offsets[8]);
  return object;
}

P _cachedFeedCardDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readBool(offset)) as P;
    case 4:
      return (reader.readBool(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readLong(offset)) as P;
    case 7:
      return (reader.readString(offset)) as P;
    case 8:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cachedFeedCardGetId(CachedFeedCard object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _cachedFeedCardGetLinks(CachedFeedCard object) {
  return [];
}

void _cachedFeedCardAttach(
  IsarCollection<dynamic> col,
  Id id,
  CachedFeedCard object,
) {
  object.id = id;
}

extension CachedFeedCardByIndex on IsarCollection<CachedFeedCard> {
  Future<CachedFeedCard?> getByUid(String uid) {
    return getByIndex(r'uid', [uid]);
  }

  CachedFeedCard? getByUidSync(String uid) {
    return getByIndexSync(r'uid', [uid]);
  }

  Future<bool> deleteByUid(String uid) {
    return deleteByIndex(r'uid', [uid]);
  }

  bool deleteByUidSync(String uid) {
    return deleteByIndexSync(r'uid', [uid]);
  }

  Future<List<CachedFeedCard?>> getAllByUid(List<String> uidValues) {
    final values = uidValues.map((e) => [e]).toList();
    return getAllByIndex(r'uid', values);
  }

  List<CachedFeedCard?> getAllByUidSync(List<String> uidValues) {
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

  Future<Id> putByUid(CachedFeedCard object) {
    return putByIndex(r'uid', object);
  }

  Id putByUidSync(CachedFeedCard object, {bool saveLinks = true}) {
    return putByIndexSync(r'uid', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByUid(List<CachedFeedCard> objects) {
    return putAllByIndex(r'uid', objects);
  }

  List<Id> putAllByUidSync(
    List<CachedFeedCard> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'uid', objects, saveLinks: saveLinks);
  }
}

extension CachedFeedCardQueryWhereSort
    on QueryBuilder<CachedFeedCard, CachedFeedCard, QWhere> {
  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CachedFeedCardQueryWhere
    on QueryBuilder<CachedFeedCard, CachedFeedCard, QWhereClause> {
  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterWhereClause> idEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterWhereClause> idNotEqualTo(
    Id id,
  ) {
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterWhereClause> idBetween(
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterWhereClause> uidEqualTo(
    String uid,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'uid', value: [uid]),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterWhereClause> uidNotEqualTo(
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterWhereClause> bucketEqualTo(
    String bucket,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'bucket', value: [bucket]),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterWhereClause>
  bucketNotEqualTo(String bucket) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'bucket',
                lower: [],
                upper: [bucket],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'bucket',
                lower: [bucket],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'bucket',
                lower: [bucket],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'bucket',
                lower: [],
                upper: [bucket],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension CachedFeedCardQueryFilter
    on QueryBuilder<CachedFeedCard, CachedFeedCard, QFilterCondition> {
  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  bucketEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'bucket',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  bucketGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'bucket',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  bucketLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'bucket',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  bucketBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'bucket',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  bucketStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'bucket',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  bucketEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'bucket',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  bucketContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'bucket',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  bucketMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'bucket',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  bucketIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'bucket', value: ''),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  bucketIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'bucket', value: ''),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  checkIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'checkId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  checkIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'checkId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  checkIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'checkId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  checkIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'checkId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  checkIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'checkId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  checkIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'checkId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  checkIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'checkId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  checkIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'checkId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  checkIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'checkId', value: ''),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  checkIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'checkId', value: ''),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  consumedByUserEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'consumedByUser', value: value),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition> idBetween(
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  isSavedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isSaved', value: value),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  isSyncEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isSync', value: value),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  payloadEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'payload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  payloadGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'payload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  payloadLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'payload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  payloadBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'payload',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  payloadStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'payload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  payloadEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'payload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  payloadContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'payload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  payloadMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'payload',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  payloadIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'payload', value: ''),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  payloadIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'payload', value: ''),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  positionEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'position', value: value),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  positionLessThan(int value, {bool include = false}) {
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  positionBetween(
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  uidEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  uidGreaterThan(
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  uidLessThan(String value, {bool include = false, bool caseSensitive = true}) {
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  uidBetween(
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  uidStartsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  uidEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  uidContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  uidMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  uidIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'uid', value: ''),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  uidIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'uid', value: ''),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  updatedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'updatedAt', value: value),
      );
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  updatedAtLessThan(DateTime value, {bool include = false}) {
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

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterFilterCondition>
  updatedAtBetween(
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
}

extension CachedFeedCardQueryObject
    on QueryBuilder<CachedFeedCard, CachedFeedCard, QFilterCondition> {}

extension CachedFeedCardQueryLinks
    on QueryBuilder<CachedFeedCard, CachedFeedCard, QFilterCondition> {}

extension CachedFeedCardQuerySortBy
    on QueryBuilder<CachedFeedCard, CachedFeedCard, QSortBy> {
  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> sortByBucket() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bucket', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  sortByBucketDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bucket', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> sortByCheckId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'checkId', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  sortByCheckIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'checkId', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  sortByConsumedByUser() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'consumedByUser', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  sortByConsumedByUserDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'consumedByUser', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> sortByIsSaved() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSaved', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  sortByIsSavedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSaved', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> sortByIsSync() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSync', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  sortByIsSyncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSync', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> sortByPayload() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'payload', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  sortByPayloadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'payload', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> sortByPosition() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'position', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  sortByPositionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'position', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> sortByUid() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> sortByUidDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension CachedFeedCardQuerySortThenBy
    on QueryBuilder<CachedFeedCard, CachedFeedCard, QSortThenBy> {
  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> thenByBucket() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bucket', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  thenByBucketDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bucket', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> thenByCheckId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'checkId', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  thenByCheckIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'checkId', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  thenByConsumedByUser() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'consumedByUser', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  thenByConsumedByUserDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'consumedByUser', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> thenByIsSaved() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSaved', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  thenByIsSavedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSaved', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> thenByIsSync() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSync', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  thenByIsSyncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSync', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> thenByPayload() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'payload', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  thenByPayloadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'payload', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> thenByPosition() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'position', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  thenByPositionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'position', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> thenByUid() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> thenByUidDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.desc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy> thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QAfterSortBy>
  thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension CachedFeedCardQueryWhereDistinct
    on QueryBuilder<CachedFeedCard, CachedFeedCard, QDistinct> {
  QueryBuilder<CachedFeedCard, CachedFeedCard, QDistinct> distinctByBucket({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'bucket', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QDistinct> distinctByCheckId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'checkId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QDistinct>
  distinctByConsumedByUser() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'consumedByUser');
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QDistinct> distinctByIsSaved() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isSaved');
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QDistinct> distinctByIsSync() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isSync');
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QDistinct> distinctByPayload({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'payload', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QDistinct> distinctByPosition() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'position');
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QDistinct> distinctByUid({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'uid', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedFeedCard, CachedFeedCard, QDistinct>
  distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }
}

extension CachedFeedCardQueryProperty
    on QueryBuilder<CachedFeedCard, CachedFeedCard, QQueryProperty> {
  QueryBuilder<CachedFeedCard, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<CachedFeedCard, String, QQueryOperations> bucketProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'bucket');
    });
  }

  QueryBuilder<CachedFeedCard, String, QQueryOperations> checkIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'checkId');
    });
  }

  QueryBuilder<CachedFeedCard, bool, QQueryOperations>
  consumedByUserProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'consumedByUser');
    });
  }

  QueryBuilder<CachedFeedCard, bool, QQueryOperations> isSavedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isSaved');
    });
  }

  QueryBuilder<CachedFeedCard, bool, QQueryOperations> isSyncProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isSync');
    });
  }

  QueryBuilder<CachedFeedCard, String, QQueryOperations> payloadProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'payload');
    });
  }

  QueryBuilder<CachedFeedCard, int, QQueryOperations> positionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'position');
    });
  }

  QueryBuilder<CachedFeedCard, String, QQueryOperations> uidProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'uid');
    });
  }

  QueryBuilder<CachedFeedCard, DateTime, QQueryOperations> updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }
}
