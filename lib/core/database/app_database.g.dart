// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shortNameMeta = const VerificationMeta(
    'shortName',
  );
  @override
  late final GeneratedColumn<String> shortName = GeneratedColumn<String>(
    'short_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _grpMeta = const VerificationMeta('grp');
  @override
  late final GeneratedColumn<String> grp = GeneratedColumn<String>(
    'grp',
    aliasedName,
    false,
    check: () => grp.isIn(const ['essential', 'lifestyle', 'savings']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthlyBudgetPaiseMeta =
      const VerificationMeta('monthlyBudgetPaise');
  @override
  late final GeneratedColumn<int> monthlyBudgetPaise = GeneratedColumn<int>(
    'monthly_budget_paise',
    aliasedName,
    false,
    check: () => ComparableExpr(monthlyBudgetPaise).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientModifiedAtMeta = const VerificationMeta(
    'clientModifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> clientModifiedAt =
      GeneratedColumn<DateTime>(
        'client_modified_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: () => clock.now().toUtc(),
      );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    householdId,
    name,
    shortName,
    icon,
    grp,
    monthlyBudgetPaise,
    sortOrder,
    archived,
    clientModifiedAt,
    serverUpdatedAt,
    modifiedBy,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('short_name')) {
      context.handle(
        _shortNameMeta,
        shortName.isAcceptableOrUnknown(data['short_name']!, _shortNameMeta),
      );
    } else if (isInserting) {
      context.missing(_shortNameMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('grp')) {
      context.handle(
        _grpMeta,
        grp.isAcceptableOrUnknown(data['grp']!, _grpMeta),
      );
    } else if (isInserting) {
      context.missing(_grpMeta);
    }
    if (data.containsKey('monthly_budget_paise')) {
      context.handle(
        _monthlyBudgetPaiseMeta,
        monthlyBudgetPaise.isAcceptableOrUnknown(
          data['monthly_budget_paise']!,
          _monthlyBudgetPaiseMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('client_modified_at')) {
      context.handle(
        _clientModifiedAtMeta,
        clientModifiedAt.isAcceptableOrUnknown(
          data['client_modified_at']!,
          _clientModifiedAtMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      shortName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      grp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grp'],
      )!,
      monthlyBudgetPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_budget_paise'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      clientModifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_modified_at'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  final String id;
  final String householdId;
  final String name;
  final String shortName;
  final String icon;
  final String grp;
  final int monthlyBudgetPaise;
  final int sortOrder;
  final bool archived;
  final DateTime clientModifiedAt;
  final DateTime? serverUpdatedAt;
  final String? modifiedBy;
  final DateTime? deletedAt;
  const CategoryRow({
    required this.id,
    required this.householdId,
    required this.name,
    required this.shortName,
    required this.icon,
    required this.grp,
    required this.monthlyBudgetPaise,
    required this.sortOrder,
    required this.archived,
    required this.clientModifiedAt,
    this.serverUpdatedAt,
    this.modifiedBy,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['household_id'] = Variable<String>(householdId);
    map['name'] = Variable<String>(name);
    map['short_name'] = Variable<String>(shortName);
    map['icon'] = Variable<String>(icon);
    map['grp'] = Variable<String>(grp);
    map['monthly_budget_paise'] = Variable<int>(monthlyBudgetPaise);
    map['sort_order'] = Variable<int>(sortOrder);
    map['archived'] = Variable<bool>(archived);
    map['client_modified_at'] = Variable<DateTime>(clientModifiedAt);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    if (!nullToAbsent || modifiedBy != null) {
      map['modified_by'] = Variable<String>(modifiedBy);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      householdId: Value(householdId),
      name: Value(name),
      shortName: Value(shortName),
      icon: Value(icon),
      grp: Value(grp),
      monthlyBudgetPaise: Value(monthlyBudgetPaise),
      sortOrder: Value(sortOrder),
      archived: Value(archived),
      clientModifiedAt: Value(clientModifiedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      modifiedBy: modifiedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedBy),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory CategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      id: serializer.fromJson<String>(json['id']),
      householdId: serializer.fromJson<String>(json['householdId']),
      name: serializer.fromJson<String>(json['name']),
      shortName: serializer.fromJson<String>(json['shortName']),
      icon: serializer.fromJson<String>(json['icon']),
      grp: serializer.fromJson<String>(json['grp']),
      monthlyBudgetPaise: serializer.fromJson<int>(json['monthlyBudgetPaise']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      archived: serializer.fromJson<bool>(json['archived']),
      clientModifiedAt: serializer.fromJson<DateTime>(json['clientModifiedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      modifiedBy: serializer.fromJson<String?>(json['modifiedBy']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'householdId': serializer.toJson<String>(householdId),
      'name': serializer.toJson<String>(name),
      'shortName': serializer.toJson<String>(shortName),
      'icon': serializer.toJson<String>(icon),
      'grp': serializer.toJson<String>(grp),
      'monthlyBudgetPaise': serializer.toJson<int>(monthlyBudgetPaise),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'archived': serializer.toJson<bool>(archived),
      'clientModifiedAt': serializer.toJson<DateTime>(clientModifiedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'modifiedBy': serializer.toJson<String?>(modifiedBy),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  CategoryRow copyWith({
    String? id,
    String? householdId,
    String? name,
    String? shortName,
    String? icon,
    String? grp,
    int? monthlyBudgetPaise,
    int? sortOrder,
    bool? archived,
    DateTime? clientModifiedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<String?> modifiedBy = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => CategoryRow(
    id: id ?? this.id,
    householdId: householdId ?? this.householdId,
    name: name ?? this.name,
    shortName: shortName ?? this.shortName,
    icon: icon ?? this.icon,
    grp: grp ?? this.grp,
    monthlyBudgetPaise: monthlyBudgetPaise ?? this.monthlyBudgetPaise,
    sortOrder: sortOrder ?? this.sortOrder,
    archived: archived ?? this.archived,
    clientModifiedAt: clientModifiedAt ?? this.clientModifiedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    modifiedBy: modifiedBy.present ? modifiedBy.value : this.modifiedBy,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  CategoryRow copyWithCompanion(CategoriesCompanion data) {
    return CategoryRow(
      id: data.id.present ? data.id.value : this.id,
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      name: data.name.present ? data.name.value : this.name,
      shortName: data.shortName.present ? data.shortName.value : this.shortName,
      icon: data.icon.present ? data.icon.value : this.icon,
      grp: data.grp.present ? data.grp.value : this.grp,
      monthlyBudgetPaise: data.monthlyBudgetPaise.present
          ? data.monthlyBudgetPaise.value
          : this.monthlyBudgetPaise,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      archived: data.archived.present ? data.archived.value : this.archived,
      clientModifiedAt: data.clientModifiedAt.present
          ? data.clientModifiedAt.value
          : this.clientModifiedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('name: $name, ')
          ..write('shortName: $shortName, ')
          ..write('icon: $icon, ')
          ..write('grp: $grp, ')
          ..write('monthlyBudgetPaise: $monthlyBudgetPaise, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived, ')
          ..write('clientModifiedAt: $clientModifiedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    householdId,
    name,
    shortName,
    icon,
    grp,
    monthlyBudgetPaise,
    sortOrder,
    archived,
    clientModifiedAt,
    serverUpdatedAt,
    modifiedBy,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.id == this.id &&
          other.householdId == this.householdId &&
          other.name == this.name &&
          other.shortName == this.shortName &&
          other.icon == this.icon &&
          other.grp == this.grp &&
          other.monthlyBudgetPaise == this.monthlyBudgetPaise &&
          other.sortOrder == this.sortOrder &&
          other.archived == this.archived &&
          other.clientModifiedAt == this.clientModifiedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.modifiedBy == this.modifiedBy &&
          other.deletedAt == this.deletedAt);
}

class CategoriesCompanion extends UpdateCompanion<CategoryRow> {
  final Value<String> id;
  final Value<String> householdId;
  final Value<String> name;
  final Value<String> shortName;
  final Value<String> icon;
  final Value<String> grp;
  final Value<int> monthlyBudgetPaise;
  final Value<int> sortOrder;
  final Value<bool> archived;
  final Value<DateTime> clientModifiedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<String?> modifiedBy;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.householdId = const Value.absent(),
    this.name = const Value.absent(),
    this.shortName = const Value.absent(),
    this.icon = const Value.absent(),
    this.grp = const Value.absent(),
    this.monthlyBudgetPaise = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archived = const Value.absent(),
    this.clientModifiedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String householdId,
    required String name,
    required String shortName,
    required String icon,
    required String grp,
    this.monthlyBudgetPaise = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archived = const Value.absent(),
    this.clientModifiedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       householdId = Value(householdId),
       name = Value(name),
       shortName = Value(shortName),
       icon = Value(icon),
       grp = Value(grp);
  static Insertable<CategoryRow> custom({
    Expression<String>? id,
    Expression<String>? householdId,
    Expression<String>? name,
    Expression<String>? shortName,
    Expression<String>? icon,
    Expression<String>? grp,
    Expression<int>? monthlyBudgetPaise,
    Expression<int>? sortOrder,
    Expression<bool>? archived,
    Expression<DateTime>? clientModifiedAt,
    Expression<DateTime>? serverUpdatedAt,
    Expression<String>? modifiedBy,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (householdId != null) 'household_id': householdId,
      if (name != null) 'name': name,
      if (shortName != null) 'short_name': shortName,
      if (icon != null) 'icon': icon,
      if (grp != null) 'grp': grp,
      if (monthlyBudgetPaise != null)
        'monthly_budget_paise': monthlyBudgetPaise,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (archived != null) 'archived': archived,
      if (clientModifiedAt != null) 'client_modified_at': clientModifiedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? householdId,
    Value<String>? name,
    Value<String>? shortName,
    Value<String>? icon,
    Value<String>? grp,
    Value<int>? monthlyBudgetPaise,
    Value<int>? sortOrder,
    Value<bool>? archived,
    Value<DateTime>? clientModifiedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<String?>? modifiedBy,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      icon: icon ?? this.icon,
      grp: grp ?? this.grp,
      monthlyBudgetPaise: monthlyBudgetPaise ?? this.monthlyBudgetPaise,
      sortOrder: sortOrder ?? this.sortOrder,
      archived: archived ?? this.archived,
      clientModifiedAt: clientModifiedAt ?? this.clientModifiedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (shortName.present) {
      map['short_name'] = Variable<String>(shortName.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (grp.present) {
      map['grp'] = Variable<String>(grp.value);
    }
    if (monthlyBudgetPaise.present) {
      map['monthly_budget_paise'] = Variable<int>(monthlyBudgetPaise.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (clientModifiedAt.present) {
      map['client_modified_at'] = Variable<DateTime>(clientModifiedAt.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('name: $name, ')
          ..write('shortName: $shortName, ')
          ..write('icon: $icon, ')
          ..write('grp: $grp, ')
          ..write('monthlyBudgetPaise: $monthlyBudgetPaise, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived, ')
          ..write('clientModifiedAt: $clientModifiedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntriesTable extends Entries with TableInfo<$EntriesTable, EntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    check: () => kind.isIn(const ['expense', 'income', 'transfer']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    check: () => ComparableExpr(amountPaise).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredOnMeta = const VerificationMeta(
    'occurredOn',
  );
  @override
  late final GeneratedColumn<String> occurredOn = GeneratedColumn<String>(
    'occurred_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _incomeSourceMeta = const VerificationMeta(
    'incomeSource',
  );
  @override
  late final GeneratedColumn<String> incomeSource = GeneratedColumn<String>(
    'income_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payerMeta = const VerificationMeta('payer');
  @override
  late final GeneratedColumn<String> payer = GeneratedColumn<String>(
    'payer',
    aliasedName,
    false,
    check: () => payer.isIn(const ['A', 'B', 'J']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payeeMeta = const VerificationMeta('payee');
  @override
  late final GeneratedColumn<String> payee = GeneratedColumn<String>(
    'payee',
    aliasedName,
    true,
    check: () => payee.isIn(const ['A', 'B']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _splitMeta = const VerificationMeta('split');
  @override
  late final GeneratedColumn<String> split = GeneratedColumn<String>(
    'split',
    aliasedName,
    false,
    check: () => split.isIn(const ['both', 'self']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('both'),
  );
  static const VerificationMeta _paymentModeMeta = const VerificationMeta(
    'paymentMode',
  );
  @override
  late final GeneratedColumn<String> paymentMode = GeneratedColumn<String>(
    'payment_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    check: () => ComparableExpr(note.length).isSmallerOrEqualValue(200),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recurringRuleIdMeta = const VerificationMeta(
    'recurringRuleId',
  );
  @override
  late final GeneratedColumn<String> recurringRuleId = GeneratedColumn<String>(
    'recurring_rule_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    check: () => source.isIn(const ['app', 'recurring', 'csv', 'sheet']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('app'),
  );
  static const VerificationMeta _sheetRowKeyMeta = const VerificationMeta(
    'sheetRowKey',
  );
  @override
  late final GeneratedColumn<String> sheetRowKey = GeneratedColumn<String>(
    'sheet_row_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientModifiedAtMeta = const VerificationMeta(
    'clientModifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> clientModifiedAt =
      GeneratedColumn<DateTime>(
        'client_modified_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: () => clock.now().toUtc(),
      );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    householdId,
    kind,
    amountPaise,
    occurredOn,
    categoryId,
    incomeSource,
    payer,
    payee,
    split,
    paymentMode,
    note,
    recurringRuleId,
    source,
    sheetRowKey,
    clientModifiedAt,
    serverUpdatedAt,
    modifiedBy,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('occurred_on')) {
      context.handle(
        _occurredOnMeta,
        occurredOn.isAcceptableOrUnknown(data['occurred_on']!, _occurredOnMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredOnMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('income_source')) {
      context.handle(
        _incomeSourceMeta,
        incomeSource.isAcceptableOrUnknown(
          data['income_source']!,
          _incomeSourceMeta,
        ),
      );
    }
    if (data.containsKey('payer')) {
      context.handle(
        _payerMeta,
        payer.isAcceptableOrUnknown(data['payer']!, _payerMeta),
      );
    } else if (isInserting) {
      context.missing(_payerMeta);
    }
    if (data.containsKey('payee')) {
      context.handle(
        _payeeMeta,
        payee.isAcceptableOrUnknown(data['payee']!, _payeeMeta),
      );
    }
    if (data.containsKey('split')) {
      context.handle(
        _splitMeta,
        split.isAcceptableOrUnknown(data['split']!, _splitMeta),
      );
    }
    if (data.containsKey('payment_mode')) {
      context.handle(
        _paymentModeMeta,
        paymentMode.isAcceptableOrUnknown(
          data['payment_mode']!,
          _paymentModeMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('recurring_rule_id')) {
      context.handle(
        _recurringRuleIdMeta,
        recurringRuleId.isAcceptableOrUnknown(
          data['recurring_rule_id']!,
          _recurringRuleIdMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('sheet_row_key')) {
      context.handle(
        _sheetRowKeyMeta,
        sheetRowKey.isAcceptableOrUnknown(
          data['sheet_row_key']!,
          _sheetRowKeyMeta,
        ),
      );
    }
    if (data.containsKey('client_modified_at')) {
      context.handle(
        _clientModifiedAtMeta,
        clientModifiedAt.isAcceptableOrUnknown(
          data['client_modified_at']!,
          _clientModifiedAtMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      occurredOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_on'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      incomeSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}income_source'],
      ),
      payer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payer'],
      )!,
      payee: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payee'],
      ),
      split: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}split'],
      )!,
      paymentMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_mode'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      recurringRuleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurring_rule_id'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      sheetRowKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sheet_row_key'],
      ),
      clientModifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_modified_at'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $EntriesTable createAlias(String alias) {
    return $EntriesTable(attachedDatabase, alias);
  }
}

class EntryRow extends DataClass implements Insertable<EntryRow> {
  final String id;
  final String householdId;
  final String kind;
  final int amountPaise;
  final String occurredOn;
  final String? categoryId;
  final String? incomeSource;
  final String payer;
  final String? payee;
  final String split;
  final String? paymentMode;
  final String? note;
  final String? recurringRuleId;
  final String source;
  final String? sheetRowKey;
  final DateTime clientModifiedAt;
  final DateTime? serverUpdatedAt;
  final String? modifiedBy;
  final DateTime? deletedAt;
  const EntryRow({
    required this.id,
    required this.householdId,
    required this.kind,
    required this.amountPaise,
    required this.occurredOn,
    this.categoryId,
    this.incomeSource,
    required this.payer,
    this.payee,
    required this.split,
    this.paymentMode,
    this.note,
    this.recurringRuleId,
    required this.source,
    this.sheetRowKey,
    required this.clientModifiedAt,
    this.serverUpdatedAt,
    this.modifiedBy,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['household_id'] = Variable<String>(householdId);
    map['kind'] = Variable<String>(kind);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['occurred_on'] = Variable<String>(occurredOn);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || incomeSource != null) {
      map['income_source'] = Variable<String>(incomeSource);
    }
    map['payer'] = Variable<String>(payer);
    if (!nullToAbsent || payee != null) {
      map['payee'] = Variable<String>(payee);
    }
    map['split'] = Variable<String>(split);
    if (!nullToAbsent || paymentMode != null) {
      map['payment_mode'] = Variable<String>(paymentMode);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || recurringRuleId != null) {
      map['recurring_rule_id'] = Variable<String>(recurringRuleId);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || sheetRowKey != null) {
      map['sheet_row_key'] = Variable<String>(sheetRowKey);
    }
    map['client_modified_at'] = Variable<DateTime>(clientModifiedAt);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    if (!nullToAbsent || modifiedBy != null) {
      map['modified_by'] = Variable<String>(modifiedBy);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  EntriesCompanion toCompanion(bool nullToAbsent) {
    return EntriesCompanion(
      id: Value(id),
      householdId: Value(householdId),
      kind: Value(kind),
      amountPaise: Value(amountPaise),
      occurredOn: Value(occurredOn),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      incomeSource: incomeSource == null && nullToAbsent
          ? const Value.absent()
          : Value(incomeSource),
      payer: Value(payer),
      payee: payee == null && nullToAbsent
          ? const Value.absent()
          : Value(payee),
      split: Value(split),
      paymentMode: paymentMode == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentMode),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      recurringRuleId: recurringRuleId == null && nullToAbsent
          ? const Value.absent()
          : Value(recurringRuleId),
      source: Value(source),
      sheetRowKey: sheetRowKey == null && nullToAbsent
          ? const Value.absent()
          : Value(sheetRowKey),
      clientModifiedAt: Value(clientModifiedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      modifiedBy: modifiedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedBy),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory EntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntryRow(
      id: serializer.fromJson<String>(json['id']),
      householdId: serializer.fromJson<String>(json['householdId']),
      kind: serializer.fromJson<String>(json['kind']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      occurredOn: serializer.fromJson<String>(json['occurredOn']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      incomeSource: serializer.fromJson<String?>(json['incomeSource']),
      payer: serializer.fromJson<String>(json['payer']),
      payee: serializer.fromJson<String?>(json['payee']),
      split: serializer.fromJson<String>(json['split']),
      paymentMode: serializer.fromJson<String?>(json['paymentMode']),
      note: serializer.fromJson<String?>(json['note']),
      recurringRuleId: serializer.fromJson<String?>(json['recurringRuleId']),
      source: serializer.fromJson<String>(json['source']),
      sheetRowKey: serializer.fromJson<String?>(json['sheetRowKey']),
      clientModifiedAt: serializer.fromJson<DateTime>(json['clientModifiedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      modifiedBy: serializer.fromJson<String?>(json['modifiedBy']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'householdId': serializer.toJson<String>(householdId),
      'kind': serializer.toJson<String>(kind),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'occurredOn': serializer.toJson<String>(occurredOn),
      'categoryId': serializer.toJson<String?>(categoryId),
      'incomeSource': serializer.toJson<String?>(incomeSource),
      'payer': serializer.toJson<String>(payer),
      'payee': serializer.toJson<String?>(payee),
      'split': serializer.toJson<String>(split),
      'paymentMode': serializer.toJson<String?>(paymentMode),
      'note': serializer.toJson<String?>(note),
      'recurringRuleId': serializer.toJson<String?>(recurringRuleId),
      'source': serializer.toJson<String>(source),
      'sheetRowKey': serializer.toJson<String?>(sheetRowKey),
      'clientModifiedAt': serializer.toJson<DateTime>(clientModifiedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'modifiedBy': serializer.toJson<String?>(modifiedBy),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  EntryRow copyWith({
    String? id,
    String? householdId,
    String? kind,
    int? amountPaise,
    String? occurredOn,
    Value<String?> categoryId = const Value.absent(),
    Value<String?> incomeSource = const Value.absent(),
    String? payer,
    Value<String?> payee = const Value.absent(),
    String? split,
    Value<String?> paymentMode = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> recurringRuleId = const Value.absent(),
    String? source,
    Value<String?> sheetRowKey = const Value.absent(),
    DateTime? clientModifiedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<String?> modifiedBy = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => EntryRow(
    id: id ?? this.id,
    householdId: householdId ?? this.householdId,
    kind: kind ?? this.kind,
    amountPaise: amountPaise ?? this.amountPaise,
    occurredOn: occurredOn ?? this.occurredOn,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    incomeSource: incomeSource.present ? incomeSource.value : this.incomeSource,
    payer: payer ?? this.payer,
    payee: payee.present ? payee.value : this.payee,
    split: split ?? this.split,
    paymentMode: paymentMode.present ? paymentMode.value : this.paymentMode,
    note: note.present ? note.value : this.note,
    recurringRuleId: recurringRuleId.present
        ? recurringRuleId.value
        : this.recurringRuleId,
    source: source ?? this.source,
    sheetRowKey: sheetRowKey.present ? sheetRowKey.value : this.sheetRowKey,
    clientModifiedAt: clientModifiedAt ?? this.clientModifiedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    modifiedBy: modifiedBy.present ? modifiedBy.value : this.modifiedBy,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  EntryRow copyWithCompanion(EntriesCompanion data) {
    return EntryRow(
      id: data.id.present ? data.id.value : this.id,
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      occurredOn: data.occurredOn.present
          ? data.occurredOn.value
          : this.occurredOn,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      incomeSource: data.incomeSource.present
          ? data.incomeSource.value
          : this.incomeSource,
      payer: data.payer.present ? data.payer.value : this.payer,
      payee: data.payee.present ? data.payee.value : this.payee,
      split: data.split.present ? data.split.value : this.split,
      paymentMode: data.paymentMode.present
          ? data.paymentMode.value
          : this.paymentMode,
      note: data.note.present ? data.note.value : this.note,
      recurringRuleId: data.recurringRuleId.present
          ? data.recurringRuleId.value
          : this.recurringRuleId,
      source: data.source.present ? data.source.value : this.source,
      sheetRowKey: data.sheetRowKey.present
          ? data.sheetRowKey.value
          : this.sheetRowKey,
      clientModifiedAt: data.clientModifiedAt.present
          ? data.clientModifiedAt.value
          : this.clientModifiedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntryRow(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('kind: $kind, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('occurredOn: $occurredOn, ')
          ..write('categoryId: $categoryId, ')
          ..write('incomeSource: $incomeSource, ')
          ..write('payer: $payer, ')
          ..write('payee: $payee, ')
          ..write('split: $split, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('note: $note, ')
          ..write('recurringRuleId: $recurringRuleId, ')
          ..write('source: $source, ')
          ..write('sheetRowKey: $sheetRowKey, ')
          ..write('clientModifiedAt: $clientModifiedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    householdId,
    kind,
    amountPaise,
    occurredOn,
    categoryId,
    incomeSource,
    payer,
    payee,
    split,
    paymentMode,
    note,
    recurringRuleId,
    source,
    sheetRowKey,
    clientModifiedAt,
    serverUpdatedAt,
    modifiedBy,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntryRow &&
          other.id == this.id &&
          other.householdId == this.householdId &&
          other.kind == this.kind &&
          other.amountPaise == this.amountPaise &&
          other.occurredOn == this.occurredOn &&
          other.categoryId == this.categoryId &&
          other.incomeSource == this.incomeSource &&
          other.payer == this.payer &&
          other.payee == this.payee &&
          other.split == this.split &&
          other.paymentMode == this.paymentMode &&
          other.note == this.note &&
          other.recurringRuleId == this.recurringRuleId &&
          other.source == this.source &&
          other.sheetRowKey == this.sheetRowKey &&
          other.clientModifiedAt == this.clientModifiedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.modifiedBy == this.modifiedBy &&
          other.deletedAt == this.deletedAt);
}

class EntriesCompanion extends UpdateCompanion<EntryRow> {
  final Value<String> id;
  final Value<String> householdId;
  final Value<String> kind;
  final Value<int> amountPaise;
  final Value<String> occurredOn;
  final Value<String?> categoryId;
  final Value<String?> incomeSource;
  final Value<String> payer;
  final Value<String?> payee;
  final Value<String> split;
  final Value<String?> paymentMode;
  final Value<String?> note;
  final Value<String?> recurringRuleId;
  final Value<String> source;
  final Value<String?> sheetRowKey;
  final Value<DateTime> clientModifiedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<String?> modifiedBy;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const EntriesCompanion({
    this.id = const Value.absent(),
    this.householdId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.occurredOn = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.incomeSource = const Value.absent(),
    this.payer = const Value.absent(),
    this.payee = const Value.absent(),
    this.split = const Value.absent(),
    this.paymentMode = const Value.absent(),
    this.note = const Value.absent(),
    this.recurringRuleId = const Value.absent(),
    this.source = const Value.absent(),
    this.sheetRowKey = const Value.absent(),
    this.clientModifiedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntriesCompanion.insert({
    required String id,
    required String householdId,
    required String kind,
    required int amountPaise,
    required String occurredOn,
    this.categoryId = const Value.absent(),
    this.incomeSource = const Value.absent(),
    required String payer,
    this.payee = const Value.absent(),
    this.split = const Value.absent(),
    this.paymentMode = const Value.absent(),
    this.note = const Value.absent(),
    this.recurringRuleId = const Value.absent(),
    this.source = const Value.absent(),
    this.sheetRowKey = const Value.absent(),
    this.clientModifiedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       householdId = Value(householdId),
       kind = Value(kind),
       amountPaise = Value(amountPaise),
       occurredOn = Value(occurredOn),
       payer = Value(payer);
  static Insertable<EntryRow> custom({
    Expression<String>? id,
    Expression<String>? householdId,
    Expression<String>? kind,
    Expression<int>? amountPaise,
    Expression<String>? occurredOn,
    Expression<String>? categoryId,
    Expression<String>? incomeSource,
    Expression<String>? payer,
    Expression<String>? payee,
    Expression<String>? split,
    Expression<String>? paymentMode,
    Expression<String>? note,
    Expression<String>? recurringRuleId,
    Expression<String>? source,
    Expression<String>? sheetRowKey,
    Expression<DateTime>? clientModifiedAt,
    Expression<DateTime>? serverUpdatedAt,
    Expression<String>? modifiedBy,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (householdId != null) 'household_id': householdId,
      if (kind != null) 'kind': kind,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (occurredOn != null) 'occurred_on': occurredOn,
      if (categoryId != null) 'category_id': categoryId,
      if (incomeSource != null) 'income_source': incomeSource,
      if (payer != null) 'payer': payer,
      if (payee != null) 'payee': payee,
      if (split != null) 'split': split,
      if (paymentMode != null) 'payment_mode': paymentMode,
      if (note != null) 'note': note,
      if (recurringRuleId != null) 'recurring_rule_id': recurringRuleId,
      if (source != null) 'source': source,
      if (sheetRowKey != null) 'sheet_row_key': sheetRowKey,
      if (clientModifiedAt != null) 'client_modified_at': clientModifiedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? householdId,
    Value<String>? kind,
    Value<int>? amountPaise,
    Value<String>? occurredOn,
    Value<String?>? categoryId,
    Value<String?>? incomeSource,
    Value<String>? payer,
    Value<String?>? payee,
    Value<String>? split,
    Value<String?>? paymentMode,
    Value<String?>? note,
    Value<String?>? recurringRuleId,
    Value<String>? source,
    Value<String?>? sheetRowKey,
    Value<DateTime>? clientModifiedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<String?>? modifiedBy,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return EntriesCompanion(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      kind: kind ?? this.kind,
      amountPaise: amountPaise ?? this.amountPaise,
      occurredOn: occurredOn ?? this.occurredOn,
      categoryId: categoryId ?? this.categoryId,
      incomeSource: incomeSource ?? this.incomeSource,
      payer: payer ?? this.payer,
      payee: payee ?? this.payee,
      split: split ?? this.split,
      paymentMode: paymentMode ?? this.paymentMode,
      note: note ?? this.note,
      recurringRuleId: recurringRuleId ?? this.recurringRuleId,
      source: source ?? this.source,
      sheetRowKey: sheetRowKey ?? this.sheetRowKey,
      clientModifiedAt: clientModifiedAt ?? this.clientModifiedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (occurredOn.present) {
      map['occurred_on'] = Variable<String>(occurredOn.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (incomeSource.present) {
      map['income_source'] = Variable<String>(incomeSource.value);
    }
    if (payer.present) {
      map['payer'] = Variable<String>(payer.value);
    }
    if (payee.present) {
      map['payee'] = Variable<String>(payee.value);
    }
    if (split.present) {
      map['split'] = Variable<String>(split.value);
    }
    if (paymentMode.present) {
      map['payment_mode'] = Variable<String>(paymentMode.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (recurringRuleId.present) {
      map['recurring_rule_id'] = Variable<String>(recurringRuleId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sheetRowKey.present) {
      map['sheet_row_key'] = Variable<String>(sheetRowKey.value);
    }
    if (clientModifiedAt.present) {
      map['client_modified_at'] = Variable<DateTime>(clientModifiedAt.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntriesCompanion(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('kind: $kind, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('occurredOn: $occurredOn, ')
          ..write('categoryId: $categoryId, ')
          ..write('incomeSource: $incomeSource, ')
          ..write('payer: $payer, ')
          ..write('payee: $payee, ')
          ..write('split: $split, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('note: $note, ')
          ..write('recurringRuleId: $recurringRuleId, ')
          ..write('source: $source, ')
          ..write('sheetRowKey: $sheetRowKey, ')
          ..write('clientModifiedAt: $clientModifiedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecurringRulesTable extends RecurringRules
    with TableInfo<$RecurringRulesTable, RecurringRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurringRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateMeta = const VerificationMeta(
    'template',
  );
  @override
  late final GeneratedColumn<String> template = GeneratedColumn<String>(
    'template',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayOfMonthMeta = const VerificationMeta(
    'dayOfMonth',
  );
  @override
  late final GeneratedColumn<int> dayOfMonth = GeneratedColumn<int>(
    'day_of_month',
    aliasedName,
    false,
    check: () => ComparableExpr(dayOfMonth).isBetweenValues(1, 28),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startsOnMeta = const VerificationMeta(
    'startsOn',
  );
  @override
  late final GeneratedColumn<String> startsOn = GeneratedColumn<String>(
    'starts_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endsOnMeta = const VerificationMeta('endsOn');
  @override
  late final GeneratedColumn<String> endsOn = GeneratedColumn<String>(
    'ends_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skippedMonthsMeta = const VerificationMeta(
    'skippedMonths',
  );
  @override
  late final GeneratedColumn<String> skippedMonths = GeneratedColumn<String>(
    'skipped_months',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _pausedMeta = const VerificationMeta('paused');
  @override
  late final GeneratedColumn<bool> paused = GeneratedColumn<bool>(
    'paused',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("paused" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientModifiedAtMeta = const VerificationMeta(
    'clientModifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> clientModifiedAt =
      GeneratedColumn<DateTime>(
        'client_modified_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: () => clock.now().toUtc(),
      );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    householdId,
    template,
    dayOfMonth,
    startsOn,
    endsOn,
    skippedMonths,
    paused,
    clientModifiedAt,
    serverUpdatedAt,
    modifiedBy,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurring_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecurringRuleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('template')) {
      context.handle(
        _templateMeta,
        template.isAcceptableOrUnknown(data['template']!, _templateMeta),
      );
    } else if (isInserting) {
      context.missing(_templateMeta);
    }
    if (data.containsKey('day_of_month')) {
      context.handle(
        _dayOfMonthMeta,
        dayOfMonth.isAcceptableOrUnknown(
          data['day_of_month']!,
          _dayOfMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dayOfMonthMeta);
    }
    if (data.containsKey('starts_on')) {
      context.handle(
        _startsOnMeta,
        startsOn.isAcceptableOrUnknown(data['starts_on']!, _startsOnMeta),
      );
    } else if (isInserting) {
      context.missing(_startsOnMeta);
    }
    if (data.containsKey('ends_on')) {
      context.handle(
        _endsOnMeta,
        endsOn.isAcceptableOrUnknown(data['ends_on']!, _endsOnMeta),
      );
    }
    if (data.containsKey('skipped_months')) {
      context.handle(
        _skippedMonthsMeta,
        skippedMonths.isAcceptableOrUnknown(
          data['skipped_months']!,
          _skippedMonthsMeta,
        ),
      );
    }
    if (data.containsKey('paused')) {
      context.handle(
        _pausedMeta,
        paused.isAcceptableOrUnknown(data['paused']!, _pausedMeta),
      );
    }
    if (data.containsKey('client_modified_at')) {
      context.handle(
        _clientModifiedAtMeta,
        clientModifiedAt.isAcceptableOrUnknown(
          data['client_modified_at']!,
          _clientModifiedAtMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecurringRuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecurringRuleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      template: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template'],
      )!,
      dayOfMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_of_month'],
      )!,
      startsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}starts_on'],
      )!,
      endsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ends_on'],
      ),
      skippedMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skipped_months'],
      )!,
      paused: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}paused'],
      )!,
      clientModifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_modified_at'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $RecurringRulesTable createAlias(String alias) {
    return $RecurringRulesTable(attachedDatabase, alias);
  }
}

class RecurringRuleRow extends DataClass
    implements Insertable<RecurringRuleRow> {
  final String id;
  final String householdId;
  final String template;
  final int dayOfMonth;
  final String startsOn;
  final String? endsOn;
  final String skippedMonths;
  final bool paused;
  final DateTime clientModifiedAt;
  final DateTime? serverUpdatedAt;
  final String? modifiedBy;
  final DateTime? deletedAt;
  const RecurringRuleRow({
    required this.id,
    required this.householdId,
    required this.template,
    required this.dayOfMonth,
    required this.startsOn,
    this.endsOn,
    required this.skippedMonths,
    required this.paused,
    required this.clientModifiedAt,
    this.serverUpdatedAt,
    this.modifiedBy,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['household_id'] = Variable<String>(householdId);
    map['template'] = Variable<String>(template);
    map['day_of_month'] = Variable<int>(dayOfMonth);
    map['starts_on'] = Variable<String>(startsOn);
    if (!nullToAbsent || endsOn != null) {
      map['ends_on'] = Variable<String>(endsOn);
    }
    map['skipped_months'] = Variable<String>(skippedMonths);
    map['paused'] = Variable<bool>(paused);
    map['client_modified_at'] = Variable<DateTime>(clientModifiedAt);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    if (!nullToAbsent || modifiedBy != null) {
      map['modified_by'] = Variable<String>(modifiedBy);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  RecurringRulesCompanion toCompanion(bool nullToAbsent) {
    return RecurringRulesCompanion(
      id: Value(id),
      householdId: Value(householdId),
      template: Value(template),
      dayOfMonth: Value(dayOfMonth),
      startsOn: Value(startsOn),
      endsOn: endsOn == null && nullToAbsent
          ? const Value.absent()
          : Value(endsOn),
      skippedMonths: Value(skippedMonths),
      paused: Value(paused),
      clientModifiedAt: Value(clientModifiedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      modifiedBy: modifiedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedBy),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory RecurringRuleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecurringRuleRow(
      id: serializer.fromJson<String>(json['id']),
      householdId: serializer.fromJson<String>(json['householdId']),
      template: serializer.fromJson<String>(json['template']),
      dayOfMonth: serializer.fromJson<int>(json['dayOfMonth']),
      startsOn: serializer.fromJson<String>(json['startsOn']),
      endsOn: serializer.fromJson<String?>(json['endsOn']),
      skippedMonths: serializer.fromJson<String>(json['skippedMonths']),
      paused: serializer.fromJson<bool>(json['paused']),
      clientModifiedAt: serializer.fromJson<DateTime>(json['clientModifiedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      modifiedBy: serializer.fromJson<String?>(json['modifiedBy']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'householdId': serializer.toJson<String>(householdId),
      'template': serializer.toJson<String>(template),
      'dayOfMonth': serializer.toJson<int>(dayOfMonth),
      'startsOn': serializer.toJson<String>(startsOn),
      'endsOn': serializer.toJson<String?>(endsOn),
      'skippedMonths': serializer.toJson<String>(skippedMonths),
      'paused': serializer.toJson<bool>(paused),
      'clientModifiedAt': serializer.toJson<DateTime>(clientModifiedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'modifiedBy': serializer.toJson<String?>(modifiedBy),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  RecurringRuleRow copyWith({
    String? id,
    String? householdId,
    String? template,
    int? dayOfMonth,
    String? startsOn,
    Value<String?> endsOn = const Value.absent(),
    String? skippedMonths,
    bool? paused,
    DateTime? clientModifiedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<String?> modifiedBy = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => RecurringRuleRow(
    id: id ?? this.id,
    householdId: householdId ?? this.householdId,
    template: template ?? this.template,
    dayOfMonth: dayOfMonth ?? this.dayOfMonth,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn.present ? endsOn.value : this.endsOn,
    skippedMonths: skippedMonths ?? this.skippedMonths,
    paused: paused ?? this.paused,
    clientModifiedAt: clientModifiedAt ?? this.clientModifiedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    modifiedBy: modifiedBy.present ? modifiedBy.value : this.modifiedBy,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  RecurringRuleRow copyWithCompanion(RecurringRulesCompanion data) {
    return RecurringRuleRow(
      id: data.id.present ? data.id.value : this.id,
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      template: data.template.present ? data.template.value : this.template,
      dayOfMonth: data.dayOfMonth.present
          ? data.dayOfMonth.value
          : this.dayOfMonth,
      startsOn: data.startsOn.present ? data.startsOn.value : this.startsOn,
      endsOn: data.endsOn.present ? data.endsOn.value : this.endsOn,
      skippedMonths: data.skippedMonths.present
          ? data.skippedMonths.value
          : this.skippedMonths,
      paused: data.paused.present ? data.paused.value : this.paused,
      clientModifiedAt: data.clientModifiedAt.present
          ? data.clientModifiedAt.value
          : this.clientModifiedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecurringRuleRow(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('template: $template, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn, ')
          ..write('skippedMonths: $skippedMonths, ')
          ..write('paused: $paused, ')
          ..write('clientModifiedAt: $clientModifiedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    householdId,
    template,
    dayOfMonth,
    startsOn,
    endsOn,
    skippedMonths,
    paused,
    clientModifiedAt,
    serverUpdatedAt,
    modifiedBy,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecurringRuleRow &&
          other.id == this.id &&
          other.householdId == this.householdId &&
          other.template == this.template &&
          other.dayOfMonth == this.dayOfMonth &&
          other.startsOn == this.startsOn &&
          other.endsOn == this.endsOn &&
          other.skippedMonths == this.skippedMonths &&
          other.paused == this.paused &&
          other.clientModifiedAt == this.clientModifiedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.modifiedBy == this.modifiedBy &&
          other.deletedAt == this.deletedAt);
}

class RecurringRulesCompanion extends UpdateCompanion<RecurringRuleRow> {
  final Value<String> id;
  final Value<String> householdId;
  final Value<String> template;
  final Value<int> dayOfMonth;
  final Value<String> startsOn;
  final Value<String?> endsOn;
  final Value<String> skippedMonths;
  final Value<bool> paused;
  final Value<DateTime> clientModifiedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<String?> modifiedBy;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const RecurringRulesCompanion({
    this.id = const Value.absent(),
    this.householdId = const Value.absent(),
    this.template = const Value.absent(),
    this.dayOfMonth = const Value.absent(),
    this.startsOn = const Value.absent(),
    this.endsOn = const Value.absent(),
    this.skippedMonths = const Value.absent(),
    this.paused = const Value.absent(),
    this.clientModifiedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecurringRulesCompanion.insert({
    required String id,
    required String householdId,
    required String template,
    required int dayOfMonth,
    required String startsOn,
    this.endsOn = const Value.absent(),
    this.skippedMonths = const Value.absent(),
    this.paused = const Value.absent(),
    this.clientModifiedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       householdId = Value(householdId),
       template = Value(template),
       dayOfMonth = Value(dayOfMonth),
       startsOn = Value(startsOn);
  static Insertable<RecurringRuleRow> custom({
    Expression<String>? id,
    Expression<String>? householdId,
    Expression<String>? template,
    Expression<int>? dayOfMonth,
    Expression<String>? startsOn,
    Expression<String>? endsOn,
    Expression<String>? skippedMonths,
    Expression<bool>? paused,
    Expression<DateTime>? clientModifiedAt,
    Expression<DateTime>? serverUpdatedAt,
    Expression<String>? modifiedBy,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (householdId != null) 'household_id': householdId,
      if (template != null) 'template': template,
      if (dayOfMonth != null) 'day_of_month': dayOfMonth,
      if (startsOn != null) 'starts_on': startsOn,
      if (endsOn != null) 'ends_on': endsOn,
      if (skippedMonths != null) 'skipped_months': skippedMonths,
      if (paused != null) 'paused': paused,
      if (clientModifiedAt != null) 'client_modified_at': clientModifiedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecurringRulesCompanion copyWith({
    Value<String>? id,
    Value<String>? householdId,
    Value<String>? template,
    Value<int>? dayOfMonth,
    Value<String>? startsOn,
    Value<String?>? endsOn,
    Value<String>? skippedMonths,
    Value<bool>? paused,
    Value<DateTime>? clientModifiedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<String?>? modifiedBy,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return RecurringRulesCompanion(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      template: template ?? this.template,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      startsOn: startsOn ?? this.startsOn,
      endsOn: endsOn ?? this.endsOn,
      skippedMonths: skippedMonths ?? this.skippedMonths,
      paused: paused ?? this.paused,
      clientModifiedAt: clientModifiedAt ?? this.clientModifiedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (template.present) {
      map['template'] = Variable<String>(template.value);
    }
    if (dayOfMonth.present) {
      map['day_of_month'] = Variable<int>(dayOfMonth.value);
    }
    if (startsOn.present) {
      map['starts_on'] = Variable<String>(startsOn.value);
    }
    if (endsOn.present) {
      map['ends_on'] = Variable<String>(endsOn.value);
    }
    if (skippedMonths.present) {
      map['skipped_months'] = Variable<String>(skippedMonths.value);
    }
    if (paused.present) {
      map['paused'] = Variable<bool>(paused.value);
    }
    if (clientModifiedAt.present) {
      map['client_modified_at'] = Variable<DateTime>(clientModifiedAt.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurringRulesCompanion(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('template: $template, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn, ')
          ..write('skippedMonths: $skippedMonths, ')
          ..write('paused: $paused, ')
          ..write('clientModifiedAt: $clientModifiedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _targetTableMeta = const VerificationMeta(
    'targetTable',
  );
  @override
  late final GeneratedColumn<String> targetTable = GeneratedColumn<String>(
    'table_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  @override
  late final GeneratedColumn<String> rowId = GeneratedColumn<String>(
    'row_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _queuedAtMeta = const VerificationMeta(
    'queuedAt',
  );
  @override
  late final GeneratedColumn<DateTime> queuedAt = GeneratedColumn<DateTime>(
    'queued_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    targetTable,
    rowId,
    queuedAt,
    attempts,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('table_name')) {
      context.handle(
        _targetTableMeta,
        targetTable.isAcceptableOrUnknown(
          data['table_name']!,
          _targetTableMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetTableMeta);
    }
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rowIdMeta);
    }
    if (data.containsKey('queued_at')) {
      context.handle(
        _queuedAtMeta,
        queuedAt.isAcceptableOrUnknown(data['queued_at']!, _queuedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_queuedAtMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      targetTable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_name'],
      )!,
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row_id'],
      )!,
      queuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}queued_at'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final int seq;
  final String targetTable;
  final String rowId;
  final DateTime queuedAt;
  final int attempts;
  const OutboxRow({
    required this.seq,
    required this.targetTable,
    required this.rowId,
    required this.queuedAt,
    required this.attempts,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['table_name'] = Variable<String>(targetTable);
    map['row_id'] = Variable<String>(rowId);
    map['queued_at'] = Variable<DateTime>(queuedAt);
    map['attempts'] = Variable<int>(attempts);
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      seq: Value(seq),
      targetTable: Value(targetTable),
      rowId: Value(rowId),
      queuedAt: Value(queuedAt),
      attempts: Value(attempts),
    );
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      seq: serializer.fromJson<int>(json['seq']),
      targetTable: serializer.fromJson<String>(json['targetTable']),
      rowId: serializer.fromJson<String>(json['rowId']),
      queuedAt: serializer.fromJson<DateTime>(json['queuedAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'targetTable': serializer.toJson<String>(targetTable),
      'rowId': serializer.toJson<String>(rowId),
      'queuedAt': serializer.toJson<DateTime>(queuedAt),
      'attempts': serializer.toJson<int>(attempts),
    };
  }

  OutboxRow copyWith({
    int? seq,
    String? targetTable,
    String? rowId,
    DateTime? queuedAt,
    int? attempts,
  }) => OutboxRow(
    seq: seq ?? this.seq,
    targetTable: targetTable ?? this.targetTable,
    rowId: rowId ?? this.rowId,
    queuedAt: queuedAt ?? this.queuedAt,
    attempts: attempts ?? this.attempts,
  );
  OutboxRow copyWithCompanion(OutboxCompanion data) {
    return OutboxRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      targetTable: data.targetTable.present
          ? data.targetTable.value
          : this.targetTable,
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      queuedAt: data.queuedAt.present ? data.queuedAt.value : this.queuedAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('seq: $seq, ')
          ..write('targetTable: $targetTable, ')
          ..write('rowId: $rowId, ')
          ..write('queuedAt: $queuedAt, ')
          ..write('attempts: $attempts')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seq, targetTable, rowId, queuedAt, attempts);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.seq == this.seq &&
          other.targetTable == this.targetTable &&
          other.rowId == this.rowId &&
          other.queuedAt == this.queuedAt &&
          other.attempts == this.attempts);
}

class OutboxCompanion extends UpdateCompanion<OutboxRow> {
  final Value<int> seq;
  final Value<String> targetTable;
  final Value<String> rowId;
  final Value<DateTime> queuedAt;
  final Value<int> attempts;
  const OutboxCompanion({
    this.seq = const Value.absent(),
    this.targetTable = const Value.absent(),
    this.rowId = const Value.absent(),
    this.queuedAt = const Value.absent(),
    this.attempts = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.seq = const Value.absent(),
    required String targetTable,
    required String rowId,
    required DateTime queuedAt,
    this.attempts = const Value.absent(),
  }) : targetTable = Value(targetTable),
       rowId = Value(rowId),
       queuedAt = Value(queuedAt);
  static Insertable<OutboxRow> custom({
    Expression<int>? seq,
    Expression<String>? targetTable,
    Expression<String>? rowId,
    Expression<DateTime>? queuedAt,
    Expression<int>? attempts,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (targetTable != null) 'table_name': targetTable,
      if (rowId != null) 'row_id': rowId,
      if (queuedAt != null) 'queued_at': queuedAt,
      if (attempts != null) 'attempts': attempts,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? seq,
    Value<String>? targetTable,
    Value<String>? rowId,
    Value<DateTime>? queuedAt,
    Value<int>? attempts,
  }) {
    return OutboxCompanion(
      seq: seq ?? this.seq,
      targetTable: targetTable ?? this.targetTable,
      rowId: rowId ?? this.rowId,
      queuedAt: queuedAt ?? this.queuedAt,
      attempts: attempts ?? this.attempts,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (targetTable.present) {
      map['table_name'] = Variable<String>(targetTable.value);
    }
    if (rowId.present) {
      map['row_id'] = Variable<String>(rowId.value);
    }
    if (queuedAt.present) {
      map['queued_at'] = Variable<DateTime>(queuedAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('seq: $seq, ')
          ..write('targetTable: $targetTable, ')
          ..write('rowId: $rowId, ')
          ..write('queuedAt: $queuedAt, ')
          ..write('attempts: $attempts')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState
    with TableInfo<$SyncStateTable, SyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _targetTableMeta = const VerificationMeta(
    'targetTable',
  );
  @override
  late final GeneratedColumn<String> targetTable = GeneratedColumn<String>(
    'table_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastPulledServerTimeMeta =
      const VerificationMeta('lastPulledServerTime');
  @override
  late final GeneratedColumn<DateTime> lastPulledServerTime =
      GeneratedColumn<DateTime>(
        'last_pulled_server_time',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [targetTable, lastPulledServerTime];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('table_name')) {
      context.handle(
        _targetTableMeta,
        targetTable.isAcceptableOrUnknown(
          data['table_name']!,
          _targetTableMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetTableMeta);
    }
    if (data.containsKey('last_pulled_server_time')) {
      context.handle(
        _lastPulledServerTimeMeta,
        lastPulledServerTime.isAcceptableOrUnknown(
          data['last_pulled_server_time']!,
          _lastPulledServerTimeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {targetTable};
  @override
  SyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRow(
      targetTable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_name'],
      )!,
      lastPulledServerTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_pulled_server_time'],
      ),
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }
}

class SyncStateRow extends DataClass implements Insertable<SyncStateRow> {
  final String targetTable;
  final DateTime? lastPulledServerTime;
  const SyncStateRow({required this.targetTable, this.lastPulledServerTime});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['table_name'] = Variable<String>(targetTable);
    if (!nullToAbsent || lastPulledServerTime != null) {
      map['last_pulled_server_time'] = Variable<DateTime>(lastPulledServerTime);
    }
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(
      targetTable: Value(targetTable),
      lastPulledServerTime: lastPulledServerTime == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPulledServerTime),
    );
  }

  factory SyncStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRow(
      targetTable: serializer.fromJson<String>(json['targetTable']),
      lastPulledServerTime: serializer.fromJson<DateTime?>(
        json['lastPulledServerTime'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'targetTable': serializer.toJson<String>(targetTable),
      'lastPulledServerTime': serializer.toJson<DateTime?>(
        lastPulledServerTime,
      ),
    };
  }

  SyncStateRow copyWith({
    String? targetTable,
    Value<DateTime?> lastPulledServerTime = const Value.absent(),
  }) => SyncStateRow(
    targetTable: targetTable ?? this.targetTable,
    lastPulledServerTime: lastPulledServerTime.present
        ? lastPulledServerTime.value
        : this.lastPulledServerTime,
  );
  SyncStateRow copyWithCompanion(SyncStateCompanion data) {
    return SyncStateRow(
      targetTable: data.targetTable.present
          ? data.targetTable.value
          : this.targetTable,
      lastPulledServerTime: data.lastPulledServerTime.present
          ? data.lastPulledServerTime.value
          : this.lastPulledServerTime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateRow(')
          ..write('targetTable: $targetTable, ')
          ..write('lastPulledServerTime: $lastPulledServerTime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(targetTable, lastPulledServerTime);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateRow &&
          other.targetTable == this.targetTable &&
          other.lastPulledServerTime == this.lastPulledServerTime);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateRow> {
  final Value<String> targetTable;
  final Value<DateTime?> lastPulledServerTime;
  final Value<int> rowid;
  const SyncStateCompanion({
    this.targetTable = const Value.absent(),
    this.lastPulledServerTime = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStateCompanion.insert({
    required String targetTable,
    this.lastPulledServerTime = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : targetTable = Value(targetTable);
  static Insertable<SyncStateRow> custom({
    Expression<String>? targetTable,
    Expression<DateTime>? lastPulledServerTime,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (targetTable != null) 'table_name': targetTable,
      if (lastPulledServerTime != null)
        'last_pulled_server_time': lastPulledServerTime,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStateCompanion copyWith({
    Value<String>? targetTable,
    Value<DateTime?>? lastPulledServerTime,
    Value<int>? rowid,
  }) {
    return SyncStateCompanion(
      targetTable: targetTable ?? this.targetTable,
      lastPulledServerTime: lastPulledServerTime ?? this.lastPulledServerTime,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (targetTable.present) {
      map['table_name'] = Variable<String>(targetTable.value);
    }
    if (lastPulledServerTime.present) {
      map['last_pulled_server_time'] = Variable<DateTime>(
        lastPulledServerTime.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('targetTable: $targetTable, ')
          ..write('lastPulledServerTime: $lastPulledServerTime, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalProfileTable extends LocalProfile
    with TableInfo<$LocalProfileTable, LocalProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalProfileTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selfSlotMeta = const VerificationMeta(
    'selfSlot',
  );
  @override
  late final GeneratedColumn<String> selfSlot = GeneratedColumn<String>(
    'self_slot',
    aliasedName,
    false,
    check: () => selfSlot.isIn(const ['A', 'B']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('A'),
  );
  static const VerificationMeta _nameAMeta = const VerificationMeta('nameA');
  @override
  late final GeneratedColumn<String> nameA = GeneratedColumn<String>(
    'name_a',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _nameBMeta = const VerificationMeta('nameB');
  @override
  late final GeneratedColumn<String> nameB = GeneratedColumn<String>(
    'name_b',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _supabaseUserIdMeta = const VerificationMeta(
    'supabaseUserId',
  );
  @override
  late final GeneratedColumn<String> supabaseUserId = GeneratedColumn<String>(
    'supabase_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _onboardedMeta = const VerificationMeta(
    'onboarded',
  );
  @override
  late final GeneratedColumn<bool> onboarded = GeneratedColumn<bool>(
    'onboarded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _faceIdLockMeta = const VerificationMeta(
    'faceIdLock',
  );
  @override
  late final GeneratedColumn<bool> faceIdLock = GeneratedColumn<bool>(
    'face_id_lock',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("face_id_lock" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _reminderTimeMeta = const VerificationMeta(
    'reminderTime',
  );
  @override
  late final GeneratedColumn<String> reminderTime = GeneratedColumn<String>(
    'reminder_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('21:00'),
  );
  static const VerificationMeta _reminderSkipIfLoggedMeta =
      const VerificationMeta('reminderSkipIfLogged');
  @override
  late final GeneratedColumn<bool> reminderSkipIfLogged = GeneratedColumn<bool>(
    'reminder_skip_if_logged',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_skip_if_logged" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _lastPaymentModeMeta = const VerificationMeta(
    'lastPaymentMode',
  );
  @override
  late final GeneratedColumn<String> lastPaymentMode = GeneratedColumn<String>(
    'last_payment_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('UPI'),
  );
  static const VerificationMeta _sheetSpreadsheetIdMeta =
      const VerificationMeta('sheetSpreadsheetId');
  @override
  late final GeneratedColumn<String> sheetSpreadsheetId =
      GeneratedColumn<String>(
        'sheet_spreadsheet_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sheetLastSyncedAtMeta = const VerificationMeta(
    'sheetLastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> sheetLastSyncedAt =
      GeneratedColumn<DateTime>(
        'sheet_last_synced_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sheetAutoSyncMeta = const VerificationMeta(
    'sheetAutoSync',
  );
  @override
  late final GeneratedColumn<bool> sheetAutoSync = GeneratedColumn<bool>(
    'sheet_auto_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sheet_auto_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sheetWifiOnlyMeta = const VerificationMeta(
    'sheetWifiOnly',
  );
  @override
  late final GeneratedColumn<bool> sheetWifiOnly = GeneratedColumn<bool>(
    'sheet_wifi_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sheet_wifi_only" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    householdId,
    selfSlot,
    nameA,
    nameB,
    supabaseUserId,
    email,
    onboarded,
    faceIdLock,
    reminderEnabled,
    reminderTime,
    reminderSkipIfLogged,
    lastPaymentMode,
    sheetSpreadsheetId,
    sheetLastSyncedAt,
    sheetAutoSync,
    sheetWifiOnly,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('self_slot')) {
      context.handle(
        _selfSlotMeta,
        selfSlot.isAcceptableOrUnknown(data['self_slot']!, _selfSlotMeta),
      );
    }
    if (data.containsKey('name_a')) {
      context.handle(
        _nameAMeta,
        nameA.isAcceptableOrUnknown(data['name_a']!, _nameAMeta),
      );
    }
    if (data.containsKey('name_b')) {
      context.handle(
        _nameBMeta,
        nameB.isAcceptableOrUnknown(data['name_b']!, _nameBMeta),
      );
    }
    if (data.containsKey('supabase_user_id')) {
      context.handle(
        _supabaseUserIdMeta,
        supabaseUserId.isAcceptableOrUnknown(
          data['supabase_user_id']!,
          _supabaseUserIdMeta,
        ),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('onboarded')) {
      context.handle(
        _onboardedMeta,
        onboarded.isAcceptableOrUnknown(data['onboarded']!, _onboardedMeta),
      );
    }
    if (data.containsKey('face_id_lock')) {
      context.handle(
        _faceIdLockMeta,
        faceIdLock.isAcceptableOrUnknown(
          data['face_id_lock']!,
          _faceIdLockMeta,
        ),
      );
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('reminder_time')) {
      context.handle(
        _reminderTimeMeta,
        reminderTime.isAcceptableOrUnknown(
          data['reminder_time']!,
          _reminderTimeMeta,
        ),
      );
    }
    if (data.containsKey('reminder_skip_if_logged')) {
      context.handle(
        _reminderSkipIfLoggedMeta,
        reminderSkipIfLogged.isAcceptableOrUnknown(
          data['reminder_skip_if_logged']!,
          _reminderSkipIfLoggedMeta,
        ),
      );
    }
    if (data.containsKey('last_payment_mode')) {
      context.handle(
        _lastPaymentModeMeta,
        lastPaymentMode.isAcceptableOrUnknown(
          data['last_payment_mode']!,
          _lastPaymentModeMeta,
        ),
      );
    }
    if (data.containsKey('sheet_spreadsheet_id')) {
      context.handle(
        _sheetSpreadsheetIdMeta,
        sheetSpreadsheetId.isAcceptableOrUnknown(
          data['sheet_spreadsheet_id']!,
          _sheetSpreadsheetIdMeta,
        ),
      );
    }
    if (data.containsKey('sheet_last_synced_at')) {
      context.handle(
        _sheetLastSyncedAtMeta,
        sheetLastSyncedAt.isAcceptableOrUnknown(
          data['sheet_last_synced_at']!,
          _sheetLastSyncedAtMeta,
        ),
      );
    }
    if (data.containsKey('sheet_auto_sync')) {
      context.handle(
        _sheetAutoSyncMeta,
        sheetAutoSync.isAcceptableOrUnknown(
          data['sheet_auto_sync']!,
          _sheetAutoSyncMeta,
        ),
      );
    }
    if (data.containsKey('sheet_wifi_only')) {
      context.handle(
        _sheetWifiOnlyMeta,
        sheetWifiOnly.isAcceptableOrUnknown(
          data['sheet_wifi_only']!,
          _sheetWifiOnlyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {householdId};
  @override
  LocalProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalProfileRow(
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      selfSlot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}self_slot'],
      )!,
      nameA: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_a'],
      )!,
      nameB: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_b'],
      )!,
      supabaseUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supabase_user_id'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      onboarded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarded'],
      )!,
      faceIdLock: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}face_id_lock'],
      )!,
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
      reminderTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_time'],
      )!,
      reminderSkipIfLogged: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_skip_if_logged'],
      )!,
      lastPaymentMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_payment_mode'],
      )!,
      sheetSpreadsheetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sheet_spreadsheet_id'],
      ),
      sheetLastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sheet_last_synced_at'],
      ),
      sheetAutoSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sheet_auto_sync'],
      )!,
      sheetWifiOnly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sheet_wifi_only'],
      )!,
    );
  }

  @override
  $LocalProfileTable createAlias(String alias) {
    return $LocalProfileTable(attachedDatabase, alias);
  }
}

class LocalProfileRow extends DataClass implements Insertable<LocalProfileRow> {
  final String householdId;
  final String selfSlot;
  final String nameA;
  final String nameB;
  final String? supabaseUserId;
  final String? email;
  final bool onboarded;
  final bool faceIdLock;
  final bool reminderEnabled;
  final String reminderTime;
  final bool reminderSkipIfLogged;
  final String lastPaymentMode;
  final String? sheetSpreadsheetId;
  final DateTime? sheetLastSyncedAt;
  final bool sheetAutoSync;
  final bool sheetWifiOnly;
  const LocalProfileRow({
    required this.householdId,
    required this.selfSlot,
    required this.nameA,
    required this.nameB,
    this.supabaseUserId,
    this.email,
    required this.onboarded,
    required this.faceIdLock,
    required this.reminderEnabled,
    required this.reminderTime,
    required this.reminderSkipIfLogged,
    required this.lastPaymentMode,
    this.sheetSpreadsheetId,
    this.sheetLastSyncedAt,
    required this.sheetAutoSync,
    required this.sheetWifiOnly,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['household_id'] = Variable<String>(householdId);
    map['self_slot'] = Variable<String>(selfSlot);
    map['name_a'] = Variable<String>(nameA);
    map['name_b'] = Variable<String>(nameB);
    if (!nullToAbsent || supabaseUserId != null) {
      map['supabase_user_id'] = Variable<String>(supabaseUserId);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    map['onboarded'] = Variable<bool>(onboarded);
    map['face_id_lock'] = Variable<bool>(faceIdLock);
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    map['reminder_time'] = Variable<String>(reminderTime);
    map['reminder_skip_if_logged'] = Variable<bool>(reminderSkipIfLogged);
    map['last_payment_mode'] = Variable<String>(lastPaymentMode);
    if (!nullToAbsent || sheetSpreadsheetId != null) {
      map['sheet_spreadsheet_id'] = Variable<String>(sheetSpreadsheetId);
    }
    if (!nullToAbsent || sheetLastSyncedAt != null) {
      map['sheet_last_synced_at'] = Variable<DateTime>(sheetLastSyncedAt);
    }
    map['sheet_auto_sync'] = Variable<bool>(sheetAutoSync);
    map['sheet_wifi_only'] = Variable<bool>(sheetWifiOnly);
    return map;
  }

  LocalProfileCompanion toCompanion(bool nullToAbsent) {
    return LocalProfileCompanion(
      householdId: Value(householdId),
      selfSlot: Value(selfSlot),
      nameA: Value(nameA),
      nameB: Value(nameB),
      supabaseUserId: supabaseUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(supabaseUserId),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      onboarded: Value(onboarded),
      faceIdLock: Value(faceIdLock),
      reminderEnabled: Value(reminderEnabled),
      reminderTime: Value(reminderTime),
      reminderSkipIfLogged: Value(reminderSkipIfLogged),
      lastPaymentMode: Value(lastPaymentMode),
      sheetSpreadsheetId: sheetSpreadsheetId == null && nullToAbsent
          ? const Value.absent()
          : Value(sheetSpreadsheetId),
      sheetLastSyncedAt: sheetLastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(sheetLastSyncedAt),
      sheetAutoSync: Value(sheetAutoSync),
      sheetWifiOnly: Value(sheetWifiOnly),
    );
  }

  factory LocalProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalProfileRow(
      householdId: serializer.fromJson<String>(json['householdId']),
      selfSlot: serializer.fromJson<String>(json['selfSlot']),
      nameA: serializer.fromJson<String>(json['nameA']),
      nameB: serializer.fromJson<String>(json['nameB']),
      supabaseUserId: serializer.fromJson<String?>(json['supabaseUserId']),
      email: serializer.fromJson<String?>(json['email']),
      onboarded: serializer.fromJson<bool>(json['onboarded']),
      faceIdLock: serializer.fromJson<bool>(json['faceIdLock']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      reminderTime: serializer.fromJson<String>(json['reminderTime']),
      reminderSkipIfLogged: serializer.fromJson<bool>(
        json['reminderSkipIfLogged'],
      ),
      lastPaymentMode: serializer.fromJson<String>(json['lastPaymentMode']),
      sheetSpreadsheetId: serializer.fromJson<String?>(
        json['sheetSpreadsheetId'],
      ),
      sheetLastSyncedAt: serializer.fromJson<DateTime?>(
        json['sheetLastSyncedAt'],
      ),
      sheetAutoSync: serializer.fromJson<bool>(json['sheetAutoSync']),
      sheetWifiOnly: serializer.fromJson<bool>(json['sheetWifiOnly']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'householdId': serializer.toJson<String>(householdId),
      'selfSlot': serializer.toJson<String>(selfSlot),
      'nameA': serializer.toJson<String>(nameA),
      'nameB': serializer.toJson<String>(nameB),
      'supabaseUserId': serializer.toJson<String?>(supabaseUserId),
      'email': serializer.toJson<String?>(email),
      'onboarded': serializer.toJson<bool>(onboarded),
      'faceIdLock': serializer.toJson<bool>(faceIdLock),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'reminderTime': serializer.toJson<String>(reminderTime),
      'reminderSkipIfLogged': serializer.toJson<bool>(reminderSkipIfLogged),
      'lastPaymentMode': serializer.toJson<String>(lastPaymentMode),
      'sheetSpreadsheetId': serializer.toJson<String?>(sheetSpreadsheetId),
      'sheetLastSyncedAt': serializer.toJson<DateTime?>(sheetLastSyncedAt),
      'sheetAutoSync': serializer.toJson<bool>(sheetAutoSync),
      'sheetWifiOnly': serializer.toJson<bool>(sheetWifiOnly),
    };
  }

  LocalProfileRow copyWith({
    String? householdId,
    String? selfSlot,
    String? nameA,
    String? nameB,
    Value<String?> supabaseUserId = const Value.absent(),
    Value<String?> email = const Value.absent(),
    bool? onboarded,
    bool? faceIdLock,
    bool? reminderEnabled,
    String? reminderTime,
    bool? reminderSkipIfLogged,
    String? lastPaymentMode,
    Value<String?> sheetSpreadsheetId = const Value.absent(),
    Value<DateTime?> sheetLastSyncedAt = const Value.absent(),
    bool? sheetAutoSync,
    bool? sheetWifiOnly,
  }) => LocalProfileRow(
    householdId: householdId ?? this.householdId,
    selfSlot: selfSlot ?? this.selfSlot,
    nameA: nameA ?? this.nameA,
    nameB: nameB ?? this.nameB,
    supabaseUserId: supabaseUserId.present
        ? supabaseUserId.value
        : this.supabaseUserId,
    email: email.present ? email.value : this.email,
    onboarded: onboarded ?? this.onboarded,
    faceIdLock: faceIdLock ?? this.faceIdLock,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderTime: reminderTime ?? this.reminderTime,
    reminderSkipIfLogged: reminderSkipIfLogged ?? this.reminderSkipIfLogged,
    lastPaymentMode: lastPaymentMode ?? this.lastPaymentMode,
    sheetSpreadsheetId: sheetSpreadsheetId.present
        ? sheetSpreadsheetId.value
        : this.sheetSpreadsheetId,
    sheetLastSyncedAt: sheetLastSyncedAt.present
        ? sheetLastSyncedAt.value
        : this.sheetLastSyncedAt,
    sheetAutoSync: sheetAutoSync ?? this.sheetAutoSync,
    sheetWifiOnly: sheetWifiOnly ?? this.sheetWifiOnly,
  );
  LocalProfileRow copyWithCompanion(LocalProfileCompanion data) {
    return LocalProfileRow(
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      selfSlot: data.selfSlot.present ? data.selfSlot.value : this.selfSlot,
      nameA: data.nameA.present ? data.nameA.value : this.nameA,
      nameB: data.nameB.present ? data.nameB.value : this.nameB,
      supabaseUserId: data.supabaseUserId.present
          ? data.supabaseUserId.value
          : this.supabaseUserId,
      email: data.email.present ? data.email.value : this.email,
      onboarded: data.onboarded.present ? data.onboarded.value : this.onboarded,
      faceIdLock: data.faceIdLock.present
          ? data.faceIdLock.value
          : this.faceIdLock,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      reminderTime: data.reminderTime.present
          ? data.reminderTime.value
          : this.reminderTime,
      reminderSkipIfLogged: data.reminderSkipIfLogged.present
          ? data.reminderSkipIfLogged.value
          : this.reminderSkipIfLogged,
      lastPaymentMode: data.lastPaymentMode.present
          ? data.lastPaymentMode.value
          : this.lastPaymentMode,
      sheetSpreadsheetId: data.sheetSpreadsheetId.present
          ? data.sheetSpreadsheetId.value
          : this.sheetSpreadsheetId,
      sheetLastSyncedAt: data.sheetLastSyncedAt.present
          ? data.sheetLastSyncedAt.value
          : this.sheetLastSyncedAt,
      sheetAutoSync: data.sheetAutoSync.present
          ? data.sheetAutoSync.value
          : this.sheetAutoSync,
      sheetWifiOnly: data.sheetWifiOnly.present
          ? data.sheetWifiOnly.value
          : this.sheetWifiOnly,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalProfileRow(')
          ..write('householdId: $householdId, ')
          ..write('selfSlot: $selfSlot, ')
          ..write('nameA: $nameA, ')
          ..write('nameB: $nameB, ')
          ..write('supabaseUserId: $supabaseUserId, ')
          ..write('email: $email, ')
          ..write('onboarded: $onboarded, ')
          ..write('faceIdLock: $faceIdLock, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('reminderSkipIfLogged: $reminderSkipIfLogged, ')
          ..write('lastPaymentMode: $lastPaymentMode, ')
          ..write('sheetSpreadsheetId: $sheetSpreadsheetId, ')
          ..write('sheetLastSyncedAt: $sheetLastSyncedAt, ')
          ..write('sheetAutoSync: $sheetAutoSync, ')
          ..write('sheetWifiOnly: $sheetWifiOnly')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    householdId,
    selfSlot,
    nameA,
    nameB,
    supabaseUserId,
    email,
    onboarded,
    faceIdLock,
    reminderEnabled,
    reminderTime,
    reminderSkipIfLogged,
    lastPaymentMode,
    sheetSpreadsheetId,
    sheetLastSyncedAt,
    sheetAutoSync,
    sheetWifiOnly,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalProfileRow &&
          other.householdId == this.householdId &&
          other.selfSlot == this.selfSlot &&
          other.nameA == this.nameA &&
          other.nameB == this.nameB &&
          other.supabaseUserId == this.supabaseUserId &&
          other.email == this.email &&
          other.onboarded == this.onboarded &&
          other.faceIdLock == this.faceIdLock &&
          other.reminderEnabled == this.reminderEnabled &&
          other.reminderTime == this.reminderTime &&
          other.reminderSkipIfLogged == this.reminderSkipIfLogged &&
          other.lastPaymentMode == this.lastPaymentMode &&
          other.sheetSpreadsheetId == this.sheetSpreadsheetId &&
          other.sheetLastSyncedAt == this.sheetLastSyncedAt &&
          other.sheetAutoSync == this.sheetAutoSync &&
          other.sheetWifiOnly == this.sheetWifiOnly);
}

class LocalProfileCompanion extends UpdateCompanion<LocalProfileRow> {
  final Value<String> householdId;
  final Value<String> selfSlot;
  final Value<String> nameA;
  final Value<String> nameB;
  final Value<String?> supabaseUserId;
  final Value<String?> email;
  final Value<bool> onboarded;
  final Value<bool> faceIdLock;
  final Value<bool> reminderEnabled;
  final Value<String> reminderTime;
  final Value<bool> reminderSkipIfLogged;
  final Value<String> lastPaymentMode;
  final Value<String?> sheetSpreadsheetId;
  final Value<DateTime?> sheetLastSyncedAt;
  final Value<bool> sheetAutoSync;
  final Value<bool> sheetWifiOnly;
  final Value<int> rowid;
  const LocalProfileCompanion({
    this.householdId = const Value.absent(),
    this.selfSlot = const Value.absent(),
    this.nameA = const Value.absent(),
    this.nameB = const Value.absent(),
    this.supabaseUserId = const Value.absent(),
    this.email = const Value.absent(),
    this.onboarded = const Value.absent(),
    this.faceIdLock = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.reminderSkipIfLogged = const Value.absent(),
    this.lastPaymentMode = const Value.absent(),
    this.sheetSpreadsheetId = const Value.absent(),
    this.sheetLastSyncedAt = const Value.absent(),
    this.sheetAutoSync = const Value.absent(),
    this.sheetWifiOnly = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalProfileCompanion.insert({
    required String householdId,
    this.selfSlot = const Value.absent(),
    this.nameA = const Value.absent(),
    this.nameB = const Value.absent(),
    this.supabaseUserId = const Value.absent(),
    this.email = const Value.absent(),
    this.onboarded = const Value.absent(),
    this.faceIdLock = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.reminderSkipIfLogged = const Value.absent(),
    this.lastPaymentMode = const Value.absent(),
    this.sheetSpreadsheetId = const Value.absent(),
    this.sheetLastSyncedAt = const Value.absent(),
    this.sheetAutoSync = const Value.absent(),
    this.sheetWifiOnly = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : householdId = Value(householdId);
  static Insertable<LocalProfileRow> custom({
    Expression<String>? householdId,
    Expression<String>? selfSlot,
    Expression<String>? nameA,
    Expression<String>? nameB,
    Expression<String>? supabaseUserId,
    Expression<String>? email,
    Expression<bool>? onboarded,
    Expression<bool>? faceIdLock,
    Expression<bool>? reminderEnabled,
    Expression<String>? reminderTime,
    Expression<bool>? reminderSkipIfLogged,
    Expression<String>? lastPaymentMode,
    Expression<String>? sheetSpreadsheetId,
    Expression<DateTime>? sheetLastSyncedAt,
    Expression<bool>? sheetAutoSync,
    Expression<bool>? sheetWifiOnly,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (householdId != null) 'household_id': householdId,
      if (selfSlot != null) 'self_slot': selfSlot,
      if (nameA != null) 'name_a': nameA,
      if (nameB != null) 'name_b': nameB,
      if (supabaseUserId != null) 'supabase_user_id': supabaseUserId,
      if (email != null) 'email': email,
      if (onboarded != null) 'onboarded': onboarded,
      if (faceIdLock != null) 'face_id_lock': faceIdLock,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (reminderTime != null) 'reminder_time': reminderTime,
      if (reminderSkipIfLogged != null)
        'reminder_skip_if_logged': reminderSkipIfLogged,
      if (lastPaymentMode != null) 'last_payment_mode': lastPaymentMode,
      if (sheetSpreadsheetId != null)
        'sheet_spreadsheet_id': sheetSpreadsheetId,
      if (sheetLastSyncedAt != null) 'sheet_last_synced_at': sheetLastSyncedAt,
      if (sheetAutoSync != null) 'sheet_auto_sync': sheetAutoSync,
      if (sheetWifiOnly != null) 'sheet_wifi_only': sheetWifiOnly,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalProfileCompanion copyWith({
    Value<String>? householdId,
    Value<String>? selfSlot,
    Value<String>? nameA,
    Value<String>? nameB,
    Value<String?>? supabaseUserId,
    Value<String?>? email,
    Value<bool>? onboarded,
    Value<bool>? faceIdLock,
    Value<bool>? reminderEnabled,
    Value<String>? reminderTime,
    Value<bool>? reminderSkipIfLogged,
    Value<String>? lastPaymentMode,
    Value<String?>? sheetSpreadsheetId,
    Value<DateTime?>? sheetLastSyncedAt,
    Value<bool>? sheetAutoSync,
    Value<bool>? sheetWifiOnly,
    Value<int>? rowid,
  }) {
    return LocalProfileCompanion(
      householdId: householdId ?? this.householdId,
      selfSlot: selfSlot ?? this.selfSlot,
      nameA: nameA ?? this.nameA,
      nameB: nameB ?? this.nameB,
      supabaseUserId: supabaseUserId ?? this.supabaseUserId,
      email: email ?? this.email,
      onboarded: onboarded ?? this.onboarded,
      faceIdLock: faceIdLock ?? this.faceIdLock,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      reminderSkipIfLogged: reminderSkipIfLogged ?? this.reminderSkipIfLogged,
      lastPaymentMode: lastPaymentMode ?? this.lastPaymentMode,
      sheetSpreadsheetId: sheetSpreadsheetId ?? this.sheetSpreadsheetId,
      sheetLastSyncedAt: sheetLastSyncedAt ?? this.sheetLastSyncedAt,
      sheetAutoSync: sheetAutoSync ?? this.sheetAutoSync,
      sheetWifiOnly: sheetWifiOnly ?? this.sheetWifiOnly,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (selfSlot.present) {
      map['self_slot'] = Variable<String>(selfSlot.value);
    }
    if (nameA.present) {
      map['name_a'] = Variable<String>(nameA.value);
    }
    if (nameB.present) {
      map['name_b'] = Variable<String>(nameB.value);
    }
    if (supabaseUserId.present) {
      map['supabase_user_id'] = Variable<String>(supabaseUserId.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (onboarded.present) {
      map['onboarded'] = Variable<bool>(onboarded.value);
    }
    if (faceIdLock.present) {
      map['face_id_lock'] = Variable<bool>(faceIdLock.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (reminderTime.present) {
      map['reminder_time'] = Variable<String>(reminderTime.value);
    }
    if (reminderSkipIfLogged.present) {
      map['reminder_skip_if_logged'] = Variable<bool>(
        reminderSkipIfLogged.value,
      );
    }
    if (lastPaymentMode.present) {
      map['last_payment_mode'] = Variable<String>(lastPaymentMode.value);
    }
    if (sheetSpreadsheetId.present) {
      map['sheet_spreadsheet_id'] = Variable<String>(sheetSpreadsheetId.value);
    }
    if (sheetLastSyncedAt.present) {
      map['sheet_last_synced_at'] = Variable<DateTime>(sheetLastSyncedAt.value);
    }
    if (sheetAutoSync.present) {
      map['sheet_auto_sync'] = Variable<bool>(sheetAutoSync.value);
    }
    if (sheetWifiOnly.present) {
      map['sheet_wifi_only'] = Variable<bool>(sheetWifiOnly.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalProfileCompanion(')
          ..write('householdId: $householdId, ')
          ..write('selfSlot: $selfSlot, ')
          ..write('nameA: $nameA, ')
          ..write('nameB: $nameB, ')
          ..write('supabaseUserId: $supabaseUserId, ')
          ..write('email: $email, ')
          ..write('onboarded: $onboarded, ')
          ..write('faceIdLock: $faceIdLock, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('reminderSkipIfLogged: $reminderSkipIfLogged, ')
          ..write('lastPaymentMode: $lastPaymentMode, ')
          ..write('sheetSpreadsheetId: $sheetSpreadsheetId, ')
          ..write('sheetLastSyncedAt: $sheetLastSyncedAt, ')
          ..write('sheetAutoSync: $sheetAutoSync, ')
          ..write('sheetWifiOnly: $sheetWifiOnly, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncLogTable extends SyncLog with TableInfo<$SyncLogTable, SyncLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncLogTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pendingBeforeMeta = const VerificationMeta(
    'pendingBefore',
  );
  @override
  late final GeneratedColumn<int> pendingBefore = GeneratedColumn<int>(
    'pending_before',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pendingAfterMeta = const VerificationMeta(
    'pendingAfter',
  );
  @override
  late final GeneratedColumn<int> pendingAfter = GeneratedColumn<int>(
    'pending_after',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorCodeMeta = const VerificationMeta(
    'errorCode',
  );
  @override
  late final GeneratedColumn<String> errorCode = GeneratedColumn<String>(
    'error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    kind,
    outcome,
    pendingBefore,
    pendingAfter,
    errorCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    } else if (isInserting) {
      context.missing(_outcomeMeta);
    }
    if (data.containsKey('pending_before')) {
      context.handle(
        _pendingBeforeMeta,
        pendingBefore.isAcceptableOrUnknown(
          data['pending_before']!,
          _pendingBeforeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pendingBeforeMeta);
    }
    if (data.containsKey('pending_after')) {
      context.handle(
        _pendingAfterMeta,
        pendingAfter.isAcceptableOrUnknown(
          data['pending_after']!,
          _pendingAfterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pendingAfterMeta);
    }
    if (data.containsKey('error_code')) {
      context.handle(
        _errorCodeMeta,
        errorCode.isAcceptableOrUnknown(data['error_code']!, _errorCodeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      )!,
      pendingBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pending_before'],
      )!,
      pendingAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pending_after'],
      )!,
      errorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_code'],
      ),
    );
  }

  @override
  $SyncLogTable createAlias(String alias) {
    return $SyncLogTable(attachedDatabase, alias);
  }
}

class SyncLogRow extends DataClass implements Insertable<SyncLogRow> {
  final int id;
  final DateTime at;

  /// `sync`, `push` or `pull`.
  final String kind;

  /// A `SyncOutcome` name, or `error` for an unexpected throw.
  final String outcome;

  /// Outbox rows waiting before and after the run.
  final int pendingBefore;
  final int pendingAfter;

  /// Exception type for `error`, else null.
  final String? errorCode;
  const SyncLogRow({
    required this.id,
    required this.at,
    required this.kind,
    required this.outcome,
    required this.pendingBefore,
    required this.pendingAfter,
    this.errorCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<DateTime>(at);
    map['kind'] = Variable<String>(kind);
    map['outcome'] = Variable<String>(outcome);
    map['pending_before'] = Variable<int>(pendingBefore);
    map['pending_after'] = Variable<int>(pendingAfter);
    if (!nullToAbsent || errorCode != null) {
      map['error_code'] = Variable<String>(errorCode);
    }
    return map;
  }

  SyncLogCompanion toCompanion(bool nullToAbsent) {
    return SyncLogCompanion(
      id: Value(id),
      at: Value(at),
      kind: Value(kind),
      outcome: Value(outcome),
      pendingBefore: Value(pendingBefore),
      pendingAfter: Value(pendingAfter),
      errorCode: errorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCode),
    );
  }

  factory SyncLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncLogRow(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      kind: serializer.fromJson<String>(json['kind']),
      outcome: serializer.fromJson<String>(json['outcome']),
      pendingBefore: serializer.fromJson<int>(json['pendingBefore']),
      pendingAfter: serializer.fromJson<int>(json['pendingAfter']),
      errorCode: serializer.fromJson<String?>(json['errorCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<DateTime>(at),
      'kind': serializer.toJson<String>(kind),
      'outcome': serializer.toJson<String>(outcome),
      'pendingBefore': serializer.toJson<int>(pendingBefore),
      'pendingAfter': serializer.toJson<int>(pendingAfter),
      'errorCode': serializer.toJson<String?>(errorCode),
    };
  }

  SyncLogRow copyWith({
    int? id,
    DateTime? at,
    String? kind,
    String? outcome,
    int? pendingBefore,
    int? pendingAfter,
    Value<String?> errorCode = const Value.absent(),
  }) => SyncLogRow(
    id: id ?? this.id,
    at: at ?? this.at,
    kind: kind ?? this.kind,
    outcome: outcome ?? this.outcome,
    pendingBefore: pendingBefore ?? this.pendingBefore,
    pendingAfter: pendingAfter ?? this.pendingAfter,
    errorCode: errorCode.present ? errorCode.value : this.errorCode,
  );
  SyncLogRow copyWithCompanion(SyncLogCompanion data) {
    return SyncLogRow(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      kind: data.kind.present ? data.kind.value : this.kind,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      pendingBefore: data.pendingBefore.present
          ? data.pendingBefore.value
          : this.pendingBefore,
      pendingAfter: data.pendingAfter.present
          ? data.pendingAfter.value
          : this.pendingAfter,
      errorCode: data.errorCode.present ? data.errorCode.value : this.errorCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogRow(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('kind: $kind, ')
          ..write('outcome: $outcome, ')
          ..write('pendingBefore: $pendingBefore, ')
          ..write('pendingAfter: $pendingAfter, ')
          ..write('errorCode: $errorCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    at,
    kind,
    outcome,
    pendingBefore,
    pendingAfter,
    errorCode,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncLogRow &&
          other.id == this.id &&
          other.at == this.at &&
          other.kind == this.kind &&
          other.outcome == this.outcome &&
          other.pendingBefore == this.pendingBefore &&
          other.pendingAfter == this.pendingAfter &&
          other.errorCode == this.errorCode);
}

class SyncLogCompanion extends UpdateCompanion<SyncLogRow> {
  final Value<int> id;
  final Value<DateTime> at;
  final Value<String> kind;
  final Value<String> outcome;
  final Value<int> pendingBefore;
  final Value<int> pendingAfter;
  final Value<String?> errorCode;
  const SyncLogCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.kind = const Value.absent(),
    this.outcome = const Value.absent(),
    this.pendingBefore = const Value.absent(),
    this.pendingAfter = const Value.absent(),
    this.errorCode = const Value.absent(),
  });
  SyncLogCompanion.insert({
    this.id = const Value.absent(),
    required DateTime at,
    required String kind,
    required String outcome,
    required int pendingBefore,
    required int pendingAfter,
    this.errorCode = const Value.absent(),
  }) : at = Value(at),
       kind = Value(kind),
       outcome = Value(outcome),
       pendingBefore = Value(pendingBefore),
       pendingAfter = Value(pendingAfter);
  static Insertable<SyncLogRow> custom({
    Expression<int>? id,
    Expression<DateTime>? at,
    Expression<String>? kind,
    Expression<String>? outcome,
    Expression<int>? pendingBefore,
    Expression<int>? pendingAfter,
    Expression<String>? errorCode,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (kind != null) 'kind': kind,
      if (outcome != null) 'outcome': outcome,
      if (pendingBefore != null) 'pending_before': pendingBefore,
      if (pendingAfter != null) 'pending_after': pendingAfter,
      if (errorCode != null) 'error_code': errorCode,
    });
  }

  SyncLogCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? at,
    Value<String>? kind,
    Value<String>? outcome,
    Value<int>? pendingBefore,
    Value<int>? pendingAfter,
    Value<String?>? errorCode,
  }) {
    return SyncLogCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      kind: kind ?? this.kind,
      outcome: outcome ?? this.outcome,
      pendingBefore: pendingBefore ?? this.pendingBefore,
      pendingAfter: pendingAfter ?? this.pendingAfter,
      errorCode: errorCode ?? this.errorCode,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (pendingBefore.present) {
      map['pending_before'] = Variable<int>(pendingBefore.value);
    }
    if (pendingAfter.present) {
      map['pending_after'] = Variable<int>(pendingAfter.value);
    }
    if (errorCode.present) {
      map['error_code'] = Variable<String>(errorCode.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('kind: $kind, ')
          ..write('outcome: $outcome, ')
          ..write('pendingBefore: $pendingBefore, ')
          ..write('pendingAfter: $pendingAfter, ')
          ..write('errorCode: $errorCode')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $EntriesTable entries = $EntriesTable(this);
  late final $RecurringRulesTable recurringRules = $RecurringRulesTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final $LocalProfileTable localProfile = $LocalProfileTable(this);
  late final $SyncLogTable syncLog = $SyncLogTable(this);
  late final Index entriesHouseholdMonth = Index(
    'entries_household_month',
    'CREATE INDEX entries_household_month ON entries (household_id, occurred_on)',
  );
  late final Index entriesOccurredOn = Index(
    'entries_occurred_on',
    'CREATE INDEX entries_occurred_on ON entries (occurred_on)',
  );
  late final Index entriesRecurringRule = Index(
    'entries_recurring_rule',
    'CREATE INDEX entries_recurring_rule ON entries (recurring_rule_id)',
  );
  late final Index outboxTableRow = Index(
    'outbox_table_row',
    'CREATE INDEX outbox_table_row ON outbox (table_name, row_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categories,
    entries,
    recurringRules,
    outbox,
    syncState,
    localProfile,
    syncLog,
    entriesHouseholdMonth,
    entriesOccurredOn,
    entriesRecurringRule,
    outboxTableRow,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String householdId,
  required String name,
  required String shortName,
  required String icon,
  required String grp,
  Value<int> monthlyBudgetPaise,
  Value<int> sortOrder,
  Value<bool> archived,
  Value<DateTime> clientModifiedAt,
  Value<DateTime?> serverUpdatedAt,
  Value<String?> modifiedBy,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> householdId,
  Value<String> name,
  Value<String> shortName,
  Value<String> icon,
  Value<String> grp,
  Value<int> monthlyBudgetPaise,
  Value<int> sortOrder,
  Value<bool> archived,
  Value<DateTime> clientModifiedAt,
  Value<DateTime?> serverUpdatedAt,
  Value<String?> modifiedBy,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortName => $composableBuilder(
    column: $table.shortName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grp => $composableBuilder(
    column: $table.grp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyBudgetPaise => $composableBuilder(
    column: $table.monthlyBudgetPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientModifiedAt => $composableBuilder(
    column: $table.clientModifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortName => $composableBuilder(
    column: $table.shortName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grp => $composableBuilder(
    column: $table.grp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyBudgetPaise => $composableBuilder(
    column: $table.monthlyBudgetPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientModifiedAt => $composableBuilder(
    column: $table.clientModifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get shortName =>
      $composableBuilder(column: $table.shortName, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get grp =>
      $composableBuilder(column: $table.grp, builder: (column) => column);

  GeneratedColumn<int> get monthlyBudgetPaise => $composableBuilder(
    column: $table.monthlyBudgetPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<DateTime> get clientModifiedAt => $composableBuilder(
    column: $table.clientModifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          CategoryRow,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (
            CategoryRow,
            BaseReferences<_$AppDatabase, $CategoriesTable, CategoryRow>,
          ),
          CategoryRow,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> householdId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> shortName = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> grp = const Value.absent(),
                Value<int> monthlyBudgetPaise = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime> clientModifiedAt = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<String?> modifiedBy = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                householdId: householdId,
                name: name,
                shortName: shortName,
                icon: icon,
                grp: grp,
                monthlyBudgetPaise: monthlyBudgetPaise,
                sortOrder: sortOrder,
                archived: archived,
                clientModifiedAt: clientModifiedAt,
                serverUpdatedAt: serverUpdatedAt,
                modifiedBy: modifiedBy,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String householdId,
                required String name,
                required String shortName,
                required String icon,
                required String grp,
                Value<int> monthlyBudgetPaise = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime> clientModifiedAt = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<String?> modifiedBy = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                householdId: householdId,
                name: name,
                shortName: shortName,
                icon: icon,
                grp: grp,
                monthlyBudgetPaise: monthlyBudgetPaise,
                sortOrder: sortOrder,
                archived: archived,
                clientModifiedAt: clientModifiedAt,
                serverUpdatedAt: serverUpdatedAt,
                modifiedBy: modifiedBy,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, CategoryRow>(table),
                  BaseReferences<_$AppDatabase, $CategoriesTable, CategoryRow>(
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

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      CategoryRow,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (
        CategoryRow,
        BaseReferences<_$AppDatabase, $CategoriesTable, CategoryRow>,
      ),
      CategoryRow,
      PrefetchHooks Function()
    >;
typedef $$EntriesTableCreateCompanionBuilder = EntriesCompanion Function({
  required String id,
  required String householdId,
  required String kind,
  required int amountPaise,
  required String occurredOn,
  Value<String?> categoryId,
  Value<String?> incomeSource,
  required String payer,
  Value<String?> payee,
  Value<String> split,
  Value<String?> paymentMode,
  Value<String?> note,
  Value<String?> recurringRuleId,
  Value<String> source,
  Value<String?> sheetRowKey,
  Value<DateTime> clientModifiedAt,
  Value<DateTime?> serverUpdatedAt,
  Value<String?> modifiedBy,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$EntriesTableUpdateCompanionBuilder = EntriesCompanion Function({
  Value<String> id,
  Value<String> householdId,
  Value<String> kind,
  Value<int> amountPaise,
  Value<String> occurredOn,
  Value<String?> categoryId,
  Value<String?> incomeSource,
  Value<String> payer,
  Value<String?> payee,
  Value<String> split,
  Value<String?> paymentMode,
  Value<String?> note,
  Value<String?> recurringRuleId,
  Value<String> source,
  Value<String?> sheetRowKey,
  Value<DateTime> clientModifiedAt,
  Value<DateTime?> serverUpdatedAt,
  Value<String?> modifiedBy,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$EntriesTableFilterComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredOn => $composableBuilder(
    column: $table.occurredOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get incomeSource => $composableBuilder(
    column: $table.incomeSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payer => $composableBuilder(
    column: $table.payer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payee => $composableBuilder(
    column: $table.payee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get split => $composableBuilder(
    column: $table.split,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recurringRuleId => $composableBuilder(
    column: $table.recurringRuleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sheetRowKey => $composableBuilder(
    column: $table.sheetRowKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientModifiedAt => $composableBuilder(
    column: $table.clientModifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredOn => $composableBuilder(
    column: $table.occurredOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incomeSource => $composableBuilder(
    column: $table.incomeSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payer => $composableBuilder(
    column: $table.payer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payee => $composableBuilder(
    column: $table.payee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get split => $composableBuilder(
    column: $table.split,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurringRuleId => $composableBuilder(
    column: $table.recurringRuleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sheetRowKey => $composableBuilder(
    column: $table.sheetRowKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientModifiedAt => $composableBuilder(
    column: $table.clientModifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get occurredOn => $composableBuilder(
    column: $table.occurredOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get incomeSource => $composableBuilder(
    column: $table.incomeSource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payer =>
      $composableBuilder(column: $table.payer, builder: (column) => column);

  GeneratedColumn<String> get payee =>
      $composableBuilder(column: $table.payee, builder: (column) => column);

  GeneratedColumn<String> get split =>
      $composableBuilder(column: $table.split, builder: (column) => column);

  GeneratedColumn<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get recurringRuleId => $composableBuilder(
    column: $table.recurringRuleId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sheetRowKey => $composableBuilder(
    column: $table.sheetRowKey,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get clientModifiedAt => $composableBuilder(
    column: $table.clientModifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$EntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntriesTable,
          EntryRow,
          $$EntriesTableFilterComposer,
          $$EntriesTableOrderingComposer,
          $$EntriesTableAnnotationComposer,
          $$EntriesTableCreateCompanionBuilder,
          $$EntriesTableUpdateCompanionBuilder,
          (EntryRow, BaseReferences<_$AppDatabase, $EntriesTable, EntryRow>),
          EntryRow,
          PrefetchHooks Function()
        > {
  $$EntriesTableTableManager(_$AppDatabase db, $EntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> householdId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<String> occurredOn = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> incomeSource = const Value.absent(),
                Value<String> payer = const Value.absent(),
                Value<String?> payee = const Value.absent(),
                Value<String> split = const Value.absent(),
                Value<String?> paymentMode = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> recurringRuleId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> sheetRowKey = const Value.absent(),
                Value<DateTime> clientModifiedAt = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<String?> modifiedBy = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntriesCompanion(
                id: id,
                householdId: householdId,
                kind: kind,
                amountPaise: amountPaise,
                occurredOn: occurredOn,
                categoryId: categoryId,
                incomeSource: incomeSource,
                payer: payer,
                payee: payee,
                split: split,
                paymentMode: paymentMode,
                note: note,
                recurringRuleId: recurringRuleId,
                source: source,
                sheetRowKey: sheetRowKey,
                clientModifiedAt: clientModifiedAt,
                serverUpdatedAt: serverUpdatedAt,
                modifiedBy: modifiedBy,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String householdId,
                required String kind,
                required int amountPaise,
                required String occurredOn,
                Value<String?> categoryId = const Value.absent(),
                Value<String?> incomeSource = const Value.absent(),
                required String payer,
                Value<String?> payee = const Value.absent(),
                Value<String> split = const Value.absent(),
                Value<String?> paymentMode = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> recurringRuleId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> sheetRowKey = const Value.absent(),
                Value<DateTime> clientModifiedAt = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<String?> modifiedBy = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntriesCompanion.insert(
                id: id,
                householdId: householdId,
                kind: kind,
                amountPaise: amountPaise,
                occurredOn: occurredOn,
                categoryId: categoryId,
                incomeSource: incomeSource,
                payer: payer,
                payee: payee,
                split: split,
                paymentMode: paymentMode,
                note: note,
                recurringRuleId: recurringRuleId,
                source: source,
                sheetRowKey: sheetRowKey,
                clientModifiedAt: clientModifiedAt,
                serverUpdatedAt: serverUpdatedAt,
                modifiedBy: modifiedBy,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntriesTable, EntryRow>(table),
                  BaseReferences<_$AppDatabase, $EntriesTable, EntryRow>(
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

typedef $$EntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntriesTable,
      EntryRow,
      $$EntriesTableFilterComposer,
      $$EntriesTableOrderingComposer,
      $$EntriesTableAnnotationComposer,
      $$EntriesTableCreateCompanionBuilder,
      $$EntriesTableUpdateCompanionBuilder,
      (EntryRow, BaseReferences<_$AppDatabase, $EntriesTable, EntryRow>),
      EntryRow,
      PrefetchHooks Function()
    >;
typedef $$RecurringRulesTableCreateCompanionBuilder =
    RecurringRulesCompanion Function({
      required String id,
      required String householdId,
      required String template,
      required int dayOfMonth,
      required String startsOn,
      Value<String?> endsOn,
      Value<String> skippedMonths,
      Value<bool> paused,
      Value<DateTime> clientModifiedAt,
      Value<DateTime?> serverUpdatedAt,
      Value<String?> modifiedBy,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$RecurringRulesTableUpdateCompanionBuilder =
    RecurringRulesCompanion Function({
      Value<String> id,
      Value<String> householdId,
      Value<String> template,
      Value<int> dayOfMonth,
      Value<String> startsOn,
      Value<String?> endsOn,
      Value<String> skippedMonths,
      Value<bool> paused,
      Value<DateTime> clientModifiedAt,
      Value<DateTime?> serverUpdatedAt,
      Value<String?> modifiedBy,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$RecurringRulesTableFilterComposer
    extends Composer<_$AppDatabase, $RecurringRulesTable> {
  $$RecurringRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get template => $composableBuilder(
    column: $table.template,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skippedMonths => $composableBuilder(
    column: $table.skippedMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get paused => $composableBuilder(
    column: $table.paused,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientModifiedAt => $composableBuilder(
    column: $table.clientModifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecurringRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecurringRulesTable> {
  $$RecurringRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get template => $composableBuilder(
    column: $table.template,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skippedMonths => $composableBuilder(
    column: $table.skippedMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get paused => $composableBuilder(
    column: $table.paused,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientModifiedAt => $composableBuilder(
    column: $table.clientModifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecurringRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecurringRulesTable> {
  $$RecurringRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get template =>
      $composableBuilder(column: $table.template, builder: (column) => column);

  GeneratedColumn<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startsOn =>
      $composableBuilder(column: $table.startsOn, builder: (column) => column);

  GeneratedColumn<String> get endsOn =>
      $composableBuilder(column: $table.endsOn, builder: (column) => column);

  GeneratedColumn<String> get skippedMonths => $composableBuilder(
    column: $table.skippedMonths,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get paused =>
      $composableBuilder(column: $table.paused, builder: (column) => column);

  GeneratedColumn<DateTime> get clientModifiedAt => $composableBuilder(
    column: $table.clientModifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$RecurringRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecurringRulesTable,
          RecurringRuleRow,
          $$RecurringRulesTableFilterComposer,
          $$RecurringRulesTableOrderingComposer,
          $$RecurringRulesTableAnnotationComposer,
          $$RecurringRulesTableCreateCompanionBuilder,
          $$RecurringRulesTableUpdateCompanionBuilder,
          (
            RecurringRuleRow,
            BaseReferences<
              _$AppDatabase,
              $RecurringRulesTable,
              RecurringRuleRow
            >,
          ),
          RecurringRuleRow,
          PrefetchHooks Function()
        > {
  $$RecurringRulesTableTableManager(
    _$AppDatabase db,
    $RecurringRulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurringRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecurringRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecurringRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> householdId = const Value.absent(),
                Value<String> template = const Value.absent(),
                Value<int> dayOfMonth = const Value.absent(),
                Value<String> startsOn = const Value.absent(),
                Value<String?> endsOn = const Value.absent(),
                Value<String> skippedMonths = const Value.absent(),
                Value<bool> paused = const Value.absent(),
                Value<DateTime> clientModifiedAt = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<String?> modifiedBy = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecurringRulesCompanion(
                id: id,
                householdId: householdId,
                template: template,
                dayOfMonth: dayOfMonth,
                startsOn: startsOn,
                endsOn: endsOn,
                skippedMonths: skippedMonths,
                paused: paused,
                clientModifiedAt: clientModifiedAt,
                serverUpdatedAt: serverUpdatedAt,
                modifiedBy: modifiedBy,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String householdId,
                required String template,
                required int dayOfMonth,
                required String startsOn,
                Value<String?> endsOn = const Value.absent(),
                Value<String> skippedMonths = const Value.absent(),
                Value<bool> paused = const Value.absent(),
                Value<DateTime> clientModifiedAt = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<String?> modifiedBy = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecurringRulesCompanion.insert(
                id: id,
                householdId: householdId,
                template: template,
                dayOfMonth: dayOfMonth,
                startsOn: startsOn,
                endsOn: endsOn,
                skippedMonths: skippedMonths,
                paused: paused,
                clientModifiedAt: clientModifiedAt,
                serverUpdatedAt: serverUpdatedAt,
                modifiedBy: modifiedBy,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecurringRulesTable, RecurringRuleRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RecurringRulesTable,
                    RecurringRuleRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecurringRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecurringRulesTable,
      RecurringRuleRow,
      $$RecurringRulesTableFilterComposer,
      $$RecurringRulesTableOrderingComposer,
      $$RecurringRulesTableAnnotationComposer,
      $$RecurringRulesTableCreateCompanionBuilder,
      $$RecurringRulesTableUpdateCompanionBuilder,
      (
        RecurringRuleRow,
        BaseReferences<_$AppDatabase, $RecurringRulesTable, RecurringRuleRow>,
      ),
      RecurringRuleRow,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  required String targetTable,
  required String rowId,
  required DateTime queuedAt,
  Value<int> attempts,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  Value<String> targetTable,
  Value<String> rowId,
  Value<DateTime> queuedAt,
  Value<int> attempts,
});

class $$OutboxTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetTable => $composableBuilder(
    column: $table.targetTable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetTable => $composableBuilder(
    column: $table.targetTable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get targetTable => $composableBuilder(
    column: $table.targetTable,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<DateTime> get queuedAt =>
      $composableBuilder(column: $table.queuedAt, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxTable,
          OutboxRow,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxRow, BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$AppDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> targetTable = const Value.absent(),
                Value<String> rowId = const Value.absent(),
                Value<DateTime> queuedAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
              }) => OutboxCompanion(
                seq: seq,
                targetTable: targetTable,
                rowId: rowId,
                queuedAt: queuedAt,
                attempts: attempts,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String targetTable,
                required String rowId,
                required DateTime queuedAt,
                Value<int> attempts = const Value.absent(),
              }) => OutboxCompanion.insert(
                seq: seq,
                targetTable: targetTable,
                rowId: rowId,
                queuedAt: queuedAt,
                attempts: attempts,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxRow>(table),
                  BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>(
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

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxTable,
      OutboxRow,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxRow, BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>),
      OutboxRow,
      PrefetchHooks Function()
    >;
typedef $$SyncStateTableCreateCompanionBuilder = SyncStateCompanion Function({
  required String targetTable,
  Value<DateTime?> lastPulledServerTime,
  Value<int> rowid,
});
typedef $$SyncStateTableUpdateCompanionBuilder = SyncStateCompanion Function({
  Value<String> targetTable,
  Value<DateTime?> lastPulledServerTime,
  Value<int> rowid,
});

class $$SyncStateTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get targetTable => $composableBuilder(
    column: $table.targetTable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPulledServerTime => $composableBuilder(
    column: $table.lastPulledServerTime,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStateTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get targetTable => $composableBuilder(
    column: $table.targetTable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPulledServerTime => $composableBuilder(
    column: $table.lastPulledServerTime,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get targetTable => $composableBuilder(
    column: $table.targetTable,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastPulledServerTime => $composableBuilder(
    column: $table.lastPulledServerTime,
    builder: (column) => column,
  );
}

class $$SyncStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStateTable,
          SyncStateRow,
          $$SyncStateTableFilterComposer,
          $$SyncStateTableOrderingComposer,
          $$SyncStateTableAnnotationComposer,
          $$SyncStateTableCreateCompanionBuilder,
          $$SyncStateTableUpdateCompanionBuilder,
          (
            SyncStateRow,
            BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>,
          ),
          SyncStateRow,
          PrefetchHooks Function()
        > {
  $$SyncStateTableTableManager(_$AppDatabase db, $SyncStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> targetTable = const Value.absent(),
                Value<DateTime?> lastPulledServerTime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStateCompanion(
                targetTable: targetTable,
                lastPulledServerTime: lastPulledServerTime,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String targetTable,
                Value<DateTime?> lastPulledServerTime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStateCompanion.insert(
                targetTable: targetTable,
                lastPulledServerTime: lastPulledServerTime,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStateTable, SyncStateRow>(table),
                  BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>(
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

typedef $$SyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStateTable,
      SyncStateRow,
      $$SyncStateTableFilterComposer,
      $$SyncStateTableOrderingComposer,
      $$SyncStateTableAnnotationComposer,
      $$SyncStateTableCreateCompanionBuilder,
      $$SyncStateTableUpdateCompanionBuilder,
      (
        SyncStateRow,
        BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>,
      ),
      SyncStateRow,
      PrefetchHooks Function()
    >;
typedef $$LocalProfileTableCreateCompanionBuilder =
    LocalProfileCompanion Function({
      required String householdId,
      Value<String> selfSlot,
      Value<String> nameA,
      Value<String> nameB,
      Value<String?> supabaseUserId,
      Value<String?> email,
      Value<bool> onboarded,
      Value<bool> faceIdLock,
      Value<bool> reminderEnabled,
      Value<String> reminderTime,
      Value<bool> reminderSkipIfLogged,
      Value<String> lastPaymentMode,
      Value<String?> sheetSpreadsheetId,
      Value<DateTime?> sheetLastSyncedAt,
      Value<bool> sheetAutoSync,
      Value<bool> sheetWifiOnly,
      Value<int> rowid,
    });
typedef $$LocalProfileTableUpdateCompanionBuilder =
    LocalProfileCompanion Function({
      Value<String> householdId,
      Value<String> selfSlot,
      Value<String> nameA,
      Value<String> nameB,
      Value<String?> supabaseUserId,
      Value<String?> email,
      Value<bool> onboarded,
      Value<bool> faceIdLock,
      Value<bool> reminderEnabled,
      Value<String> reminderTime,
      Value<bool> reminderSkipIfLogged,
      Value<String> lastPaymentMode,
      Value<String?> sheetSpreadsheetId,
      Value<DateTime?> sheetLastSyncedAt,
      Value<bool> sheetAutoSync,
      Value<bool> sheetWifiOnly,
      Value<int> rowid,
    });

class $$LocalProfileTableFilterComposer
    extends Composer<_$AppDatabase, $LocalProfileTable> {
  $$LocalProfileTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selfSlot => $composableBuilder(
    column: $table.selfSlot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameA => $composableBuilder(
    column: $table.nameA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameB => $composableBuilder(
    column: $table.nameB,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supabaseUserId => $composableBuilder(
    column: $table.supabaseUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboarded => $composableBuilder(
    column: $table.onboarded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get faceIdLock => $composableBuilder(
    column: $table.faceIdLock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderSkipIfLogged => $composableBuilder(
    column: $table.reminderSkipIfLogged,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastPaymentMode => $composableBuilder(
    column: $table.lastPaymentMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sheetSpreadsheetId => $composableBuilder(
    column: $table.sheetSpreadsheetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sheetLastSyncedAt => $composableBuilder(
    column: $table.sheetLastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sheetAutoSync => $composableBuilder(
    column: $table.sheetAutoSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sheetWifiOnly => $composableBuilder(
    column: $table.sheetWifiOnly,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalProfileTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalProfileTable> {
  $$LocalProfileTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selfSlot => $composableBuilder(
    column: $table.selfSlot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameA => $composableBuilder(
    column: $table.nameA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameB => $composableBuilder(
    column: $table.nameB,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supabaseUserId => $composableBuilder(
    column: $table.supabaseUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboarded => $composableBuilder(
    column: $table.onboarded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get faceIdLock => $composableBuilder(
    column: $table.faceIdLock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderSkipIfLogged => $composableBuilder(
    column: $table.reminderSkipIfLogged,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastPaymentMode => $composableBuilder(
    column: $table.lastPaymentMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sheetSpreadsheetId => $composableBuilder(
    column: $table.sheetSpreadsheetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sheetLastSyncedAt => $composableBuilder(
    column: $table.sheetLastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sheetAutoSync => $composableBuilder(
    column: $table.sheetAutoSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sheetWifiOnly => $composableBuilder(
    column: $table.sheetWifiOnly,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalProfileTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalProfileTable> {
  $$LocalProfileTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selfSlot =>
      $composableBuilder(column: $table.selfSlot, builder: (column) => column);

  GeneratedColumn<String> get nameA =>
      $composableBuilder(column: $table.nameA, builder: (column) => column);

  GeneratedColumn<String> get nameB =>
      $composableBuilder(column: $table.nameB, builder: (column) => column);

  GeneratedColumn<String> get supabaseUserId => $composableBuilder(
    column: $table.supabaseUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<bool> get onboarded =>
      $composableBuilder(column: $table.onboarded, builder: (column) => column);

  GeneratedColumn<bool> get faceIdLock => $composableBuilder(
    column: $table.faceIdLock,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reminderSkipIfLogged => $composableBuilder(
    column: $table.reminderSkipIfLogged,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastPaymentMode => $composableBuilder(
    column: $table.lastPaymentMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sheetSpreadsheetId => $composableBuilder(
    column: $table.sheetSpreadsheetId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get sheetLastSyncedAt => $composableBuilder(
    column: $table.sheetLastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get sheetAutoSync => $composableBuilder(
    column: $table.sheetAutoSync,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get sheetWifiOnly => $composableBuilder(
    column: $table.sheetWifiOnly,
    builder: (column) => column,
  );
}

class $$LocalProfileTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalProfileTable,
          LocalProfileRow,
          $$LocalProfileTableFilterComposer,
          $$LocalProfileTableOrderingComposer,
          $$LocalProfileTableAnnotationComposer,
          $$LocalProfileTableCreateCompanionBuilder,
          $$LocalProfileTableUpdateCompanionBuilder,
          (
            LocalProfileRow,
            BaseReferences<_$AppDatabase, $LocalProfileTable, LocalProfileRow>,
          ),
          LocalProfileRow,
          PrefetchHooks Function()
        > {
  $$LocalProfileTableTableManager(_$AppDatabase db, $LocalProfileTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalProfileTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalProfileTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalProfileTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> householdId = const Value.absent(),
                Value<String> selfSlot = const Value.absent(),
                Value<String> nameA = const Value.absent(),
                Value<String> nameB = const Value.absent(),
                Value<String?> supabaseUserId = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<bool> onboarded = const Value.absent(),
                Value<bool> faceIdLock = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<String> reminderTime = const Value.absent(),
                Value<bool> reminderSkipIfLogged = const Value.absent(),
                Value<String> lastPaymentMode = const Value.absent(),
                Value<String?> sheetSpreadsheetId = const Value.absent(),
                Value<DateTime?> sheetLastSyncedAt = const Value.absent(),
                Value<bool> sheetAutoSync = const Value.absent(),
                Value<bool> sheetWifiOnly = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalProfileCompanion(
                householdId: householdId,
                selfSlot: selfSlot,
                nameA: nameA,
                nameB: nameB,
                supabaseUserId: supabaseUserId,
                email: email,
                onboarded: onboarded,
                faceIdLock: faceIdLock,
                reminderEnabled: reminderEnabled,
                reminderTime: reminderTime,
                reminderSkipIfLogged: reminderSkipIfLogged,
                lastPaymentMode: lastPaymentMode,
                sheetSpreadsheetId: sheetSpreadsheetId,
                sheetLastSyncedAt: sheetLastSyncedAt,
                sheetAutoSync: sheetAutoSync,
                sheetWifiOnly: sheetWifiOnly,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String householdId,
                Value<String> selfSlot = const Value.absent(),
                Value<String> nameA = const Value.absent(),
                Value<String> nameB = const Value.absent(),
                Value<String?> supabaseUserId = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<bool> onboarded = const Value.absent(),
                Value<bool> faceIdLock = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<String> reminderTime = const Value.absent(),
                Value<bool> reminderSkipIfLogged = const Value.absent(),
                Value<String> lastPaymentMode = const Value.absent(),
                Value<String?> sheetSpreadsheetId = const Value.absent(),
                Value<DateTime?> sheetLastSyncedAt = const Value.absent(),
                Value<bool> sheetAutoSync = const Value.absent(),
                Value<bool> sheetWifiOnly = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalProfileCompanion.insert(
                householdId: householdId,
                selfSlot: selfSlot,
                nameA: nameA,
                nameB: nameB,
                supabaseUserId: supabaseUserId,
                email: email,
                onboarded: onboarded,
                faceIdLock: faceIdLock,
                reminderEnabled: reminderEnabled,
                reminderTime: reminderTime,
                reminderSkipIfLogged: reminderSkipIfLogged,
                lastPaymentMode: lastPaymentMode,
                sheetSpreadsheetId: sheetSpreadsheetId,
                sheetLastSyncedAt: sheetLastSyncedAt,
                sheetAutoSync: sheetAutoSync,
                sheetWifiOnly: sheetWifiOnly,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalProfileTable, LocalProfileRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalProfileTable,
                    LocalProfileRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalProfileTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalProfileTable,
      LocalProfileRow,
      $$LocalProfileTableFilterComposer,
      $$LocalProfileTableOrderingComposer,
      $$LocalProfileTableAnnotationComposer,
      $$LocalProfileTableCreateCompanionBuilder,
      $$LocalProfileTableUpdateCompanionBuilder,
      (
        LocalProfileRow,
        BaseReferences<_$AppDatabase, $LocalProfileTable, LocalProfileRow>,
      ),
      LocalProfileRow,
      PrefetchHooks Function()
    >;
typedef $$SyncLogTableCreateCompanionBuilder = SyncLogCompanion Function({
  Value<int> id,
  required DateTime at,
  required String kind,
  required String outcome,
  required int pendingBefore,
  required int pendingAfter,
  Value<String?> errorCode,
});
typedef $$SyncLogTableUpdateCompanionBuilder = SyncLogCompanion Function({
  Value<int> id,
  Value<DateTime> at,
  Value<String> kind,
  Value<String> outcome,
  Value<int> pendingBefore,
  Value<int> pendingAfter,
  Value<String?> errorCode,
});

class $$SyncLogTableFilterComposer
    extends Composer<_$AppDatabase, $SyncLogTable> {
  $$SyncLogTableFilterComposer({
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

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pendingBefore => $composableBuilder(
    column: $table.pendingBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pendingAfter => $composableBuilder(
    column: $table.pendingAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncLogTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncLogTable> {
  $$SyncLogTableOrderingComposer({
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

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pendingBefore => $composableBuilder(
    column: $table.pendingBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pendingAfter => $composableBuilder(
    column: $table.pendingAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncLogTable> {
  $$SyncLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<int> get pendingBefore => $composableBuilder(
    column: $table.pendingBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pendingAfter => $composableBuilder(
    column: $table.pendingAfter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorCode =>
      $composableBuilder(column: $table.errorCode, builder: (column) => column);
}

class $$SyncLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncLogTable,
          SyncLogRow,
          $$SyncLogTableFilterComposer,
          $$SyncLogTableOrderingComposer,
          $$SyncLogTableAnnotationComposer,
          $$SyncLogTableCreateCompanionBuilder,
          $$SyncLogTableUpdateCompanionBuilder,
          (
            SyncLogRow,
            BaseReferences<_$AppDatabase, $SyncLogTable, SyncLogRow>,
          ),
          SyncLogRow,
          PrefetchHooks Function()
        > {
  $$SyncLogTableTableManager(_$AppDatabase db, $SyncLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> outcome = const Value.absent(),
                Value<int> pendingBefore = const Value.absent(),
                Value<int> pendingAfter = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
              }) => SyncLogCompanion(
                id: id,
                at: at,
                kind: kind,
                outcome: outcome,
                pendingBefore: pendingBefore,
                pendingAfter: pendingAfter,
                errorCode: errorCode,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime at,
                required String kind,
                required String outcome,
                required int pendingBefore,
                required int pendingAfter,
                Value<String?> errorCode = const Value.absent(),
              }) => SyncLogCompanion.insert(
                id: id,
                at: at,
                kind: kind,
                outcome: outcome,
                pendingBefore: pendingBefore,
                pendingAfter: pendingAfter,
                errorCode: errorCode,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncLogTable, SyncLogRow>(table),
                  BaseReferences<_$AppDatabase, $SyncLogTable, SyncLogRow>(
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

typedef $$SyncLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncLogTable,
      SyncLogRow,
      $$SyncLogTableFilterComposer,
      $$SyncLogTableOrderingComposer,
      $$SyncLogTableAnnotationComposer,
      $$SyncLogTableCreateCompanionBuilder,
      $$SyncLogTableUpdateCompanionBuilder,
      (SyncLogRow, BaseReferences<_$AppDatabase, $SyncLogTable, SyncLogRow>),
      SyncLogRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$EntriesTableTableManager get entries =>
      $$EntriesTableTableManager(_db, _db.entries);
  $$RecurringRulesTableTableManager get recurringRules =>
      $$RecurringRulesTableTableManager(_db, _db.recurringRules);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$SyncStateTableTableManager get syncState =>
      $$SyncStateTableTableManager(_db, _db.syncState);
  $$LocalProfileTableTableManager get localProfile =>
      $$LocalProfileTableTableManager(_db, _db.localProfile);
  $$SyncLogTableTableManager get syncLog =>
      $$SyncLogTableTableManager(_db, _db.syncLog);
}
