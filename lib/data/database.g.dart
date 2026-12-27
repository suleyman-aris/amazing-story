// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $WordsTable extends Words with TableInfo<$WordsTable, Word> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _lemmaMeta = const VerificationMeta('lemma');
  @override
  late final GeneratedColumn<String> lemma = GeneratedColumn<String>(
    'lemma',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trLemmaMeta = const VerificationMeta(
    'trLemma',
  );
  @override
  late final GeneratedColumn<String> trLemma = GeneratedColumn<String>(
    'tr_lemma',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('learning'),
  );
  static const VerificationMeta _clickCountMeta = const VerificationMeta(
    'clickCount',
  );
  @override
  late final GeneratedColumn<int> clickCount = GeneratedColumn<int>(
    'click_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastClickedStoryIdMeta =
      const VerificationMeta('lastClickedStoryId');
  @override
  late final GeneratedColumn<int> lastClickedStoryId = GeneratedColumn<int>(
    'last_clicked_story_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appearancesSinceClickMeta =
      const VerificationMeta('appearancesSinceClick');
  @override
  late final GeneratedColumn<int> appearancesSinceClick = GeneratedColumn<int>(
    'appearances_since_click',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _learnedAtStoryCountMeta =
      const VerificationMeta('learnedAtStoryCount');
  @override
  late final GeneratedColumn<int> learnedAtStoryCount = GeneratedColumn<int>(
    'learned_at_story_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstSeenAtMeta = const VerificationMeta(
    'firstSeenAt',
  );
  @override
  late final GeneratedColumn<DateTime> firstSeenAt = GeneratedColumn<DateTime>(
    'first_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _learnedAtMeta = const VerificationMeta(
    'learnedAt',
  );
  @override
  late final GeneratedColumn<DateTime> learnedAt = GeneratedColumn<DateTime>(
    'learned_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewDoneMeta = const VerificationMeta(
    'reviewDone',
  );
  @override
  late final GeneratedColumn<bool> reviewDone = GeneratedColumn<bool>(
    'review_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("review_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    lemma,
    trLemma,
    state,
    clickCount,
    lastClickedStoryId,
    appearancesSinceClick,
    learnedAtStoryCount,
    firstSeenAt,
    learnedAt,
    reviewDone,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'words';
  @override
  VerificationContext validateIntegrity(
    Insertable<Word> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('lemma')) {
      context.handle(
        _lemmaMeta,
        lemma.isAcceptableOrUnknown(data['lemma']!, _lemmaMeta),
      );
    } else if (isInserting) {
      context.missing(_lemmaMeta);
    }
    if (data.containsKey('tr_lemma')) {
      context.handle(
        _trLemmaMeta,
        trLemma.isAcceptableOrUnknown(data['tr_lemma']!, _trLemmaMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('click_count')) {
      context.handle(
        _clickCountMeta,
        clickCount.isAcceptableOrUnknown(data['click_count']!, _clickCountMeta),
      );
    }
    if (data.containsKey('last_clicked_story_id')) {
      context.handle(
        _lastClickedStoryIdMeta,
        lastClickedStoryId.isAcceptableOrUnknown(
          data['last_clicked_story_id']!,
          _lastClickedStoryIdMeta,
        ),
      );
    }
    if (data.containsKey('appearances_since_click')) {
      context.handle(
        _appearancesSinceClickMeta,
        appearancesSinceClick.isAcceptableOrUnknown(
          data['appearances_since_click']!,
          _appearancesSinceClickMeta,
        ),
      );
    }
    if (data.containsKey('learned_at_story_count')) {
      context.handle(
        _learnedAtStoryCountMeta,
        learnedAtStoryCount.isAcceptableOrUnknown(
          data['learned_at_story_count']!,
          _learnedAtStoryCountMeta,
        ),
      );
    }
    if (data.containsKey('first_seen_at')) {
      context.handle(
        _firstSeenAtMeta,
        firstSeenAt.isAcceptableOrUnknown(
          data['first_seen_at']!,
          _firstSeenAtMeta,
        ),
      );
    }
    if (data.containsKey('learned_at')) {
      context.handle(
        _learnedAtMeta,
        learnedAt.isAcceptableOrUnknown(data['learned_at']!, _learnedAtMeta),
      );
    }
    if (data.containsKey('review_done')) {
      context.handle(
        _reviewDoneMeta,
        reviewDone.isAcceptableOrUnknown(data['review_done']!, _reviewDoneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {lemma};
  @override
  Word map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Word(
      lemma: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lemma'],
      )!,
      trLemma: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tr_lemma'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      clickCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}click_count'],
      )!,
      lastClickedStoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_clicked_story_id'],
      ),
      appearancesSinceClick: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}appearances_since_click'],
      )!,
      learnedAtStoryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}learned_at_story_count'],
      ),
      firstSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_seen_at'],
      )!,
      learnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}learned_at'],
      ),
      reviewDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}review_done'],
      )!,
    );
  }

  @override
  $WordsTable createAlias(String alias) {
    return $WordsTable(attachedDatabase, alias);
  }
}

class Word extends DataClass implements Insertable<Word> {
  final String lemma;
  final String trLemma;

  /// WordState.name: learning, reinforcing, learned, review
  final String state;
  final int clickCount;
  final int? lastClickedStoryId;

  /// Completed stories where the word appeared and was NOT clicked, in a row.
  final int appearancesSinceClick;

  /// Total finished-story count at the moment the word became Learned.
  final int? learnedAtStoryCount;
  final DateTime firstSeenAt;

  /// When the word last became Learned (weekly chart on Progress).
  final DateTime? learnedAt;

  /// True once the word passed its Review: stays Learned for good.
  final bool reviewDone;
  const Word({
    required this.lemma,
    required this.trLemma,
    required this.state,
    required this.clickCount,
    this.lastClickedStoryId,
    required this.appearancesSinceClick,
    this.learnedAtStoryCount,
    required this.firstSeenAt,
    this.learnedAt,
    required this.reviewDone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['lemma'] = Variable<String>(lemma);
    map['tr_lemma'] = Variable<String>(trLemma);
    map['state'] = Variable<String>(state);
    map['click_count'] = Variable<int>(clickCount);
    if (!nullToAbsent || lastClickedStoryId != null) {
      map['last_clicked_story_id'] = Variable<int>(lastClickedStoryId);
    }
    map['appearances_since_click'] = Variable<int>(appearancesSinceClick);
    if (!nullToAbsent || learnedAtStoryCount != null) {
      map['learned_at_story_count'] = Variable<int>(learnedAtStoryCount);
    }
    map['first_seen_at'] = Variable<DateTime>(firstSeenAt);
    if (!nullToAbsent || learnedAt != null) {
      map['learned_at'] = Variable<DateTime>(learnedAt);
    }
    map['review_done'] = Variable<bool>(reviewDone);
    return map;
  }

  WordsCompanion toCompanion(bool nullToAbsent) {
    return WordsCompanion(
      lemma: Value(lemma),
      trLemma: Value(trLemma),
      state: Value(state),
      clickCount: Value(clickCount),
      lastClickedStoryId: lastClickedStoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastClickedStoryId),
      appearancesSinceClick: Value(appearancesSinceClick),
      learnedAtStoryCount: learnedAtStoryCount == null && nullToAbsent
          ? const Value.absent()
          : Value(learnedAtStoryCount),
      firstSeenAt: Value(firstSeenAt),
      learnedAt: learnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(learnedAt),
      reviewDone: Value(reviewDone),
    );
  }

