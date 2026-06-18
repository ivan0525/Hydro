// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_history_entry.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetSearchHistoryEntryCollection on Isar {
  IsarCollection<SearchHistoryEntry> get searchHistoryEntrys =>
      this.collection();
}

const SearchHistoryEntrySchema = CollectionSchema(
  name: r'SearchHistoryEntry',
  id: -924937489064202741,
  properties: {
    r'keyword': PropertySchema(id: 0, name: r'keyword', type: IsarType.string),
    r'resultCount': PropertySchema(
      id: 1,
      name: r'resultCount',
      type: IsarType.long,
    ),
    r'searchedAt': PropertySchema(
      id: 2,
      name: r'searchedAt',
      type: IsarType.dateTime,
    ),
  },

  estimateSize: _searchHistoryEntryEstimateSize,
  serialize: _searchHistoryEntrySerialize,
  deserialize: _searchHistoryEntryDeserialize,
  deserializeProp: _searchHistoryEntryDeserializeProp,
  idName: r'id',
  indexes: {
    r'keyword': IndexSchema(
      id: 5840366397742622134,
      name: r'keyword',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'keyword',
          type: IndexType.hash,
          caseSensitive: false,
        ),
      ],
    ),
    r'searchedAt': IndexSchema(
      id: 4437879492455379665,
      name: r'searchedAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'searchedAt',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _searchHistoryEntryGetId,
  getLinks: _searchHistoryEntryGetLinks,
  attach: _searchHistoryEntryAttach,
  version: '3.3.2',
);

int _searchHistoryEntryEstimateSize(
  SearchHistoryEntry object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.keyword.length * 3;
  return bytesCount;
}

void _searchHistoryEntrySerialize(
  SearchHistoryEntry object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.keyword);
  writer.writeLong(offsets[1], object.resultCount);
  writer.writeDateTime(offsets[2], object.searchedAt);
}

SearchHistoryEntry _searchHistoryEntryDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SearchHistoryEntry();
  object.id = id;
  object.keyword = reader.readString(offsets[0]);
  object.resultCount = reader.readLong(offsets[1]);
  object.searchedAt = reader.readDateTime(offsets[2]);
  return object;
}

P _searchHistoryEntryDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _searchHistoryEntryGetId(SearchHistoryEntry object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _searchHistoryEntryGetLinks(
  SearchHistoryEntry object,
) {
  return [];
}

void _searchHistoryEntryAttach(
  IsarCollection<dynamic> col,
  Id id,
  SearchHistoryEntry object,
) {
  object.id = id;
}

extension SearchHistoryEntryByIndex on IsarCollection<SearchHistoryEntry> {
  Future<SearchHistoryEntry?> getByKeyword(String keyword) {
    return getByIndex(r'keyword', [keyword]);
  }

  SearchHistoryEntry? getByKeywordSync(String keyword) {
    return getByIndexSync(r'keyword', [keyword]);
  }

  Future<bool> deleteByKeyword(String keyword) {
    return deleteByIndex(r'keyword', [keyword]);
  }

  bool deleteByKeywordSync(String keyword) {
    return deleteByIndexSync(r'keyword', [keyword]);
  }

  Future<List<SearchHistoryEntry?>> getAllByKeyword(
    List<String> keywordValues,
  ) {
    final values = keywordValues.map((e) => [e]).toList();
    return getAllByIndex(r'keyword', values);
  }

  List<SearchHistoryEntry?> getAllByKeywordSync(List<String> keywordValues) {
    final values = keywordValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'keyword', values);
  }

  Future<int> deleteAllByKeyword(List<String> keywordValues) {
    final values = keywordValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'keyword', values);
  }

  int deleteAllByKeywordSync(List<String> keywordValues) {
    final values = keywordValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'keyword', values);
  }

  Future<Id> putByKeyword(SearchHistoryEntry object) {
    return putByIndex(r'keyword', object);
  }

  Id putByKeywordSync(SearchHistoryEntry object, {bool saveLinks = true}) {
    return putByIndexSync(r'keyword', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByKeyword(List<SearchHistoryEntry> objects) {
    return putAllByIndex(r'keyword', objects);
  }

  List<Id> putAllByKeywordSync(
    List<SearchHistoryEntry> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'keyword', objects, saveLinks: saveLinks);
  }
}

extension SearchHistoryEntryQueryWhereSort
    on QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QWhere> {
  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterWhere>
  anySearchedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'searchedAt'),
      );
    });
  }
}

extension SearchHistoryEntryQueryWhere
    on QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QWhereClause> {
  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterWhereClause>
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterWhereClause>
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

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterWhereClause>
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

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterWhereClause>
  keywordEqualTo(String keyword) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'keyword', value: [keyword]),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterWhereClause>
  keywordNotEqualTo(String keyword) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'keyword',
                lower: [],
                upper: [keyword],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'keyword',
                lower: [keyword],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'keyword',
                lower: [keyword],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'keyword',
                lower: [],
                upper: [keyword],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterWhereClause>
  searchedAtEqualTo(DateTime searchedAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'searchedAt', value: [searchedAt]),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterWhereClause>
  searchedAtNotEqualTo(DateTime searchedAt) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'searchedAt',
                lower: [],
                upper: [searchedAt],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'searchedAt',
                lower: [searchedAt],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'searchedAt',
                lower: [searchedAt],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'searchedAt',
                lower: [],
                upper: [searchedAt],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterWhereClause>
  searchedAtGreaterThan(DateTime searchedAt, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'searchedAt',
          lower: [searchedAt],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterWhereClause>
  searchedAtLessThan(DateTime searchedAt, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'searchedAt',
          lower: [],
          upper: [searchedAt],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterWhereClause>
  searchedAtBetween(
    DateTime lowerSearchedAt,
    DateTime upperSearchedAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'searchedAt',
          lower: [lowerSearchedAt],
          includeLower: includeLower,
          upper: [upperSearchedAt],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension SearchHistoryEntryQueryFilter
    on QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QFilterCondition> {
  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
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

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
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

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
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

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  keywordEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'keyword',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  keywordGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'keyword',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  keywordLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'keyword',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  keywordBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'keyword',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  keywordStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'keyword',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  keywordEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'keyword',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  keywordContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'keyword',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  keywordMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'keyword',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  keywordIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'keyword', value: ''),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  keywordIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'keyword', value: ''),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  resultCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'resultCount', value: value),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  resultCountGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'resultCount',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  resultCountLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'resultCount',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  resultCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'resultCount',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  searchedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'searchedAt', value: value),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  searchedAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'searchedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  searchedAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'searchedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterFilterCondition>
  searchedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'searchedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension SearchHistoryEntryQueryObject
    on QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QFilterCondition> {}

extension SearchHistoryEntryQueryLinks
    on QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QFilterCondition> {}

extension SearchHistoryEntryQuerySortBy
    on QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QSortBy> {
  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterSortBy>
  sortByKeyword() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keyword', Sort.asc);
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterSortBy>
  sortByKeywordDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keyword', Sort.desc);
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterSortBy>
  sortByResultCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resultCount', Sort.asc);
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterSortBy>
  sortByResultCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resultCount', Sort.desc);
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterSortBy>
  sortBySearchedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'searchedAt', Sort.asc);
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterSortBy>
  sortBySearchedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'searchedAt', Sort.desc);
    });
  }
}

extension SearchHistoryEntryQuerySortThenBy
    on QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QSortThenBy> {
  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterSortBy>
  thenByKeyword() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keyword', Sort.asc);
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterSortBy>
  thenByKeywordDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keyword', Sort.desc);
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterSortBy>
  thenByResultCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resultCount', Sort.asc);
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterSortBy>
  thenByResultCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resultCount', Sort.desc);
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterSortBy>
  thenBySearchedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'searchedAt', Sort.asc);
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QAfterSortBy>
  thenBySearchedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'searchedAt', Sort.desc);
    });
  }
}

extension SearchHistoryEntryQueryWhereDistinct
    on QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QDistinct> {
  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QDistinct>
  distinctByKeyword({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'keyword', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QDistinct>
  distinctByResultCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'resultCount');
    });
  }

  QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QDistinct>
  distinctBySearchedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'searchedAt');
    });
  }
}

extension SearchHistoryEntryQueryProperty
    on QueryBuilder<SearchHistoryEntry, SearchHistoryEntry, QQueryProperty> {
  QueryBuilder<SearchHistoryEntry, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<SearchHistoryEntry, String, QQueryOperations> keywordProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'keyword');
    });
  }

  QueryBuilder<SearchHistoryEntry, int, QQueryOperations>
  resultCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'resultCount');
    });
  }

  QueryBuilder<SearchHistoryEntry, DateTime, QQueryOperations>
  searchedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'searchedAt');
    });
  }
}