  factory Word.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Word(
      lemma: serializer.fromJson<String>(json['lemma']),
      trLemma: serializer.fromJson<String>(json['trLemma']),
      state: serializer.fromJson<String>(json['state']),
      clickCount: serializer.fromJson<int>(json['clickCount']),
      lastClickedStoryId: serializer.fromJson<int?>(json['lastClickedStoryId']),
      appearancesSinceClick: serializer.fromJson<int>(
        json['appearancesSinceClick'],
      ),
      learnedAtStoryCount: serializer.fromJson<int?>(
        json['learnedAtStoryCount'],
      ),
      firstSeenAt: serializer.fromJson<DateTime>(json['firstSeenAt']),
      learnedAt: serializer.fromJson<DateTime?>(json['learnedAt']),
      reviewDone: serializer.fromJson<bool>(json['reviewDone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'lemma': serializer.toJson<String>(lemma),
      'trLemma': serializer.toJson<String>(trLemma),
      'state': serializer.toJson<String>(state),
      'clickCount': serializer.toJson<int>(clickCount),
      'lastClickedStoryId': serializer.toJson<int?>(lastClickedStoryId),
      'appearancesSinceClick': serializer.toJson<int>(appearancesSinceClick),
      'learnedAtStoryCount': serializer.toJson<int?>(learnedAtStoryCount),
      'firstSeenAt': serializer.toJson<DateTime>(firstSeenAt),
      'learnedAt': serializer.toJson<DateTime?>(learnedAt),
      'reviewDone': serializer.toJson<bool>(reviewDone),
    };
  }

  Word copyWith({
    String? lemma,
    String? trLemma,
    String? state,
    int? clickCount,
    Value<int?> lastClickedStoryId = const Value.absent(),
    int? appearancesSinceClick,
    Value<int?> learnedAtStoryCount = const Value.absent(),
    DateTime? firstSeenAt,
    Value<DateTime?> learnedAt = const Value.absent(),
    bool? reviewDone,
  }) => Word(
    lemma: lemma ?? this.lemma,
    trLemma: trLemma ?? this.trLemma,
    state: state ?? this.state,
    clickCount: clickCount ?? this.clickCount,
    lastClickedStoryId: lastClickedStoryId.present
        ? lastClickedStoryId.value
        : this.lastClickedStoryId,
    appearancesSinceClick: appearancesSinceClick ?? this.appearancesSinceClick,
    learnedAtStoryCount: learnedAtStoryCount.present
        ? learnedAtStoryCount.value
        : this.learnedAtStoryCount,
    firstSeenAt: firstSeenAt ?? this.firstSeenAt,
    learnedAt: learnedAt.present ? learnedAt.value : this.learnedAt,
    reviewDone: reviewDone ?? this.reviewDone,
  );
  Word copyWithCompanion(WordsCompanion data) {
    return Word(
      lemma: data.lemma.present ? data.lemma.value : this.lemma,
      trLemma: data.trLemma.present ? data.trLemma.value : this.trLemma,
      state: data.state.present ? data.state.value : this.state,
      clickCount: data.clickCount.present
          ? data.clickCount.value
          : this.clickCount,
      lastClickedStoryId: data.lastClickedStoryId.present
          ? data.lastClickedStoryId.value
          : this.lastClickedStoryId,
      appearancesSinceClick: data.appearancesSinceClick.present
          ? data.appearancesSinceClick.value
          : this.appearancesSinceClick,
      learnedAtStoryCount: data.learnedAtStoryCount.present
          ? data.learnedAtStoryCount.value
          : this.learnedAtStoryCount,
      firstSeenAt: data.firstSeenAt.present
          ? data.firstSeenAt.value
          : this.firstSeenAt,
      learnedAt: data.learnedAt.present ? data.learnedAt.value : this.learnedAt,
      reviewDone: data.reviewDone.present
          ? data.reviewDone.value
          : this.reviewDone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Word(')
          ..write('lemma: $lemma, ')
          ..write('trLemma: $trLemma, ')
          ..write('state: $state, ')
          ..write('clickCount: $clickCount, ')
          ..write('lastClickedStoryId: $lastClickedStoryId, ')
          ..write('appearancesSinceClick: $appearancesSinceClick, ')
          ..write('learnedAtStoryCount: $learnedAtStoryCount, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('learnedAt: $learnedAt, ')
          ..write('reviewDone: $reviewDone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    lemma,
    trLemma,
    state,
    clickCount,
    lastClickedStoryId,
    appearancesSinceClick,
    learnedAtStoryCount,
    firstSeenAt,
    learnedAt,
    reviewDone,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Word &&
          other.lemma == this.lemma &&
          other.trLemma == this.trLemma &&
          other.state == this.state &&
          other.clickCount == this.clickCount &&
          other.lastClickedStoryId == this.lastClickedStoryId &&
          other.appearancesSinceClick == this.appearancesSinceClick &&
          other.learnedAtStoryCount == this.learnedAtStoryCount &&
          other.firstSeenAt == this.firstSeenAt &&
          other.learnedAt == this.learnedAt &&
          other.reviewDone == this.reviewDone);
}

class WordsCompanion extends UpdateCompanion<Word> {
  final Value<String> lemma;
  final Value<String> trLemma;
  final Value<String> state;
  final Value<int> clickCount;
  final Value<int?> lastClickedStoryId;
  final Value<int> appearancesSinceClick;
  final Value<int?> learnedAtStoryCount;
  final Value<DateTime> firstSeenAt;
  final Value<DateTime?> learnedAt;
  final Value<bool> reviewDone;
  final Value<int> rowid;
  const WordsCompanion({
    this.lemma = const Value.absent(),
    this.trLemma = const Value.absent(),
    this.state = const Value.absent(),
    this.clickCount = const Value.absent(),
    this.lastClickedStoryId = const Value.absent(),
    this.appearancesSinceClick = const Value.absent(),
    this.learnedAtStoryCount = const Value.absent(),
    this.firstSeenAt = const Value.absent(),
    this.learnedAt = const Value.absent(),
    this.reviewDone = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordsCompanion.insert({
    required String lemma,
    this.trLemma = const Value.absent(),
    this.state = const Value.absent(),
    this.clickCount = const Value.absent(),
    this.lastClickedStoryId = const Value.absent(),
    this.appearancesSinceClick = const Value.absent(),
    this.learnedAtStoryCount = const Value.absent(),
    this.firstSeenAt = const Value.absent(),
    this.learnedAt = const Value.absent(),
    this.reviewDone = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : lemma = Value(lemma);
  static Insertable<Word> custom({
    Expression<String>? lemma,
    Expression<String>? trLemma,
    Expression<String>? state,
    Expression<int>? clickCount,
    Expression<int>? lastClickedStoryId,
    Expression<int>? appearancesSinceClick,
    Expression<int>? learnedAtStoryCount,
    Expression<DateTime>? firstSeenAt,
    Expression<DateTime>? learnedAt,
    Expression<bool>? reviewDone,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (lemma != null) 'lemma': lemma,
      if (trLemma != null) 'tr_lemma': trLemma,
      if (state != null) 'state': state,
      if (clickCount != null) 'click_count': clickCount,
      if (lastClickedStoryId != null)
        'last_clicked_story_id': lastClickedStoryId,
      if (appearancesSinceClick != null)
        'appearances_since_click': appearancesSinceClick,
      if (learnedAtStoryCount != null)
        'learned_at_story_count': learnedAtStoryCount,
      if (firstSeenAt != null) 'first_seen_at': firstSeenAt,
      if (learnedAt != null) 'learned_at': learnedAt,
      if (reviewDone != null) 'review_done': reviewDone,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordsCompanion copyWith({
    Value<String>? lemma,
    Value<String>? trLemma,
    Value<String>? state,
    Value<int>? clickCount,
    Value<int?>? lastClickedStoryId,
    Value<int>? appearancesSinceClick,
    Value<int?>? learnedAtStoryCount,
    Value<DateTime>? firstSeenAt,
    Value<DateTime?>? learnedAt,
    Value<bool>? reviewDone,
    Value<int>? rowid,
  }) {
    return WordsCompanion(
      lemma: lemma ?? this.lemma,
      trLemma: trLemma ?? this.trLemma,
      state: state ?? this.state,
      clickCount: clickCount ?? this.clickCount,
      lastClickedStoryId: lastClickedStoryId ?? this.lastClickedStoryId,
      appearancesSinceClick:
          appearancesSinceClick ?? this.appearancesSinceClick,
      learnedAtStoryCount: learnedAtStoryCount ?? this.learnedAtStoryCount,
      firstSeenAt: firstSeenAt ?? this.firstSeenAt,
      learnedAt: learnedAt ?? this.learnedAt,
      reviewDone: reviewDone ?? this.reviewDone,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (lemma.present) {
      map['lemma'] = Variable<String>(lemma.value);
    }
    if (trLemma.present) {
      map['tr_lemma'] = Variable<String>(trLemma.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (clickCount.present) {
      map['click_count'] = Variable<int>(clickCount.value);
    }
    if (lastClickedStoryId.present) {
      map['last_clicked_story_id'] = Variable<int>(lastClickedStoryId.value);
    }
    if (appearancesSinceClick.present) {
      map['appearances_since_click'] = Variable<int>(
        appearancesSinceClick.value,
      );
    }
    if (learnedAtStoryCount.present) {
      map['learned_at_story_count'] = Variable<int>(learnedAtStoryCount.value);
    }
    if (firstSeenAt.present) {
      map['first_seen_at'] = Variable<DateTime>(firstSeenAt.value);
    }
    if (learnedAt.present) {
      map['learned_at'] = Variable<DateTime>(learnedAt.value);
    }
    if (reviewDone.present) {
      map['review_done'] = Variable<bool>(reviewDone.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordsCompanion(')
          ..write('lemma: $lemma, ')
          ..write('trLemma: $trLemma, ')
          ..write('state: $state, ')
          ..write('clickCount: $clickCount, ')
          ..write('lastClickedStoryId: $lastClickedStoryId, ')
          ..write('appearancesSinceClick: $appearancesSinceClick, ')
          ..write('learnedAtStoryCount: $learnedAtStoryCount, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('learnedAt: $learnedAt, ')
          ..write('reviewDone: $reviewDone, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordFormsTable extends WordForms
    with TableInfo<$WordFormsTable, WordForm> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordFormsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _lemmaMeta = const VerificationMeta('lemma');
  @override
  late final GeneratedColumn<String> lemma = GeneratedColumn<String>(
    'lemma',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES words (lemma)',
    ),
  );
  static const VerificationMeta _surfaceMeta = const VerificationMeta(
    'surface',
  );
  @override
  late final GeneratedColumn<String> surface = GeneratedColumn<String>(
    'surface',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [lemma, surface];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_forms';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordForm> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('lemma')) {
      context.handle(
        _lemmaMeta,
        lemma.isAcceptableOrUnknown(data['lemma']!, _lemmaMeta),
      );
    } else if (isInserting) {
      context.missing(_lemmaMeta);
    }
    if (data.containsKey('surface')) {
      context.handle(
        _surfaceMeta,
        surface.isAcceptableOrUnknown(data['surface']!, _surfaceMeta),
      );
    } else if (isInserting) {
      context.missing(_surfaceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {lemma, surface};
  @override
  WordForm map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordForm(
      lemma: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lemma'],
      )!,
      surface: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}surface'],
      )!,
    );
  }

  @override
  $WordFormsTable createAlias(String alias) {
    return $WordFormsTable(attachedDatabase, alias);
  }
}

class WordForm extends DataClass implements Insertable<WordForm> {
  final String lemma;
  final String surface;
  const WordForm({required this.lemma, required this.surface});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['lemma'] = Variable<String>(lemma);
    map['surface'] = Variable<String>(surface);
    return map;
  }

  WordFormsCompanion toCompanion(bool nullToAbsent) {
    return WordFormsCompanion(lemma: Value(lemma), surface: Value(surface));
  }

  factory WordForm.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordForm(
      lemma: serializer.fromJson<String>(json['lemma']),
      surface: serializer.fromJson<String>(json['surface']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'lemma': serializer.toJson<String>(lemma),
      'surface': serializer.toJson<String>(surface),
    };
  }

  WordForm copyWith({String? lemma, String? surface}) =>
      WordForm(lemma: lemma ?? this.lemma, surface: surface ?? this.surface);
  WordForm copyWithCompanion(WordFormsCompanion data) {
    return WordForm(
      lemma: data.lemma.present ? data.lemma.value : this.lemma,
      surface: data.surface.present ? data.surface.value : this.surface,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordForm(')
          ..write('lemma: $lemma, ')
          ..write('surface: $surface')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(lemma, surface);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordForm &&
          other.lemma == this.lemma &&
          other.surface == this.surface);
}

class WordFormsCompanion extends UpdateCompanion<WordForm> {
  final Value<String> lemma;
  final Value<String> surface;
  final Value<int> rowid;
  const WordFormsCompanion({
    this.lemma = const Value.absent(),
    this.surface = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordFormsCompanion.insert({
    required String lemma,
    required String surface,
    this.rowid = const Value.absent(),
  }) : lemma = Value(lemma),
       surface = Value(surface);
  static Insertable<WordForm> custom({
    Expression<String>? lemma,
    Expression<String>? surface,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (lemma != null) 'lemma': lemma,
      if (surface != null) 'surface': surface,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordFormsCompanion copyWith({
    Value<String>? lemma,
    Value<String>? surface,
    Value<int>? rowid,
  }) {
    return WordFormsCompanion(
      lemma: lemma ?? this.lemma,
      surface: surface ?? this.surface,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (lemma.present) {
      map['lemma'] = Variable<String>(lemma.value);
    }
    if (surface.present) {
      map['surface'] = Variable<String>(surface.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordFormsCompanion(')
          ..write('lemma: $lemma, ')
          ..write('surface: $surface, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoriesTable extends Stories with TableInfo<$StoriesTable, StoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  @override
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
    'genre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ready'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readSecondsMeta = const VerificationMeta(
    'readSeconds',
  );
  @override
  late final GeneratedColumn<int> readSeconds = GeneratedColumn<int>(
    'read_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _feedbackMeta = const VerificationMeta(
    'feedback',
  );
  @override
  late final GeneratedColumn<String> feedback = GeneratedColumn<String>(
    'feedback',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    level,
    genre,
    json,
    status,
    createdAt,
    finishedAt,
    readSeconds,
    feedback,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stories';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('genre')) {
      context.handle(
        _genreMeta,
        genre.isAcceptableOrUnknown(data['genre']!, _genreMeta),
      );
    } else if (isInserting) {
      context.missing(_genreMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    if (data.containsKey('read_seconds')) {
      context.handle(
        _readSecondsMeta,
        readSeconds.isAcceptableOrUnknown(
          data['read_seconds']!,
          _readSecondsMeta,
        ),
      );
    }
    if (data.containsKey('feedback')) {
      context.handle(
        _feedbackMeta,
        feedback.isAcceptableOrUnknown(data['feedback']!, _feedbackMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
      readSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}read_seconds'],
      )!,
      feedback: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feedback'],
      ),
    );
  }

  @override
  $StoriesTable createAlias(String alias) {
    return $StoriesTable(attachedDatabase, alias);
  }
}

class StoryRow extends DataClass implements Insertable<StoryRow> {
  final int id;
  final String title;
  final String level;
  final String genre;

  /// Raw story JSON (PRD §6).
  final String json;

  /// ready | read
  final String status;
  final DateTime createdAt;
  final DateTime? finishedAt;
  final int readSeconds;

  /// tooEasy | tooHard | null
  final String? feedback;
  const StoryRow({
    required this.id,
    required this.title,
    required this.level,
    required this.genre,
    required this.json,
    required this.status,
    required this.createdAt,
    this.finishedAt,
    required this.readSeconds,
    this.feedback,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['level'] = Variable<String>(level);
    map['genre'] = Variable<String>(genre);
    map['json'] = Variable<String>(json);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    map['read_seconds'] = Variable<int>(readSeconds);
    if (!nullToAbsent || feedback != null) {
      map['feedback'] = Variable<String>(feedback);
    }
    return map;
  }

  StoriesCompanion toCompanion(bool nullToAbsent) {
    return StoriesCompanion(
      id: Value(id),
      title: Value(title),
      level: Value(level),
      genre: Value(genre),
      json: Value(json),
      status: Value(status),
      createdAt: Value(createdAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      readSeconds: Value(readSeconds),
      feedback: feedback == null && nullToAbsent
          ? const Value.absent()
          : Value(feedback),
    );
  }

  factory StoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoryRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      level: serializer.fromJson<String>(json['level']),
      genre: serializer.fromJson<String>(json['genre']),
      json: serializer.fromJson<String>(json['json']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
      readSeconds: serializer.fromJson<int>(json['readSeconds']),
      feedback: serializer.fromJson<String?>(json['feedback']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'level': serializer.toJson<String>(level),
      'genre': serializer.toJson<String>(genre),
      'json': serializer.toJson<String>(json),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
      'readSeconds': serializer.toJson<int>(readSeconds),
      'feedback': serializer.toJson<String?>(feedback),
    };
  }

  StoryRow copyWith({
    int? id,
    String? title,
    String? level,
    String? genre,
    String? json,
    String? status,
    DateTime? createdAt,
    Value<DateTime?> finishedAt = const Value.absent(),
    int? readSeconds,
    Value<String?> feedback = const Value.absent(),
  }) => StoryRow(
    id: id ?? this.id,
    title: title ?? this.title,
    level: level ?? this.level,
    genre: genre ?? this.genre,
    json: json ?? this.json,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    readSeconds: readSeconds ?? this.readSeconds,
    feedback: feedback.present ? feedback.value : this.feedback,
  );
  StoryRow copyWithCompanion(StoriesCompanion data) {
    return StoryRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      level: data.level.present ? data.level.value : this.level,
      genre: data.genre.present ? data.genre.value : this.genre,
      json: data.json.present ? data.json.value : this.json,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      readSeconds: data.readSeconds.present
          ? data.readSeconds.value
          : this.readSeconds,
      feedback: data.feedback.present ? data.feedback.value : this.feedback,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoryRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('level: $level, ')
          ..write('genre: $genre, ')
          ..write('json: $json, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('readSeconds: $readSeconds, ')
          ..write('feedback: $feedback')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    level,
    genre,
    json,
    status,
    createdAt,
    finishedAt,
    readSeconds,
    feedback,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoryRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.level == this.level &&
          other.genre == this.genre &&
          other.json == this.json &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.finishedAt == this.finishedAt &&
          other.readSeconds == this.readSeconds &&
          other.feedback == this.feedback);
}

class StoriesCompanion extends UpdateCompanion<StoryRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> level;
  final Value<String> genre;
  final Value<String> json;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<DateTime?> finishedAt;
  final Value<int> readSeconds;
  final Value<String?> feedback;
  const StoriesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.level = const Value.absent(),
    this.genre = const Value.absent(),
    this.json = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.readSeconds = const Value.absent(),
    this.feedback = const Value.absent(),
  });
  StoriesCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String level,
    required String genre,
    required String json,
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.readSeconds = const Value.absent(),
    this.feedback = const Value.absent(),
  }) : title = Value(title),
       level = Value(level),
       genre = Value(genre),
       json = Value(json);
  static Insertable<StoryRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? level,
    Expression<String>? genre,
    Expression<String>? json,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? finishedAt,
    Expression<int>? readSeconds,
    Expression<String>? feedback,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (level != null) 'level': level,
      if (genre != null) 'genre': genre,
      if (json != null) 'json': json,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (readSeconds != null) 'read_seconds': readSeconds,
      if (feedback != null) 'feedback': feedback,
    });
  }

  StoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? level,
    Value<String>? genre,
    Value<String>? json,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<DateTime?>? finishedAt,
    Value<int>? readSeconds,
    Value<String?>? feedback,
  }) {
    return StoriesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      level: level ?? this.level,
      genre: genre ?? this.genre,
      json: json ?? this.json,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      finishedAt: finishedAt ?? this.finishedAt,
      readSeconds: readSeconds ?? this.readSeconds,
      feedback: feedback ?? this.feedback,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (readSeconds.present) {
      map['read_seconds'] = Variable<int>(readSeconds.value);
    }
    if (feedback.present) {
      map['feedback'] = Variable<String>(feedback.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoriesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('level: $level, ')
          ..write('genre: $genre, ')
          ..write('json: $json, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('readSeconds: $readSeconds, ')
          ..write('feedback: $feedback')
          ..write(')'))
        .toString();
  }
}

class $StoryWordsTable extends StoryWords
    with TableInfo<$StoryWordsTable, StoryWord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoryWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _storyIdMeta = const VerificationMeta(
    'storyId',
  );
  @override
  late final GeneratedColumn<int> storyId = GeneratedColumn<int>(
    'story_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stories (id)',
    ),
  );
  static const VerificationMeta _lemmaMeta = const VerificationMeta('lemma');
  @override
  late final GeneratedColumn<String> lemma = GeneratedColumn<String>(
    'lemma',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _clickedMeta = const VerificationMeta(
    'clicked',
  );
  @override
  late final GeneratedColumn<bool> clicked = GeneratedColumn<bool>(
    'clicked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("clicked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [storyId, lemma, role, clicked];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'story_words';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoryWord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('story_id')) {
      context.handle(
        _storyIdMeta,
        storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('lemma')) {
      context.handle(
        _lemmaMeta,
        lemma.isAcceptableOrUnknown(data['lemma']!, _lemmaMeta),
      );
    } else if (isInserting) {
      context.missing(_lemmaMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('clicked')) {
      context.handle(
        _clickedMeta,
        clicked.isAcceptableOrUnknown(data['clicked']!, _clickedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {storyId, lemma};
  @override
  StoryWord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoryWord(
      storyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}story_id'],
      )!,
      lemma: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lemma'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      clicked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}clicked'],
      )!,
    );
  }

  @override
  $StoryWordsTable createAlias(String alias) {
    return $StoryWordsTable(attachedDatabase, alias);
  }
}

class StoryWord extends DataClass implements Insertable<StoryWord> {
  final int storyId;
  final String lemma;

  /// new | reinforce | review | '' (plain)
  final String role;
  final bool clicked;
  const StoryWord({
    required this.storyId,
    required this.lemma,
    required this.role,
    required this.clicked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['story_id'] = Variable<int>(storyId);
    map['lemma'] = Variable<String>(lemma);
    map['role'] = Variable<String>(role);
    map['clicked'] = Variable<bool>(clicked);
    return map;
  }

  StoryWordsCompanion toCompanion(bool nullToAbsent) {
    return StoryWordsCompanion(
      storyId: Value(storyId),
      lemma: Value(lemma),
      role: Value(role),
      clicked: Value(clicked),
    );
  }

  factory StoryWord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoryWord(
      storyId: serializer.fromJson<int>(json['storyId']),
      lemma: serializer.fromJson<String>(json['lemma']),
      role: serializer.fromJson<String>(json['role']),
      clicked: serializer.fromJson<bool>(json['clicked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'storyId': serializer.toJson<int>(storyId),
      'lemma': serializer.toJson<String>(lemma),
      'role': serializer.toJson<String>(role),
      'clicked': serializer.toJson<bool>(clicked),
    };
  }

  StoryWord copyWith({
    int? storyId,
    String? lemma,
    String? role,
    bool? clicked,
  }) => StoryWord(
    storyId: storyId ?? this.storyId,
    lemma: lemma ?? this.lemma,
    role: role ?? this.role,
    clicked: clicked ?? this.clicked,
  );
  StoryWord copyWithCompanion(StoryWordsCompanion data) {
    return StoryWord(
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      lemma: data.lemma.present ? data.lemma.value : this.lemma,
      role: data.role.present ? data.role.value : this.role,
      clicked: data.clicked.present ? data.clicked.value : this.clicked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoryWord(')
          ..write('storyId: $storyId, ')
          ..write('lemma: $lemma, ')
          ..write('role: $role, ')
          ..write('clicked: $clicked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(storyId, lemma, role, clicked);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoryWord &&
          other.storyId == this.storyId &&
          other.lemma == this.lemma &&
          other.role == this.role &&
          other.clicked == this.clicked);
}

class StoryWordsCompanion extends UpdateCompanion<StoryWord> {
  final Value<int> storyId;
  final Value<String> lemma;
  final Value<String> role;
  final Value<bool> clicked;
  final Value<int> rowid;
  const StoryWordsCompanion({
    this.storyId = const Value.absent(),
    this.lemma = const Value.absent(),
    this.role = const Value.absent(),
    this.clicked = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoryWordsCompanion.insert({
    required int storyId,
    required String lemma,
    this.role = const Value.absent(),
    this.clicked = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : storyId = Value(storyId),
       lemma = Value(lemma);
  static Insertable<StoryWord> custom({
    Expression<int>? storyId,
    Expression<String>? lemma,
    Expression<String>? role,
    Expression<bool>? clicked,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (storyId != null) 'story_id': storyId,
      if (lemma != null) 'lemma': lemma,
      if (role != null) 'role': role,
      if (clicked != null) 'clicked': clicked,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoryWordsCompanion copyWith({
    Value<int>? storyId,
    Value<String>? lemma,
    Value<String>? role,
    Value<bool>? clicked,
    Value<int>? rowid,
  }) {
    return StoryWordsCompanion(
      storyId: storyId ?? this.storyId,
      lemma: lemma ?? this.lemma,
      role: role ?? this.role,
      clicked: clicked ?? this.clicked,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (storyId.present) {
      map['story_id'] = Variable<int>(storyId.value);
    }
    if (lemma.present) {
      map['lemma'] = Variable<String>(lemma.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (clicked.present) {
      map['clicked'] = Variable<bool>(clicked.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoryWordsCompanion(')
          ..write('storyId: $storyId, ')
          ..write('lemma: $lemma, ')
          ..write('role: $role, ')
          ..write('clicked: $clicked, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingDaysTable extends ReadingDays
    with TableInfo<$ReadingDaysTable, ReadingDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storiesFinishedMeta = const VerificationMeta(
    'storiesFinished',
  );
  @override
  late final GeneratedColumn<int> storiesFinished = GeneratedColumn<int>(
    'stories_finished',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wordsClickedMeta = const VerificationMeta(
    'wordsClicked',
  );
  @override
  late final GeneratedColumn<int> wordsClicked = GeneratedColumn<int>(
    'words_clicked',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [date, storiesFinished, wordsClicked];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingDay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('stories_finished')) {
      context.handle(
        _storiesFinishedMeta,
        storiesFinished.isAcceptableOrUnknown(
          data['stories_finished']!,
          _storiesFinishedMeta,
        ),
      );
    }
    if (data.containsKey('words_clicked')) {
      context.handle(
        _wordsClickedMeta,
        wordsClicked.isAcceptableOrUnknown(
          data['words_clicked']!,
          _wordsClickedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  ReadingDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingDay(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      storiesFinished: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stories_finished'],
      )!,
      wordsClicked: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}words_clicked'],
      )!,
    );
  }

  @override
  $ReadingDaysTable createAlias(String alias) {
    return $ReadingDaysTable(attachedDatabase, alias);
  }
}

class ReadingDay extends DataClass implements Insertable<ReadingDay> {
  /// Local date as yyyy-MM-dd (day changes at local midnight, PRD §8).
  final String date;
  final int storiesFinished;
  final int wordsClicked;
  const ReadingDay({
    required this.date,
    required this.storiesFinished,
    required this.wordsClicked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<String>(date);
    map['stories_finished'] = Variable<int>(storiesFinished);
    map['words_clicked'] = Variable<int>(wordsClicked);
    return map;
  }

  ReadingDaysCompanion toCompanion(bool nullToAbsent) {
    return ReadingDaysCompanion(
      date: Value(date),
      storiesFinished: Value(storiesFinished),
      wordsClicked: Value(wordsClicked),
    );
  }

  factory ReadingDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingDay(
      date: serializer.fromJson<String>(json['date']),
      storiesFinished: serializer.fromJson<int>(json['storiesFinished']),
      wordsClicked: serializer.fromJson<int>(json['wordsClicked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<String>(date),
      'storiesFinished': serializer.toJson<int>(storiesFinished),
      'wordsClicked': serializer.toJson<int>(wordsClicked),
    };
  }

  ReadingDay copyWith({
    String? date,
    int? storiesFinished,
    int? wordsClicked,
  }) => ReadingDay(
    date: date ?? this.date,
    storiesFinished: storiesFinished ?? this.storiesFinished,
    wordsClicked: wordsClicked ?? this.wordsClicked,
  );
  ReadingDay copyWithCompanion(ReadingDaysCompanion data) {
    return ReadingDay(
      date: data.date.present ? data.date.value : this.date,
      storiesFinished: data.storiesFinished.present
          ? data.storiesFinished.value
          : this.storiesFinished,
      wordsClicked: data.wordsClicked.present
          ? data.wordsClicked.value
          : this.wordsClicked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingDay(')
          ..write('date: $date, ')
          ..write('storiesFinished: $storiesFinished, ')
          ..write('wordsClicked: $wordsClicked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(date, storiesFinished, wordsClicked);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingDay &&
          other.date == this.date &&
          other.storiesFinished == this.storiesFinished &&
          other.wordsClicked == this.wordsClicked);
}

class ReadingDaysCompanion extends UpdateCompanion<ReadingDay> {
  final Value<String> date;
  final Value<int> storiesFinished;
  final Value<int> wordsClicked;
  final Value<int> rowid;
  const ReadingDaysCompanion({
    this.date = const Value.absent(),
    this.storiesFinished = const Value.absent(),
    this.wordsClicked = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingDaysCompanion.insert({
    required String date,
    this.storiesFinished = const Value.absent(),
    this.wordsClicked = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : date = Value(date);
  static Insertable<ReadingDay> custom({
    Expression<String>? date,
    Expression<int>? storiesFinished,
    Expression<int>? wordsClicked,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (storiesFinished != null) 'stories_finished': storiesFinished,
      if (wordsClicked != null) 'words_clicked': wordsClicked,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingDaysCompanion copyWith({
    Value<String>? date,
    Value<int>? storiesFinished,
    Value<int>? wordsClicked,
    Value<int>? rowid,
  }) {
    return ReadingDaysCompanion(
      date: date ?? this.date,
      storiesFinished: storiesFinished ?? this.storiesFinished,
      wordsClicked: wordsClicked ?? this.wordsClicked,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (storiesFinished.present) {
      map['stories_finished'] = Variable<int>(storiesFinished.value);
    }
    if (wordsClicked.present) {
      map['words_clicked'] = Variable<int>(wordsClicked.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingDaysCompanion(')
          ..write('date: $date, ')
          ..write('storiesFinished: $storiesFinished, ')
          ..write('wordsClicked: $wordsClicked, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LevelHistoryTable extends LevelHistory
    with TableInfo<$LevelHistoryTable, LevelHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LevelHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, level, source];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'level_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<LevelHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LevelHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LevelHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $LevelHistoryTable createAlias(String alias) {
    return $LevelHistoryTable(attachedDatabase, alias);
  }
}

class LevelHistoryData extends DataClass
    implements Insertable<LevelHistoryData> {
  final int id;
  final DateTime date;
  final String level;

  /// test | manual | feedback
  final String source;
  const LevelHistoryData({
    required this.id,
    required this.date,
    required this.level,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    map['level'] = Variable<String>(level);
    map['source'] = Variable<String>(source);
    return map;
  }

  LevelHistoryCompanion toCompanion(bool nullToAbsent) {
    return LevelHistoryCompanion(
      id: Value(id),
      date: Value(date),
      level: Value(level),
      source: Value(source),
    );
  }

  factory LevelHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LevelHistoryData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      level: serializer.fromJson<String>(json['level']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'level': serializer.toJson<String>(level),
      'source': serializer.toJson<String>(source),
    };
  }

  LevelHistoryData copyWith({
    int? id,
    DateTime? date,
    String? level,
    String? source,
  }) => LevelHistoryData(
    id: id ?? this.id,
    date: date ?? this.date,
    level: level ?? this.level,
    source: source ?? this.source,
  );
  LevelHistoryData copyWithCompanion(LevelHistoryCompanion data) {
    return LevelHistoryData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      level: data.level.present ? data.level.value : this.level,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LevelHistoryData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('level: $level, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, level, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LevelHistoryData &&
          other.id == this.id &&
          other.date == this.date &&
          other.level == this.level &&
          other.source == this.source);
}

class LevelHistoryCompanion extends UpdateCompanion<LevelHistoryData> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<String> level;
  final Value<String> source;
  const LevelHistoryCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.level = const Value.absent(),
    this.source = const Value.absent(),
  });
  LevelHistoryCompanion.insert({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    required String level,
    required String source,
  }) : level = Value(level),
       source = Value(source);
  static Insertable<LevelHistoryData> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<String>? level,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (level != null) 'level': level,
      if (source != null) 'source': source,
    });
  }

  LevelHistoryCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? date,
    Value<String>? level,
    Value<String>? source,
  }) {
    return LevelHistoryCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      level: level ?? this.level,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LevelHistoryCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('level: $level, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AudioClipsTable extends AudioClips
    with TableInfo<$AudioClipsTable, AudioClipRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AudioClipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeMeta = const VerificationMeta('mime');
  @override
  late final GeneratedColumn<String> mime = GeneratedColumn<String>(
    'mime',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [key, bytes, mime, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audio_clips';
  @override
  VerificationContext validateIntegrity(
    Insertable<AudioClipRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('mime')) {
      context.handle(
        _mimeMeta,
        mime.isAcceptableOrUnknown(data['mime']!, _mimeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AudioClipRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioClipRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
      mime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AudioClipsTable createAlias(String alias) {
    return $AudioClipsTable(attachedDatabase, alias);
  }
}

class AudioClipRow extends DataClass implements Insertable<AudioClipRow> {
  /// `word:<lemma>` or `speech:<hash>`
  final String key;
  final Uint8List bytes;
  final String mime;
  final DateTime createdAt;
  const AudioClipRow({
    required this.key,
    required this.bytes,
    required this.mime,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['bytes'] = Variable<Uint8List>(bytes);
    map['mime'] = Variable<String>(mime);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AudioClipsCompanion toCompanion(bool nullToAbsent) {
    return AudioClipsCompanion(
      key: Value(key),
      bytes: Value(bytes),
      mime: Value(mime),
      createdAt: Value(createdAt),
    );
  }

  factory AudioClipRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AudioClipRow(
      key: serializer.fromJson<String>(json['key']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
      mime: serializer.fromJson<String>(json['mime']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'bytes': serializer.toJson<Uint8List>(bytes),
      'mime': serializer.toJson<String>(mime),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AudioClipRow copyWith({
    String? key,
    Uint8List? bytes,
    String? mime,
    DateTime? createdAt,
  }) => AudioClipRow(
    key: key ?? this.key,
    bytes: bytes ?? this.bytes,
    mime: mime ?? this.mime,
    createdAt: createdAt ?? this.createdAt,
  );
  AudioClipRow copyWithCompanion(AudioClipsCompanion data) {
    return AudioClipRow(
      key: data.key.present ? data.key.value : this.key,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      mime: data.mime.present ? data.mime.value : this.mime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AudioClipRow(')
          ..write('key: $key, ')
          ..write('bytes: $bytes, ')
          ..write('mime: $mime, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(key, $driftBlobEquality.hash(bytes), mime, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AudioClipRow &&
          other.key == this.key &&
          $driftBlobEquality.equals(other.bytes, this.bytes) &&
          other.mime == this.mime &&
          other.createdAt == this.createdAt);
}

class AudioClipsCompanion extends UpdateCompanion<AudioClipRow> {
  final Value<String> key;
  final Value<Uint8List> bytes;
  final Value<String> mime;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AudioClipsCompanion({
    this.key = const Value.absent(),
    this.bytes = const Value.absent(),
    this.mime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AudioClipsCompanion.insert({
    required String key,
    required Uint8List bytes,
    required String mime,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       bytes = Value(bytes),
       mime = Value(mime);
  static Insertable<AudioClipRow> custom({
    Expression<String>? key,
    Expression<Uint8List>? bytes,
    Expression<String>? mime,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (bytes != null) 'bytes': bytes,
      if (mime != null) 'mime': mime,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AudioClipsCompanion copyWith({
    Value<String>? key,
    Value<Uint8List>? bytes,
    Value<String>? mime,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AudioClipsCompanion(
      key: key ?? this.key,
      bytes: bytes ?? this.bytes,
      mime: mime ?? this.mime,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (mime.present) {
      map['mime'] = Variable<String>(mime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AudioClipsCompanion(')
          ..write('key: $key, ')
          ..write('bytes: $bytes, ')
          ..write('mime: $mime, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WordsTable words = $WordsTable(this);
  late final $WordFormsTable wordForms = $WordFormsTable(this);
  late final $StoriesTable stories = $StoriesTable(this);
  late final $StoryWordsTable storyWords = $StoryWordsTable(this);
  late final $ReadingDaysTable readingDays = $ReadingDaysTable(this);
  late final $LevelHistoryTable levelHistory = $LevelHistoryTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $AudioClipsTable audioClips = $AudioClipsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    words,
    wordForms,
    stories,
    storyWords,
    readingDays,
    levelHistory,
    settings,
    audioClips,
  ];
}

typedef $$WordsTableCreateCompanionBuilder =
    WordsCompanion Function({
      required String lemma,
      Value<String> trLemma,
      Value<String> state,
      Value<int> clickCount,
      Value<int?> lastClickedStoryId,
      Value<int> appearancesSinceClick,
      Value<int?> learnedAtStoryCount,
      Value<DateTime> firstSeenAt,
      Value<DateTime?> learnedAt,
      Value<bool> reviewDone,
      Value<int> rowid,
    });
typedef $$WordsTableUpdateCompanionBuilder =
    WordsCompanion Function({
      Value<String> lemma,
      Value<String> trLemma,
      Value<String> state,
      Value<int> clickCount,
      Value<int?> lastClickedStoryId,
      Value<int> appearancesSinceClick,
      Value<int?> learnedAtStoryCount,
      Value<DateTime> firstSeenAt,
      Value<DateTime?> learnedAt,
      Value<bool> reviewDone,
      Value<int> rowid,
    });

final class $$WordsTableReferences
    extends BaseReferences<_$AppDatabase, $WordsTable, Word> {
  $$WordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WordFormsTable, List<WordForm>>
  _wordFormsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wordForms,
    aliasName: 'words__lemma__word_forms__lemma',
  );

  $$WordFormsTableProcessedTableManager get wordFormsRefs {
    final manager = $$WordFormsTableTableManager(
      $_db,
      $_db.wordForms,
    ).filter((f) => f.lemma.lemma.sqlEquals($_itemColumn<String>('lemma')!));

    final cache = $_typedResult.readTableOrNull(_wordFormsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WordsTableFilterComposer extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get lemma => $composableBuilder(
    column: $table.lemma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trLemma => $composableBuilder(
    column: $table.trLemma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clickCount => $composableBuilder(
    column: $table.clickCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastClickedStoryId => $composableBuilder(
    column: $table.lastClickedStoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get appearancesSinceClick => $composableBuilder(
    column: $table.appearancesSinceClick,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get learnedAtStoryCount => $composableBuilder(
    column: $table.learnedAtStoryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get learnedAt => $composableBuilder(
    column: $table.learnedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reviewDone => $composableBuilder(
    column: $table.reviewDone,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> wordFormsRefs(
    Expression<bool> Function($$WordFormsTableFilterComposer f) f,
  ) {
    final $$WordFormsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lemma,
      referencedTable: $db.wordForms,
      getReferencedColumn: (t) => t.lemma,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordFormsTableFilterComposer(
            $db: $db,
            $table: $db.wordForms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get lemma => $composableBuilder(
    column: $table.lemma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trLemma => $composableBuilder(
    column: $table.trLemma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clickCount => $composableBuilder(
    column: $table.clickCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastClickedStoryId => $composableBuilder(
    column: $table.lastClickedStoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get appearancesSinceClick => $composableBuilder(
    column: $table.appearancesSinceClick,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get learnedAtStoryCount => $composableBuilder(
    column: $table.learnedAtStoryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get learnedAt => $composableBuilder(
    column: $table.learnedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reviewDone => $composableBuilder(
    column: $table.reviewDone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get lemma =>
      $composableBuilder(column: $table.lemma, builder: (column) => column);

  GeneratedColumn<String> get trLemma =>
      $composableBuilder(column: $table.trLemma, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get clickCount => $composableBuilder(
    column: $table.clickCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastClickedStoryId => $composableBuilder(
    column: $table.lastClickedStoryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get appearancesSinceClick => $composableBuilder(
    column: $table.appearancesSinceClick,
    builder: (column) => column,
  );

  GeneratedColumn<int> get learnedAtStoryCount => $composableBuilder(
    column: $table.learnedAtStoryCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get learnedAt =>
      $composableBuilder(column: $table.learnedAt, builder: (column) => column);

  GeneratedColumn<bool> get reviewDone => $composableBuilder(
    column: $table.reviewDone,
    builder: (column) => column,
  );

  Expression<T> wordFormsRefs<T extends Object>(
    Expression<T> Function($$WordFormsTableAnnotationComposer a) f,
  ) {
    final $$WordFormsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lemma,
      referencedTable: $db.wordForms,
      getReferencedColumn: (t) => t.lemma,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordFormsTableAnnotationComposer(
            $db: $db,
            $table: $db.wordForms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordsTable,
          Word,
          $$WordsTableFilterComposer,
          $$WordsTableOrderingComposer,
          $$WordsTableAnnotationComposer,
          $$WordsTableCreateCompanionBuilder,
          $$WordsTableUpdateCompanionBuilder,
          (Word, $$WordsTableReferences),
          Word,
          PrefetchHooks Function({bool wordFormsRefs})
        > {
  $$WordsTableTableManager(_$AppDatabase db, $WordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> lemma = const Value.absent(),
                Value<String> trLemma = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> clickCount = const Value.absent(),
                Value<int?> lastClickedStoryId = const Value.absent(),
                Value<int> appearancesSinceClick = const Value.absent(),
                Value<int?> learnedAtStoryCount = const Value.absent(),
                Value<DateTime> firstSeenAt = const Value.absent(),
                Value<DateTime?> learnedAt = const Value.absent(),
                Value<bool> reviewDone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion(
                lemma: lemma,
                trLemma: trLemma,
                state: state,
                clickCount: clickCount,
                lastClickedStoryId: lastClickedStoryId,
                appearancesSinceClick: appearancesSinceClick,
                learnedAtStoryCount: learnedAtStoryCount,
                firstSeenAt: firstSeenAt,
                learnedAt: learnedAt,
                reviewDone: reviewDone,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String lemma,
                Value<String> trLemma = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> clickCount = const Value.absent(),
                Value<int?> lastClickedStoryId = const Value.absent(),
                Value<int> appearancesSinceClick = const Value.absent(),
                Value<int?> learnedAtStoryCount = const Value.absent(),
                Value<DateTime> firstSeenAt = const Value.absent(),
                Value<DateTime?> learnedAt = const Value.absent(),
                Value<bool> reviewDone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion.insert(
                lemma: lemma,
                trLemma: trLemma,
                state: state,
                clickCount: clickCount,
                lastClickedStoryId: lastClickedStoryId,
                appearancesSinceClick: appearancesSinceClick,
                learnedAtStoryCount: learnedAtStoryCount,
                firstSeenAt: firstSeenAt,
                learnedAt: learnedAt,
                reviewDone: reviewDone,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordsTable, Word>(table),
                  $$WordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordFormsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (wordFormsRefs) db.wordForms],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (wordFormsRefs)
                    await $_getPrefetchedDataByColumns<
                      Word,
                      $WordsTable,
                      WordForm,
                      $WordFormsTable
                    >(
                      currentTable: table,
                      referencedTable: $$WordsTableReferences
                          ._wordFormsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$WordsTableReferences(db, table, p0).wordFormsRefs,
                      currentColumn: 'lemma',
                      referencedColumn: 'lemma',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordsTable,
      Word,
      $$WordsTableFilterComposer,
      $$WordsTableOrderingComposer,
      $$WordsTableAnnotationComposer,
      $$WordsTableCreateCompanionBuilder,
      $$WordsTableUpdateCompanionBuilder,
      (Word, $$WordsTableReferences),
      Word,
      PrefetchHooks Function({bool wordFormsRefs})
    >;
typedef $$WordFormsTableCreateCompanionBuilder =
    WordFormsCompanion Function({
      required String lemma,
      required String surface,
      Value<int> rowid,
    });
typedef $$WordFormsTableUpdateCompanionBuilder =
    WordFormsCompanion Function({
      Value<String> lemma,
      Value<String> surface,
      Value<int> rowid,
    });

final class $$WordFormsTableReferences
    extends BaseReferences<_$AppDatabase, $WordFormsTable, WordForm> {
  $$WordFormsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WordsTable _lemmaTable(_$AppDatabase db) =>
      db.words.createAlias('word_forms__lemma__words__lemma');

  $$WordsTableProcessedTableManager get lemma {
    final $_column = $_itemColumn<String>('lemma')!;

    final manager = $$WordsTableTableManager(
      $_db,
      $_db.words,
    ).filter((f) => f.lemma.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lemmaTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WordFormsTableFilterComposer
    extends Composer<_$AppDatabase, $WordFormsTable> {
  $$WordFormsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get surface => $composableBuilder(
    column: $table.surface,
    builder: (column) => ColumnFilters(column),
  );

  $$WordsTableFilterComposer get lemma {
    final $$WordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lemma,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.lemma,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableFilterComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordFormsTableOrderingComposer
    extends Composer<_$AppDatabase, $WordFormsTable> {
  $$WordFormsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get surface => $composableBuilder(
    column: $table.surface,
    builder: (column) => ColumnOrderings(column),
  );

  $$WordsTableOrderingComposer get lemma {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lemma,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.lemma,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableOrderingComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordFormsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordFormsTable> {
  $$WordFormsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get surface =>
      $composableBuilder(column: $table.surface, builder: (column) => column);

  $$WordsTableAnnotationComposer get lemma {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lemma,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.lemma,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableAnnotationComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordFormsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordFormsTable,
          WordForm,
          $$WordFormsTableFilterComposer,
          $$WordFormsTableOrderingComposer,
          $$WordFormsTableAnnotationComposer,
          $$WordFormsTableCreateCompanionBuilder,
          $$WordFormsTableUpdateCompanionBuilder,
          (WordForm, $$WordFormsTableReferences),
          WordForm,
          PrefetchHooks Function({bool lemma})
        > {
  $$WordFormsTableTableManager(_$AppDatabase db, $WordFormsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordFormsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordFormsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordFormsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> lemma = const Value.absent(),
                Value<String> surface = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordFormsCompanion(
                lemma: lemma,
                surface: surface,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String lemma,
                required String surface,
                Value<int> rowid = const Value.absent(),
              }) => WordFormsCompanion.insert(
                lemma: lemma,
                surface: surface,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordFormsTable, WordForm>(table),
                  $$WordFormsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lemma = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (lemma) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.lemma,
                                referencedTable: $$WordFormsTableReferences
                                    ._lemmaTable(db),
                                referencedColumn: $$WordFormsTableReferences
                                    ._lemmaTable(db)
                                    .lemma,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WordFormsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordFormsTable,
      WordForm,
      $$WordFormsTableFilterComposer,
      $$WordFormsTableOrderingComposer,
      $$WordFormsTableAnnotationComposer,
      $$WordFormsTableCreateCompanionBuilder,
      $$WordFormsTableUpdateCompanionBuilder,
      (WordForm, $$WordFormsTableReferences),
      WordForm,
      PrefetchHooks Function({bool lemma})
    >;
typedef $$StoriesTableCreateCompanionBuilder =
    StoriesCompanion Function({
      Value<int> id,
      required String title,
      required String level,
      required String genre,
      required String json,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<DateTime?> finishedAt,
      Value<int> readSeconds,
      Value<String?> feedback,
    });
typedef $$StoriesTableUpdateCompanionBuilder =
    StoriesCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> level,
      Value<String> genre,
      Value<String> json,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<DateTime?> finishedAt,
      Value<int> readSeconds,
      Value<String?> feedback,
    });

final class $$StoriesTableReferences
    extends BaseReferences<_$AppDatabase, $StoriesTable, StoryRow> {
  $$StoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StoryWordsTable, List<StoryWord>>
  _storyWordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.storyWords,
    aliasName: 'stories__id__story_words__story_id',
  );

  $$StoryWordsTableProcessedTableManager get storyWordsRefs {
    final manager = $$StoryWordsTableTableManager(
      $_db,
      $_db.storyWords,
    ).filter((f) => f.storyId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_storyWordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StoriesTableFilterComposer
    extends Composer<_$AppDatabase, $StoriesTable> {
  $$StoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readSeconds => $composableBuilder(
    column: $table.readSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feedback => $composableBuilder(
    column: $table.feedback,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> storyWordsRefs(
    Expression<bool> Function($$StoryWordsTableFilterComposer f) f,
  ) {
    final $$StoryWordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.storyWords,
      getReferencedColumn: (t) => t.storyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoryWordsTableFilterComposer(
            $db: $db,
            $table: $db.storyWords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $StoriesTable> {
  $$StoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readSeconds => $composableBuilder(
    column: $table.readSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feedback => $composableBuilder(
    column: $table.feedback,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoriesTable> {
  $$StoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get readSeconds => $composableBuilder(
    column: $table.readSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get feedback =>
      $composableBuilder(column: $table.feedback, builder: (column) => column);

  Expression<T> storyWordsRefs<T extends Object>(
    Expression<T> Function($$StoryWordsTableAnnotationComposer a) f,
  ) {
    final $$StoryWordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.storyWords,
      getReferencedColumn: (t) => t.storyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoryWordsTableAnnotationComposer(
            $db: $db,
            $table: $db.storyWords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoriesTable,
          StoryRow,
          $$StoriesTableFilterComposer,
          $$StoriesTableOrderingComposer,
          $$StoriesTableAnnotationComposer,
          $$StoriesTableCreateCompanionBuilder,
          $$StoriesTableUpdateCompanionBuilder,
          (StoryRow, $$StoriesTableReferences),
          StoryRow,
          PrefetchHooks Function({bool storyWordsRefs})
        > {
  $$StoriesTableTableManager(_$AppDatabase db, $StoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> genre = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int> readSeconds = const Value.absent(),
                Value<String?> feedback = const Value.absent(),
              }) => StoriesCompanion(
                id: id,
                title: title,
                level: level,
                genre: genre,
                json: json,
                status: status,
                createdAt: createdAt,
                finishedAt: finishedAt,
                readSeconds: readSeconds,
                feedback: feedback,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String level,
                required String genre,
                required String json,
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int> readSeconds = const Value.absent(),
                Value<String?> feedback = const Value.absent(),
              }) => StoriesCompanion.insert(
                id: id,
                title: title,
                level: level,
                genre: genre,
                json: json,
                status: status,
                createdAt: createdAt,
                finishedAt: finishedAt,
                readSeconds: readSeconds,
                feedback: feedback,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoriesTable, StoryRow>(table),
                  $$StoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storyWordsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (storyWordsRefs) db.storyWords],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (storyWordsRefs)
                    await $_getPrefetchedDataByColumns<
                      StoryRow,
                      $StoriesTable,
                      StoryWord,
                      $StoryWordsTable
                    >(
                      currentTable: table,
                      referencedTable: $$StoriesTableReferences
                          ._storyWordsRefsTable(db),
                      managerFromTypedResult: (p0) => $$StoriesTableReferences(
                        db,
                        table,
                        p0,
                      ).storyWordsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'story_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$StoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoriesTable,
      StoryRow,
      $$StoriesTableFilterComposer,
      $$StoriesTableOrderingComposer,
      $$StoriesTableAnnotationComposer,
      $$StoriesTableCreateCompanionBuilder,
      $$StoriesTableUpdateCompanionBuilder,
      (StoryRow, $$StoriesTableReferences),
      StoryRow,
      PrefetchHooks Function({bool storyWordsRefs})
    >;
typedef $$StoryWordsTableCreateCompanionBuilder =
    StoryWordsCompanion Function({
      required int storyId,
      required String lemma,
      Value<String> role,
      Value<bool> clicked,
      Value<int> rowid,
    });
typedef $$StoryWordsTableUpdateCompanionBuilder =
    StoryWordsCompanion Function({
      Value<int> storyId,
      Value<String> lemma,
      Value<String> role,
      Value<bool> clicked,
      Value<int> rowid,
    });

final class $$StoryWordsTableReferences
    extends BaseReferences<_$AppDatabase, $StoryWordsTable, StoryWord> {
  $$StoryWordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoriesTable _storyIdTable(_$AppDatabase db) =>
      db.stories.createAlias('story_words__story_id__stories__id');

  $$StoriesTableProcessedTableManager get storyId {
    final $_column = $_itemColumn<int>('story_id')!;

    final manager = $$StoriesTableTableManager(
      $_db,
      $_db.stories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StoryWordsTableFilterComposer
    extends Composer<_$AppDatabase, $StoryWordsTable> {
  $$StoryWordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get lemma => $composableBuilder(
    column: $table.lemma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get clicked => $composableBuilder(
    column: $table.clicked,
    builder: (column) => ColumnFilters(column),
  );

  $$StoriesTableFilterComposer get storyId {
    final $$StoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storyId,
      referencedTable: $db.stories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoriesTableFilterComposer(
            $db: $db,
            $table: $db.stories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StoryWordsTableOrderingComposer
    extends Composer<_$AppDatabase, $StoryWordsTable> {
  $$StoryWordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get lemma => $composableBuilder(
    column: $table.lemma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get clicked => $composableBuilder(
    column: $table.clicked,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoriesTableOrderingComposer get storyId {
    final $$StoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storyId,
      referencedTable: $db.stories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoriesTableOrderingComposer(
            $db: $db,
            $table: $db.stories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StoryWordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoryWordsTable> {
  $$StoryWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get lemma =>
      $composableBuilder(column: $table.lemma, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<bool> get clicked =>
      $composableBuilder(column: $table.clicked, builder: (column) => column);

  $$StoriesTableAnnotationComposer get storyId {
    final $$StoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storyId,
      referencedTable: $db.stories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.stories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StoryWordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoryWordsTable,
          StoryWord,
          $$StoryWordsTableFilterComposer,
          $$StoryWordsTableOrderingComposer,
          $$StoryWordsTableAnnotationComposer,
          $$StoryWordsTableCreateCompanionBuilder,
          $$StoryWordsTableUpdateCompanionBuilder,
          (StoryWord, $$StoryWordsTableReferences),
          StoryWord,
          PrefetchHooks Function({bool storyId})
        > {
  $$StoryWordsTableTableManager(_$AppDatabase db, $StoryWordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoryWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoryWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoryWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> storyId = const Value.absent(),
                Value<String> lemma = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<bool> clicked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoryWordsCompanion(
                storyId: storyId,
                lemma: lemma,
                role: role,
                clicked: clicked,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int storyId,
                required String lemma,
                Value<String> role = const Value.absent(),
                Value<bool> clicked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoryWordsCompanion.insert(
                storyId: storyId,
                lemma: lemma,
                role: role,
                clicked: clicked,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoryWordsTable, StoryWord>(table),
                  $$StoryWordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storyId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (storyId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.storyId,
                                referencedTable: $$StoryWordsTableReferences
                                    ._storyIdTable(db),
                                referencedColumn: $$StoryWordsTableReferences
                                    ._storyIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StoryWordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoryWordsTable,
      StoryWord,
      $$StoryWordsTableFilterComposer,
      $$StoryWordsTableOrderingComposer,
      $$StoryWordsTableAnnotationComposer,
      $$StoryWordsTableCreateCompanionBuilder,
      $$StoryWordsTableUpdateCompanionBuilder,
      (StoryWord, $$StoryWordsTableReferences),
      StoryWord,
      PrefetchHooks Function({bool storyId})
    >;
typedef $$ReadingDaysTableCreateCompanionBuilder =
    ReadingDaysCompanion Function({
      required String date,
      Value<int> storiesFinished,
      Value<int> wordsClicked,
      Value<int> rowid,
    });
typedef $$ReadingDaysTableUpdateCompanionBuilder =
    ReadingDaysCompanion Function({
      Value<String> date,
      Value<int> storiesFinished,
      Value<int> wordsClicked,
      Value<int> rowid,
    });

class $$ReadingDaysTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingDaysTable> {
  $$ReadingDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get storiesFinished => $composableBuilder(
    column: $table.storiesFinished,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordsClicked => $composableBuilder(
    column: $table.wordsClicked,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingDaysTable> {
  $$ReadingDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get storiesFinished => $composableBuilder(
    column: $table.storiesFinished,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordsClicked => $composableBuilder(
    column: $table.wordsClicked,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingDaysTable> {
  $$ReadingDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get storiesFinished => $composableBuilder(
    column: $table.storiesFinished,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wordsClicked => $composableBuilder(
    column: $table.wordsClicked,
    builder: (column) => column,
  );
}

class $$ReadingDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingDaysTable,
          ReadingDay,
          $$ReadingDaysTableFilterComposer,
          $$ReadingDaysTableOrderingComposer,
          $$ReadingDaysTableAnnotationComposer,
          $$ReadingDaysTableCreateCompanionBuilder,
          $$ReadingDaysTableUpdateCompanionBuilder,
          (
            ReadingDay,
            BaseReferences<_$AppDatabase, $ReadingDaysTable, ReadingDay>,
          ),
          ReadingDay,
          PrefetchHooks Function()
        > {
  $$ReadingDaysTableTableManager(_$AppDatabase db, $ReadingDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> date = const Value.absent(),
                Value<int> storiesFinished = const Value.absent(),
                Value<int> wordsClicked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingDaysCompanion(
                date: date,
                storiesFinished: storiesFinished,
                wordsClicked: wordsClicked,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String date,
                Value<int> storiesFinished = const Value.absent(),
                Value<int> wordsClicked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingDaysCompanion.insert(
                date: date,
                storiesFinished: storiesFinished,
                wordsClicked: wordsClicked,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingDaysTable, ReadingDay>(table),
                  BaseReferences<_$AppDatabase, $ReadingDaysTable, ReadingDay>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingDaysTable,
      ReadingDay,
      $$ReadingDaysTableFilterComposer,
      $$ReadingDaysTableOrderingComposer,
      $$ReadingDaysTableAnnotationComposer,
      $$ReadingDaysTableCreateCompanionBuilder,
      $$ReadingDaysTableUpdateCompanionBuilder,
      (
        ReadingDay,
        BaseReferences<_$AppDatabase, $ReadingDaysTable, ReadingDay>,
      ),
      ReadingDay,
      PrefetchHooks Function()
    >;
typedef $$LevelHistoryTableCreateCompanionBuilder =
    LevelHistoryCompanion Function({
      Value<int> id,
      Value<DateTime> date,
      required String level,
      required String source,
    });
typedef $$LevelHistoryTableUpdateCompanionBuilder =
    LevelHistoryCompanion Function({
      Value<int> id,
      Value<DateTime> date,
      Value<String> level,
      Value<String> source,
    });

class $$LevelHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $LevelHistoryTable> {
  $$LevelHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LevelHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $LevelHistoryTable> {
  $$LevelHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LevelHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $LevelHistoryTable> {
  $$LevelHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$LevelHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LevelHistoryTable,
          LevelHistoryData,
          $$LevelHistoryTableFilterComposer,
          $$LevelHistoryTableOrderingComposer,
          $$LevelHistoryTableAnnotationComposer,
          $$LevelHistoryTableCreateCompanionBuilder,
          $$LevelHistoryTableUpdateCompanionBuilder,
          (
            LevelHistoryData,
            BaseReferences<_$AppDatabase, $LevelHistoryTable, LevelHistoryData>,
          ),
          LevelHistoryData,
          PrefetchHooks Function()
        > {
  $$LevelHistoryTableTableManager(_$AppDatabase db, $LevelHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LevelHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LevelHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LevelHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> source = const Value.absent(),
              }) => LevelHistoryCompanion(
                id: id,
                date: date,
                level: level,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                required String level,
                required String source,
              }) => LevelHistoryCompanion.insert(
                id: id,
                date: date,
                level: level,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LevelHistoryTable, LevelHistoryData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LevelHistoryTable,
                    LevelHistoryData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LevelHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LevelHistoryTable,
      LevelHistoryData,
      $$LevelHistoryTableFilterComposer,
      $$LevelHistoryTableOrderingComposer,
      $$LevelHistoryTableAnnotationComposer,
      $$LevelHistoryTableCreateCompanionBuilder,
      $$LevelHistoryTableUpdateCompanionBuilder,
      (
        LevelHistoryData,
        BaseReferences<_$AppDatabase, $LevelHistoryTable, LevelHistoryData>,
      ),
      LevelHistoryData,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$AudioClipsTableCreateCompanionBuilder =
    AudioClipsCompanion Function({
      required String key,
      required Uint8List bytes,
      required String mime,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$AudioClipsTableUpdateCompanionBuilder =
    AudioClipsCompanion Function({
      Value<String> key,
      Value<Uint8List> bytes,
      Value<String> mime,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$AudioClipsTableFilterComposer
    extends Composer<_$AppDatabase, $AudioClipsTable> {
  $$AudioClipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AudioClipsTableOrderingComposer
    extends Composer<_$AppDatabase, $AudioClipsTable> {
  $$AudioClipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AudioClipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AudioClipsTable> {
  $$AudioClipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<String> get mime =>
      $composableBuilder(column: $table.mime, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AudioClipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AudioClipsTable,
          AudioClipRow,
          $$AudioClipsTableFilterComposer,
          $$AudioClipsTableOrderingComposer,
          $$AudioClipsTableAnnotationComposer,
          $$AudioClipsTableCreateCompanionBuilder,
          $$AudioClipsTableUpdateCompanionBuilder,
          (
            AudioClipRow,
            BaseReferences<_$AppDatabase, $AudioClipsTable, AudioClipRow>,
          ),
          AudioClipRow,
          PrefetchHooks Function()
        > {
  $$AudioClipsTableTableManager(_$AppDatabase db, $AudioClipsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AudioClipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AudioClipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AudioClipsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<Uint8List> bytes = const Value.absent(),
                Value<String> mime = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioClipsCompanion(
                key: key,
                bytes: bytes,
                mime: mime,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required Uint8List bytes,
                required String mime,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioClipsCompanion.insert(
                key: key,
                bytes: bytes,
                mime: mime,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AudioClipsTable, AudioClipRow>(table),
                  BaseReferences<_$AppDatabase, $AudioClipsTable, AudioClipRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AudioClipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AudioClipsTable,
      AudioClipRow,
      $$AudioClipsTableFilterComposer,
      $$AudioClipsTableOrderingComposer,
      $$AudioClipsTableAnnotationComposer,
      $$AudioClipsTableCreateCompanionBuilder,
      $$AudioClipsTableUpdateCompanionBuilder,
      (
        AudioClipRow,
        BaseReferences<_$AppDatabase, $AudioClipsTable, AudioClipRow>,
      ),
      AudioClipRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db, _db.words);
  $$WordFormsTableTableManager get wordForms =>
      $$WordFormsTableTableManager(_db, _db.wordForms);
  $$StoriesTableTableManager get stories =>
      $$StoriesTableTableManager(_db, _db.stories);
  $$StoryWordsTableTableManager get storyWords =>
      $$StoryWordsTableTableManager(_db, _db.storyWords);
  $$ReadingDaysTableTableManager get readingDays =>
      $$ReadingDaysTableTableManager(_db, _db.readingDays);
  $$LevelHistoryTableTableManager get levelHistory =>
      $$LevelHistoryTableTableManager(_db, _db.levelHistory);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$AudioClipsTableTableManager get audioClips =>
      $$AudioClipsTableTableManager(_db, _db.audioClips);
}
