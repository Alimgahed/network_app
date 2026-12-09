// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drift_database.dart';

// ignore_for_file: type=lint
class $LinksTable extends Links with TableInfo<$LinksTable, Link> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LinksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ipAddressMeta = const VerificationMeta(
    'ipAddress',
  );
  @override
  late final GeneratedColumn<String> ipAddress = GeneratedColumn<String>(
    'ip_address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _siteMeta = const VerificationMeta('site');
  @override
  late final GeneratedColumn<String> site = GeneratedColumn<String>(
    'site',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intervalMeta = const VerificationMeta(
    'interval',
  );
  @override
  late final GeneratedColumn<int> interval = GeneratedColumn<int>(
    'interval',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _branchNameMeta = const VerificationMeta(
    'branchName',
  );
  @override
  late final GeneratedColumn<String> branchName = GeneratedColumn<String>(
    'branch_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _branchLlOrderMeta = const VerificationMeta(
    'branchLlOrder',
  );
  @override
  late final GeneratedColumn<String> branchLlOrder = GeneratedColumn<String>(
    'branch_ll_order',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _stationNameMeta = const VerificationMeta(
    'stationName',
  );
  @override
  late final GeneratedColumn<String> stationName = GeneratedColumn<String>(
    'station_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _stationLlOrderMeta = const VerificationMeta(
    'stationLlOrder',
  );
  @override
  late final GeneratedColumn<String> stationLlOrder = GeneratedColumn<String>(
    'station_ll_order',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monitoringEnabledMeta = const VerificationMeta(
    'monitoringEnabled',
  );
  @override
  late final GeneratedColumn<bool> monitoringEnabled = GeneratedColumn<bool>(
    'monitoring_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("monitoring_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
    'notifications_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    ipAddress,
    site,
    type,
    interval,
    notes,
    branchName,
    branchLlOrder,
    stationName,
    stationLlOrder,
    createdAt,
    monitoringEnabled,
    notificationsEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'links';
  @override
  VerificationContext validateIntegrity(
    Insertable<Link> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('ip_address')) {
      context.handle(
        _ipAddressMeta,
        ipAddress.isAcceptableOrUnknown(data['ip_address']!, _ipAddressMeta),
      );
    } else if (isInserting) {
      context.missing(_ipAddressMeta);
    }
    if (data.containsKey('site')) {
      context.handle(
        _siteMeta,
        site.isAcceptableOrUnknown(data['site']!, _siteMeta),
      );
    } else if (isInserting) {
      context.missing(_siteMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('interval')) {
      context.handle(
        _intervalMeta,
        interval.isAcceptableOrUnknown(data['interval']!, _intervalMeta),
      );
    } else if (isInserting) {
      context.missing(_intervalMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('branch_name')) {
      context.handle(
        _branchNameMeta,
        branchName.isAcceptableOrUnknown(data['branch_name']!, _branchNameMeta),
      );
    }
    if (data.containsKey('branch_ll_order')) {
      context.handle(
        _branchLlOrderMeta,
        branchLlOrder.isAcceptableOrUnknown(
          data['branch_ll_order']!,
          _branchLlOrderMeta,
        ),
      );
    }
    if (data.containsKey('station_name')) {
      context.handle(
        _stationNameMeta,
        stationName.isAcceptableOrUnknown(
          data['station_name']!,
          _stationNameMeta,
        ),
      );
    }
    if (data.containsKey('station_ll_order')) {
      context.handle(
        _stationLlOrderMeta,
        stationLlOrder.isAcceptableOrUnknown(
          data['station_ll_order']!,
          _stationLlOrderMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('monitoring_enabled')) {
      context.handle(
        _monitoringEnabledMeta,
        monitoringEnabled.isAcceptableOrUnknown(
          data['monitoring_enabled']!,
          _monitoringEnabledMeta,
        ),
      );
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
        _notificationsEnabledMeta,
        notificationsEnabled.isAcceptableOrUnknown(
          data['notifications_enabled']!,
          _notificationsEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Link map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Link(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      ipAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ip_address'],
      )!,
      site: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}site'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      interval: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      branchName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_name'],
      )!,
      branchLlOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_ll_order'],
      )!,
      stationName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station_name'],
      )!,
      stationLlOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station_ll_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      monitoringEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}monitoring_enabled'],
      )!,
      notificationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_enabled'],
      )!,
    );
  }

  @override
  $LinksTable createAlias(String alias) {
    return $LinksTable(attachedDatabase, alias);
  }
}

class Link extends DataClass implements Insertable<Link> {
  final int id;
  final String name;
  final String ipAddress;
  final String site;
  final String type;
  final int interval;
  final String notes;
  final String branchName;
  final String branchLlOrder;
  final String stationName;
  final String stationLlOrder;
  final DateTime createdAt;
  final bool monitoringEnabled;
  final bool notificationsEnabled;
  const Link({
    required this.id,
    required this.name,
    required this.ipAddress,
    required this.site,
    required this.type,
    required this.interval,
    required this.notes,
    required this.branchName,
    required this.branchLlOrder,
    required this.stationName,
    required this.stationLlOrder,
    required this.createdAt,
    required this.monitoringEnabled,
    required this.notificationsEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['ip_address'] = Variable<String>(ipAddress);
    map['site'] = Variable<String>(site);
    map['type'] = Variable<String>(type);
    map['interval'] = Variable<int>(interval);
    map['notes'] = Variable<String>(notes);
    map['branch_name'] = Variable<String>(branchName);
    map['branch_ll_order'] = Variable<String>(branchLlOrder);
    map['station_name'] = Variable<String>(stationName);
    map['station_ll_order'] = Variable<String>(stationLlOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['monitoring_enabled'] = Variable<bool>(monitoringEnabled);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    return map;
  }

  LinksCompanion toCompanion(bool nullToAbsent) {
    return LinksCompanion(
      id: Value(id),
      name: Value(name),
      ipAddress: Value(ipAddress),
      site: Value(site),
      type: Value(type),
      interval: Value(interval),
      notes: Value(notes),
      branchName: Value(branchName),
      branchLlOrder: Value(branchLlOrder),
      stationName: Value(stationName),
      stationLlOrder: Value(stationLlOrder),
      createdAt: Value(createdAt),
      monitoringEnabled: Value(monitoringEnabled),
      notificationsEnabled: Value(notificationsEnabled),
    );
  }

  factory Link.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Link(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      ipAddress: serializer.fromJson<String>(json['ipAddress']),
      site: serializer.fromJson<String>(json['site']),
      type: serializer.fromJson<String>(json['type']),
      interval: serializer.fromJson<int>(json['interval']),
      notes: serializer.fromJson<String>(json['notes']),
      branchName: serializer.fromJson<String>(json['branchName']),
      branchLlOrder: serializer.fromJson<String>(json['branchLlOrder']),
      stationName: serializer.fromJson<String>(json['stationName']),
      stationLlOrder: serializer.fromJson<String>(json['stationLlOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      monitoringEnabled: serializer.fromJson<bool>(json['monitoringEnabled']),
      notificationsEnabled: serializer.fromJson<bool>(
        json['notificationsEnabled'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'ipAddress': serializer.toJson<String>(ipAddress),
      'site': serializer.toJson<String>(site),
      'type': serializer.toJson<String>(type),
      'interval': serializer.toJson<int>(interval),
      'notes': serializer.toJson<String>(notes),
      'branchName': serializer.toJson<String>(branchName),
      'branchLlOrder': serializer.toJson<String>(branchLlOrder),
      'stationName': serializer.toJson<String>(stationName),
      'stationLlOrder': serializer.toJson<String>(stationLlOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'monitoringEnabled': serializer.toJson<bool>(monitoringEnabled),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
    };
  }

  Link copyWith({
    int? id,
    String? name,
    String? ipAddress,
    String? site,
    String? type,
    int? interval,
    String? notes,
    String? branchName,
    String? branchLlOrder,
    String? stationName,
    String? stationLlOrder,
    DateTime? createdAt,
    bool? monitoringEnabled,
    bool? notificationsEnabled,
  }) => Link(
    id: id ?? this.id,
    name: name ?? this.name,
    ipAddress: ipAddress ?? this.ipAddress,
    site: site ?? this.site,
    type: type ?? this.type,
    interval: interval ?? this.interval,
    notes: notes ?? this.notes,
    branchName: branchName ?? this.branchName,
    branchLlOrder: branchLlOrder ?? this.branchLlOrder,
    stationName: stationName ?? this.stationName,
    stationLlOrder: stationLlOrder ?? this.stationLlOrder,
    createdAt: createdAt ?? this.createdAt,
    monitoringEnabled: monitoringEnabled ?? this.monitoringEnabled,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
  );
  Link copyWithCompanion(LinksCompanion data) {
    return Link(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      ipAddress: data.ipAddress.present ? data.ipAddress.value : this.ipAddress,
      site: data.site.present ? data.site.value : this.site,
      type: data.type.present ? data.type.value : this.type,
      interval: data.interval.present ? data.interval.value : this.interval,
      notes: data.notes.present ? data.notes.value : this.notes,
      branchName: data.branchName.present
          ? data.branchName.value
          : this.branchName,
      branchLlOrder: data.branchLlOrder.present
          ? data.branchLlOrder.value
          : this.branchLlOrder,
      stationName: data.stationName.present
          ? data.stationName.value
          : this.stationName,
      stationLlOrder: data.stationLlOrder.present
          ? data.stationLlOrder.value
          : this.stationLlOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      monitoringEnabled: data.monitoringEnabled.present
          ? data.monitoringEnabled.value
          : this.monitoringEnabled,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Link(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('ipAddress: $ipAddress, ')
          ..write('site: $site, ')
          ..write('type: $type, ')
          ..write('interval: $interval, ')
          ..write('notes: $notes, ')
          ..write('branchName: $branchName, ')
          ..write('branchLlOrder: $branchLlOrder, ')
          ..write('stationName: $stationName, ')
          ..write('stationLlOrder: $stationLlOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('monitoringEnabled: $monitoringEnabled, ')
          ..write('notificationsEnabled: $notificationsEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    ipAddress,
    site,
    type,
    interval,
    notes,
    branchName,
    branchLlOrder,
    stationName,
    stationLlOrder,
    createdAt,
    monitoringEnabled,
    notificationsEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Link &&
          other.id == this.id &&
          other.name == this.name &&
          other.ipAddress == this.ipAddress &&
          other.site == this.site &&
          other.type == this.type &&
          other.interval == this.interval &&
          other.notes == this.notes &&
          other.branchName == this.branchName &&
          other.branchLlOrder == this.branchLlOrder &&
          other.stationName == this.stationName &&
          other.stationLlOrder == this.stationLlOrder &&
          other.createdAt == this.createdAt &&
          other.monitoringEnabled == this.monitoringEnabled &&
          other.notificationsEnabled == this.notificationsEnabled);
}

class LinksCompanion extends UpdateCompanion<Link> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> ipAddress;
  final Value<String> site;
  final Value<String> type;
  final Value<int> interval;
  final Value<String> notes;
  final Value<String> branchName;
  final Value<String> branchLlOrder;
  final Value<String> stationName;
  final Value<String> stationLlOrder;
  final Value<DateTime> createdAt;
  final Value<bool> monitoringEnabled;
  final Value<bool> notificationsEnabled;
  const LinksCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.ipAddress = const Value.absent(),
    this.site = const Value.absent(),
    this.type = const Value.absent(),
    this.interval = const Value.absent(),
    this.notes = const Value.absent(),
    this.branchName = const Value.absent(),
    this.branchLlOrder = const Value.absent(),
    this.stationName = const Value.absent(),
    this.stationLlOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.monitoringEnabled = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
  });
  LinksCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String ipAddress,
    required String site,
    required String type,
    required int interval,
    this.notes = const Value.absent(),
    this.branchName = const Value.absent(),
    this.branchLlOrder = const Value.absent(),
    this.stationName = const Value.absent(),
    this.stationLlOrder = const Value.absent(),
    required DateTime createdAt,
    this.monitoringEnabled = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
  }) : name = Value(name),
       ipAddress = Value(ipAddress),
       site = Value(site),
       type = Value(type),
       interval = Value(interval),
       createdAt = Value(createdAt);
  static Insertable<Link> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? ipAddress,
    Expression<String>? site,
    Expression<String>? type,
    Expression<int>? interval,
    Expression<String>? notes,
    Expression<String>? branchName,
    Expression<String>? branchLlOrder,
    Expression<String>? stationName,
    Expression<String>? stationLlOrder,
    Expression<DateTime>? createdAt,
    Expression<bool>? monitoringEnabled,
    Expression<bool>? notificationsEnabled,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (ipAddress != null) 'ip_address': ipAddress,
      if (site != null) 'site': site,
      if (type != null) 'type': type,
      if (interval != null) 'interval': interval,
      if (notes != null) 'notes': notes,
      if (branchName != null) 'branch_name': branchName,
      if (branchLlOrder != null) 'branch_ll_order': branchLlOrder,
      if (stationName != null) 'station_name': stationName,
      if (stationLlOrder != null) 'station_ll_order': stationLlOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (monitoringEnabled != null) 'monitoring_enabled': monitoringEnabled,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
    });
  }

  LinksCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? ipAddress,
    Value<String>? site,
    Value<String>? type,
    Value<int>? interval,
    Value<String>? notes,
    Value<String>? branchName,
    Value<String>? branchLlOrder,
    Value<String>? stationName,
    Value<String>? stationLlOrder,
    Value<DateTime>? createdAt,
    Value<bool>? monitoringEnabled,
    Value<bool>? notificationsEnabled,
  }) {
    return LinksCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      ipAddress: ipAddress ?? this.ipAddress,
      site: site ?? this.site,
      type: type ?? this.type,
      interval: interval ?? this.interval,
      notes: notes ?? this.notes,
      branchName: branchName ?? this.branchName,
      branchLlOrder: branchLlOrder ?? this.branchLlOrder,
      stationName: stationName ?? this.stationName,
      stationLlOrder: stationLlOrder ?? this.stationLlOrder,
      createdAt: createdAt ?? this.createdAt,
      monitoringEnabled: monitoringEnabled ?? this.monitoringEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (ipAddress.present) {
      map['ip_address'] = Variable<String>(ipAddress.value);
    }
    if (site.present) {
      map['site'] = Variable<String>(site.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (interval.present) {
      map['interval'] = Variable<int>(interval.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (branchName.present) {
      map['branch_name'] = Variable<String>(branchName.value);
    }
    if (branchLlOrder.present) {
      map['branch_ll_order'] = Variable<String>(branchLlOrder.value);
    }
    if (stationName.present) {
      map['station_name'] = Variable<String>(stationName.value);
    }
    if (stationLlOrder.present) {
      map['station_ll_order'] = Variable<String>(stationLlOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (monitoringEnabled.present) {
      map['monitoring_enabled'] = Variable<bool>(monitoringEnabled.value);
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LinksCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('ipAddress: $ipAddress, ')
          ..write('site: $site, ')
          ..write('type: $type, ')
          ..write('interval: $interval, ')
          ..write('notes: $notes, ')
          ..write('branchName: $branchName, ')
          ..write('branchLlOrder: $branchLlOrder, ')
          ..write('stationName: $stationName, ')
          ..write('stationLlOrder: $stationLlOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('monitoringEnabled: $monitoringEnabled, ')
          ..write('notificationsEnabled: $notificationsEnabled')
          ..write(')'))
        .toString();
  }
}

class $PingLogsTable extends PingLogs with TableInfo<$PingLogsTable, PingLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PingLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _linkIdMeta = const VerificationMeta('linkId');
  @override
  late final GeneratedColumn<int> linkId = GeneratedColumn<int>(
    'link_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES links (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _latencyMeta = const VerificationMeta(
    'latency',
  );
  @override
  late final GeneratedColumn<double> latency = GeneratedColumn<double>(
    'latency',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    linkId,
    latency,
    status,
    timestamp,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ping_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<PingLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('link_id')) {
      context.handle(
        _linkIdMeta,
        linkId.isAcceptableOrUnknown(data['link_id']!, _linkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_linkIdMeta);
    }
    if (data.containsKey('latency')) {
      context.handle(
        _latencyMeta,
        latency.isAcceptableOrUnknown(data['latency']!, _latencyMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PingLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PingLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      linkId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}link_id'],
      )!,
      latency: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latency'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
    );
  }

  @override
  $PingLogsTable createAlias(String alias) {
    return $PingLogsTable(attachedDatabase, alias);
  }
}

class PingLog extends DataClass implements Insertable<PingLog> {
  final int id;
  final int linkId;
  final double? latency;
  final String status;
  final DateTime timestamp;
  const PingLog({
    required this.id,
    required this.linkId,
    this.latency,
    required this.status,
    required this.timestamp,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['link_id'] = Variable<int>(linkId);
    if (!nullToAbsent || latency != null) {
      map['latency'] = Variable<double>(latency);
    }
    map['status'] = Variable<String>(status);
    map['timestamp'] = Variable<DateTime>(timestamp);
    return map;
  }

  PingLogsCompanion toCompanion(bool nullToAbsent) {
    return PingLogsCompanion(
      id: Value(id),
      linkId: Value(linkId),
      latency: latency == null && nullToAbsent
          ? const Value.absent()
          : Value(latency),
      status: Value(status),
      timestamp: Value(timestamp),
    );
  }

  factory PingLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PingLog(
      id: serializer.fromJson<int>(json['id']),
      linkId: serializer.fromJson<int>(json['linkId']),
      latency: serializer.fromJson<double?>(json['latency']),
      status: serializer.fromJson<String>(json['status']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'linkId': serializer.toJson<int>(linkId),
      'latency': serializer.toJson<double?>(latency),
      'status': serializer.toJson<String>(status),
      'timestamp': serializer.toJson<DateTime>(timestamp),
    };
  }

  PingLog copyWith({
    int? id,
    int? linkId,
    Value<double?> latency = const Value.absent(),
    String? status,
    DateTime? timestamp,
  }) => PingLog(
    id: id ?? this.id,
    linkId: linkId ?? this.linkId,
    latency: latency.present ? latency.value : this.latency,
    status: status ?? this.status,
    timestamp: timestamp ?? this.timestamp,
  );
  PingLog copyWithCompanion(PingLogsCompanion data) {
    return PingLog(
      id: data.id.present ? data.id.value : this.id,
      linkId: data.linkId.present ? data.linkId.value : this.linkId,
      latency: data.latency.present ? data.latency.value : this.latency,
      status: data.status.present ? data.status.value : this.status,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PingLog(')
          ..write('id: $id, ')
          ..write('linkId: $linkId, ')
          ..write('latency: $latency, ')
          ..write('status: $status, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, linkId, latency, status, timestamp);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PingLog &&
          other.id == this.id &&
          other.linkId == this.linkId &&
          other.latency == this.latency &&
          other.status == this.status &&
          other.timestamp == this.timestamp);
}

class PingLogsCompanion extends UpdateCompanion<PingLog> {
  final Value<int> id;
  final Value<int> linkId;
  final Value<double?> latency;
  final Value<String> status;
  final Value<DateTime> timestamp;
  const PingLogsCompanion({
    this.id = const Value.absent(),
    this.linkId = const Value.absent(),
    this.latency = const Value.absent(),
    this.status = const Value.absent(),
    this.timestamp = const Value.absent(),
  });
  PingLogsCompanion.insert({
    this.id = const Value.absent(),
    required int linkId,
    this.latency = const Value.absent(),
    required String status,
    required DateTime timestamp,
  }) : linkId = Value(linkId),
       status = Value(status),
       timestamp = Value(timestamp);
  static Insertable<PingLog> custom({
    Expression<int>? id,
    Expression<int>? linkId,
    Expression<double>? latency,
    Expression<String>? status,
    Expression<DateTime>? timestamp,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (linkId != null) 'link_id': linkId,
      if (latency != null) 'latency': latency,
      if (status != null) 'status': status,
      if (timestamp != null) 'timestamp': timestamp,
    });
  }

  PingLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? linkId,
    Value<double?>? latency,
    Value<String>? status,
    Value<DateTime>? timestamp,
  }) {
    return PingLogsCompanion(
      id: id ?? this.id,
      linkId: linkId ?? this.linkId,
      latency: latency ?? this.latency,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (linkId.present) {
      map['link_id'] = Variable<int>(linkId.value);
    }
    if (latency.present) {
      map['latency'] = Variable<double>(latency.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PingLogsCompanion(')
          ..write('id: $id, ')
          ..write('linkId: $linkId, ')
          ..write('latency: $latency, ')
          ..write('status: $status, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }
}

class $EventsTable extends Events with TableInfo<$EventsTable, Event> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _linkIdMeta = const VerificationMeta('linkId');
  @override
  late final GeneratedColumn<int> linkId = GeneratedColumn<int>(
    'link_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES links (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    linkId,
    eventType,
    message,
    timestamp,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(
    Insertable<Event> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('link_id')) {
      context.handle(
        _linkIdMeta,
        linkId.isAcceptableOrUnknown(data['link_id']!, _linkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_linkIdMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Event map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Event(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      linkId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}link_id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
    );
  }

  @override
  $EventsTable createAlias(String alias) {
    return $EventsTable(attachedDatabase, alias);
  }
}

class Event extends DataClass implements Insertable<Event> {
  final int id;
  final int linkId;
  final String eventType;
  final String message;
  final DateTime timestamp;
  const Event({
    required this.id,
    required this.linkId,
    required this.eventType,
    required this.message,
    required this.timestamp,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['link_id'] = Variable<int>(linkId);
    map['event_type'] = Variable<String>(eventType);
    map['message'] = Variable<String>(message);
    map['timestamp'] = Variable<DateTime>(timestamp);
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      id: Value(id),
      linkId: Value(linkId),
      eventType: Value(eventType),
      message: Value(message),
      timestamp: Value(timestamp),
    );
  }

  factory Event.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Event(
      id: serializer.fromJson<int>(json['id']),
      linkId: serializer.fromJson<int>(json['linkId']),
      eventType: serializer.fromJson<String>(json['eventType']),
      message: serializer.fromJson<String>(json['message']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'linkId': serializer.toJson<int>(linkId),
      'eventType': serializer.toJson<String>(eventType),
      'message': serializer.toJson<String>(message),
      'timestamp': serializer.toJson<DateTime>(timestamp),
    };
  }

  Event copyWith({
    int? id,
    int? linkId,
    String? eventType,
    String? message,
    DateTime? timestamp,
  }) => Event(
    id: id ?? this.id,
    linkId: linkId ?? this.linkId,
    eventType: eventType ?? this.eventType,
    message: message ?? this.message,
    timestamp: timestamp ?? this.timestamp,
  );
  Event copyWithCompanion(EventsCompanion data) {
    return Event(
      id: data.id.present ? data.id.value : this.id,
      linkId: data.linkId.present ? data.linkId.value : this.linkId,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      message: data.message.present ? data.message.value : this.message,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Event(')
          ..write('id: $id, ')
          ..write('linkId: $linkId, ')
          ..write('eventType: $eventType, ')
          ..write('message: $message, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, linkId, eventType, message, timestamp);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Event &&
          other.id == this.id &&
          other.linkId == this.linkId &&
          other.eventType == this.eventType &&
          other.message == this.message &&
          other.timestamp == this.timestamp);
}

class EventsCompanion extends UpdateCompanion<Event> {
  final Value<int> id;
  final Value<int> linkId;
  final Value<String> eventType;
  final Value<String> message;
  final Value<DateTime> timestamp;
  const EventsCompanion({
    this.id = const Value.absent(),
    this.linkId = const Value.absent(),
    this.eventType = const Value.absent(),
    this.message = const Value.absent(),
    this.timestamp = const Value.absent(),
  });
  EventsCompanion.insert({
    this.id = const Value.absent(),
    required int linkId,
    required String eventType,
    required String message,
    required DateTime timestamp,
  }) : linkId = Value(linkId),
       eventType = Value(eventType),
       message = Value(message),
       timestamp = Value(timestamp);
  static Insertable<Event> custom({
    Expression<int>? id,
    Expression<int>? linkId,
    Expression<String>? eventType,
    Expression<String>? message,
    Expression<DateTime>? timestamp,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (linkId != null) 'link_id': linkId,
      if (eventType != null) 'event_type': eventType,
      if (message != null) 'message': message,
      if (timestamp != null) 'timestamp': timestamp,
    });
  }

  EventsCompanion copyWith({
    Value<int>? id,
    Value<int>? linkId,
    Value<String>? eventType,
    Value<String>? message,
    Value<DateTime>? timestamp,
  }) {
    return EventsCompanion(
      id: id ?? this.id,
      linkId: linkId ?? this.linkId,
      eventType: eventType ?? this.eventType,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (linkId.present) {
      map['link_id'] = Variable<int>(linkId.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventsCompanion(')
          ..write('id: $id, ')
          ..write('linkId: $linkId, ')
          ..write('eventType: $eventType, ')
          ..write('message: $message, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }
}

class $OutagesTable extends Outages with TableInfo<$OutagesTable, Outage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutagesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _linkIdMeta = const VerificationMeta('linkId');
  @override
  late final GeneratedColumn<int> linkId = GeneratedColumn<int>(
    'link_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES links (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _downTimeMeta = const VerificationMeta(
    'downTime',
  );
  @override
  late final GeneratedColumn<DateTime> downTime = GeneratedColumn<DateTime>(
    'down_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _upTimeMeta = const VerificationMeta('upTime');
  @override
  late final GeneratedColumn<DateTime> upTime = GeneratedColumn<DateTime>(
    'up_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMeta = const VerificationMeta(
    'duration',
  );
  @override
  late final GeneratedColumn<int> duration = GeneratedColumn<int>(
    'duration',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    linkId,
    downTime,
    upTime,
    duration,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Outage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('link_id')) {
      context.handle(
        _linkIdMeta,
        linkId.isAcceptableOrUnknown(data['link_id']!, _linkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_linkIdMeta);
    }
    if (data.containsKey('down_time')) {
      context.handle(
        _downTimeMeta,
        downTime.isAcceptableOrUnknown(data['down_time']!, _downTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_downTimeMeta);
    }
    if (data.containsKey('up_time')) {
      context.handle(
        _upTimeMeta,
        upTime.isAcceptableOrUnknown(data['up_time']!, _upTimeMeta),
      );
    }
    if (data.containsKey('duration')) {
      context.handle(
        _durationMeta,
        duration.isAcceptableOrUnknown(data['duration']!, _durationMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Outage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Outage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      linkId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}link_id'],
      )!,
      downTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}down_time'],
      )!,
      upTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}up_time'],
      ),
      duration: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration'],
      ),
    );
  }

  @override
  $OutagesTable createAlias(String alias) {
    return $OutagesTable(attachedDatabase, alias);
  }
}

class Outage extends DataClass implements Insertable<Outage> {
  final int id;
  final int linkId;
  final DateTime downTime;
  final DateTime? upTime;
  final int? duration;
  const Outage({
    required this.id,
    required this.linkId,
    required this.downTime,
    this.upTime,
    this.duration,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['link_id'] = Variable<int>(linkId);
    map['down_time'] = Variable<DateTime>(downTime);
    if (!nullToAbsent || upTime != null) {
      map['up_time'] = Variable<DateTime>(upTime);
    }
    if (!nullToAbsent || duration != null) {
      map['duration'] = Variable<int>(duration);
    }
    return map;
  }

  OutagesCompanion toCompanion(bool nullToAbsent) {
    return OutagesCompanion(
      id: Value(id),
      linkId: Value(linkId),
      downTime: Value(downTime),
      upTime: upTime == null && nullToAbsent
          ? const Value.absent()
          : Value(upTime),
      duration: duration == null && nullToAbsent
          ? const Value.absent()
          : Value(duration),
    );
  }

  factory Outage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Outage(
      id: serializer.fromJson<int>(json['id']),
      linkId: serializer.fromJson<int>(json['linkId']),
      downTime: serializer.fromJson<DateTime>(json['downTime']),
      upTime: serializer.fromJson<DateTime?>(json['upTime']),
      duration: serializer.fromJson<int?>(json['duration']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'linkId': serializer.toJson<int>(linkId),
      'downTime': serializer.toJson<DateTime>(downTime),
      'upTime': serializer.toJson<DateTime?>(upTime),
      'duration': serializer.toJson<int?>(duration),
    };
  }

  Outage copyWith({
    int? id,
    int? linkId,
    DateTime? downTime,
    Value<DateTime?> upTime = const Value.absent(),
    Value<int?> duration = const Value.absent(),
  }) => Outage(
    id: id ?? this.id,
    linkId: linkId ?? this.linkId,
    downTime: downTime ?? this.downTime,
    upTime: upTime.present ? upTime.value : this.upTime,
    duration: duration.present ? duration.value : this.duration,
  );
  Outage copyWithCompanion(OutagesCompanion data) {
    return Outage(
      id: data.id.present ? data.id.value : this.id,
      linkId: data.linkId.present ? data.linkId.value : this.linkId,
      downTime: data.downTime.present ? data.downTime.value : this.downTime,
      upTime: data.upTime.present ? data.upTime.value : this.upTime,
      duration: data.duration.present ? data.duration.value : this.duration,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Outage(')
          ..write('id: $id, ')
          ..write('linkId: $linkId, ')
          ..write('downTime: $downTime, ')
          ..write('upTime: $upTime, ')
          ..write('duration: $duration')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, linkId, downTime, upTime, duration);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Outage &&
          other.id == this.id &&
          other.linkId == this.linkId &&
          other.downTime == this.downTime &&
          other.upTime == this.upTime &&
          other.duration == this.duration);
}

class OutagesCompanion extends UpdateCompanion<Outage> {
  final Value<int> id;
  final Value<int> linkId;
  final Value<DateTime> downTime;
  final Value<DateTime?> upTime;
  final Value<int?> duration;
  const OutagesCompanion({
    this.id = const Value.absent(),
    this.linkId = const Value.absent(),
    this.downTime = const Value.absent(),
    this.upTime = const Value.absent(),
    this.duration = const Value.absent(),
  });
  OutagesCompanion.insert({
    this.id = const Value.absent(),
    required int linkId,
    required DateTime downTime,
    this.upTime = const Value.absent(),
    this.duration = const Value.absent(),
  }) : linkId = Value(linkId),
       downTime = Value(downTime);
  static Insertable<Outage> custom({
    Expression<int>? id,
    Expression<int>? linkId,
    Expression<DateTime>? downTime,
    Expression<DateTime>? upTime,
    Expression<int>? duration,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (linkId != null) 'link_id': linkId,
      if (downTime != null) 'down_time': downTime,
      if (upTime != null) 'up_time': upTime,
      if (duration != null) 'duration': duration,
    });
  }

  OutagesCompanion copyWith({
    Value<int>? id,
    Value<int>? linkId,
    Value<DateTime>? downTime,
    Value<DateTime?>? upTime,
    Value<int?>? duration,
  }) {
    return OutagesCompanion(
      id: id ?? this.id,
      linkId: linkId ?? this.linkId,
      downTime: downTime ?? this.downTime,
      upTime: upTime ?? this.upTime,
      duration: duration ?? this.duration,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (linkId.present) {
      map['link_id'] = Variable<int>(linkId.value);
    }
    if (downTime.present) {
      map['down_time'] = Variable<DateTime>(downTime.value);
    }
    if (upTime.present) {
      map['up_time'] = Variable<DateTime>(upTime.value);
    }
    if (duration.present) {
      map['duration'] = Variable<int>(duration.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutagesCompanion(')
          ..write('id: $id, ')
          ..write('linkId: $linkId, ')
          ..write('downTime: $downTime, ')
          ..write('upTime: $upTime, ')
          ..write('duration: $duration')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LinksTable links = $LinksTable(this);
  late final $PingLogsTable pingLogs = $PingLogsTable(this);
  late final $EventsTable events = $EventsTable(this);
  late final $OutagesTable outages = $OutagesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    links,
    pingLogs,
    events,
    outages,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'links',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ping_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'links',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'links',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('outages', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$LinksTableCreateCompanionBuilder =
    LinksCompanion Function({
      Value<int> id,
      required String name,
      required String ipAddress,
      required String site,
      required String type,
      required int interval,
      Value<String> notes,
      Value<String> branchName,
      Value<String> branchLlOrder,
      Value<String> stationName,
      Value<String> stationLlOrder,
      required DateTime createdAt,
      Value<bool> monitoringEnabled,
      Value<bool> notificationsEnabled,
    });
typedef $$LinksTableUpdateCompanionBuilder =
    LinksCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> ipAddress,
      Value<String> site,
      Value<String> type,
      Value<int> interval,
      Value<String> notes,
      Value<String> branchName,
      Value<String> branchLlOrder,
      Value<String> stationName,
      Value<String> stationLlOrder,
      Value<DateTime> createdAt,
      Value<bool> monitoringEnabled,
      Value<bool> notificationsEnabled,
    });

final class $$LinksTableReferences
    extends BaseReferences<_$AppDatabase, $LinksTable, Link> {
  $$LinksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PingLogsTable, List<PingLog>> _pingLogsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.pingLogs,
    aliasName: $_aliasNameGenerator(db.links.id, db.pingLogs.linkId),
  );

  $$PingLogsTableProcessedTableManager get pingLogsRefs {
    final manager = $$PingLogsTableTableManager(
      $_db,
      $_db.pingLogs,
    ).filter((f) => f.linkId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_pingLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EventsTable, List<Event>> _eventsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.events,
    aliasName: $_aliasNameGenerator(db.links.id, db.events.linkId),
  );

  $$EventsTableProcessedTableManager get eventsRefs {
    final manager = $$EventsTableTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.linkId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OutagesTable, List<Outage>> _outagesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.outages,
    aliasName: $_aliasNameGenerator(db.links.id, db.outages.linkId),
  );

  $$OutagesTableProcessedTableManager get outagesRefs {
    final manager = $$OutagesTableTableManager(
      $_db,
      $_db.outages,
    ).filter((f) => f.linkId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_outagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LinksTableFilterComposer extends Composer<_$AppDatabase, $LinksTable> {
  $$LinksTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ipAddress => $composableBuilder(
    column: $table.ipAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get site => $composableBuilder(
    column: $table.site,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get interval => $composableBuilder(
    column: $table.interval,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchName => $composableBuilder(
    column: $table.branchName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchLlOrder => $composableBuilder(
    column: $table.branchLlOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stationName => $composableBuilder(
    column: $table.stationName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stationLlOrder => $composableBuilder(
    column: $table.stationLlOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get monitoringEnabled => $composableBuilder(
    column: $table.monitoringEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pingLogsRefs(
    Expression<bool> Function($$PingLogsTableFilterComposer f) f,
  ) {
    final $$PingLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pingLogs,
      getReferencedColumn: (t) => t.linkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PingLogsTableFilterComposer(
            $db: $db,
            $table: $db.pingLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventsRefs(
    Expression<bool> Function($$EventsTableFilterComposer f) f,
  ) {
    final $$EventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.linkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outagesRefs(
    Expression<bool> Function($$OutagesTableFilterComposer f) f,
  ) {
    final $$OutagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outages,
      getReferencedColumn: (t) => t.linkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutagesTableFilterComposer(
            $db: $db,
            $table: $db.outages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LinksTableOrderingComposer
    extends Composer<_$AppDatabase, $LinksTable> {
  $$LinksTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ipAddress => $composableBuilder(
    column: $table.ipAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get site => $composableBuilder(
    column: $table.site,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get interval => $composableBuilder(
    column: $table.interval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchName => $composableBuilder(
    column: $table.branchName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchLlOrder => $composableBuilder(
    column: $table.branchLlOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stationName => $composableBuilder(
    column: $table.stationName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stationLlOrder => $composableBuilder(
    column: $table.stationLlOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get monitoringEnabled => $composableBuilder(
    column: $table.monitoringEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $LinksTable> {
  $$LinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get ipAddress =>
      $composableBuilder(column: $table.ipAddress, builder: (column) => column);

  GeneratedColumn<String> get site =>
      $composableBuilder(column: $table.site, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get interval =>
      $composableBuilder(column: $table.interval, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get branchName => $composableBuilder(
    column: $table.branchName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get branchLlOrder => $composableBuilder(
    column: $table.branchLlOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stationName => $composableBuilder(
    column: $table.stationName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stationLlOrder => $composableBuilder(
    column: $table.stationLlOrder,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get monitoringEnabled => $composableBuilder(
    column: $table.monitoringEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => column,
  );

  Expression<T> pingLogsRefs<T extends Object>(
    Expression<T> Function($$PingLogsTableAnnotationComposer a) f,
  ) {
    final $$PingLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pingLogs,
      getReferencedColumn: (t) => t.linkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PingLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.pingLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventsRefs<T extends Object>(
    Expression<T> Function($$EventsTableAnnotationComposer a) f,
  ) {
    final $$EventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.linkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outagesRefs<T extends Object>(
    Expression<T> Function($$OutagesTableAnnotationComposer a) f,
  ) {
    final $$OutagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outages,
      getReferencedColumn: (t) => t.linkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutagesTableAnnotationComposer(
            $db: $db,
            $table: $db.outages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LinksTable,
          Link,
          $$LinksTableFilterComposer,
          $$LinksTableOrderingComposer,
          $$LinksTableAnnotationComposer,
          $$LinksTableCreateCompanionBuilder,
          $$LinksTableUpdateCompanionBuilder,
          (Link, $$LinksTableReferences),
          Link,
          PrefetchHooks Function({
            bool pingLogsRefs,
            bool eventsRefs,
            bool outagesRefs,
          })
        > {
  $$LinksTableTableManager(_$AppDatabase db, $LinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> ipAddress = const Value.absent(),
                Value<String> site = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> interval = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> branchName = const Value.absent(),
                Value<String> branchLlOrder = const Value.absent(),
                Value<String> stationName = const Value.absent(),
                Value<String> stationLlOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> monitoringEnabled = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
              }) => LinksCompanion(
                id: id,
                name: name,
                ipAddress: ipAddress,
                site: site,
                type: type,
                interval: interval,
                notes: notes,
                branchName: branchName,
                branchLlOrder: branchLlOrder,
                stationName: stationName,
                stationLlOrder: stationLlOrder,
                createdAt: createdAt,
                monitoringEnabled: monitoringEnabled,
                notificationsEnabled: notificationsEnabled,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String ipAddress,
                required String site,
                required String type,
                required int interval,
                Value<String> notes = const Value.absent(),
                Value<String> branchName = const Value.absent(),
                Value<String> branchLlOrder = const Value.absent(),
                Value<String> stationName = const Value.absent(),
                Value<String> stationLlOrder = const Value.absent(),
                required DateTime createdAt,
                Value<bool> monitoringEnabled = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
              }) => LinksCompanion.insert(
                id: id,
                name: name,
                ipAddress: ipAddress,
                site: site,
                type: type,
                interval: interval,
                notes: notes,
                branchName: branchName,
                branchLlOrder: branchLlOrder,
                stationName: stationName,
                stationLlOrder: stationLlOrder,
                createdAt: createdAt,
                monitoringEnabled: monitoringEnabled,
                notificationsEnabled: notificationsEnabled,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$LinksTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                pingLogsRefs = false,
                eventsRefs = false,
                outagesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (pingLogsRefs) db.pingLogs,
                    if (eventsRefs) db.events,
                    if (outagesRefs) db.outages,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (pingLogsRefs)
                        await $_getPrefetchedData<Link, $LinksTable, PingLog>(
                          currentTable: table,
                          referencedTable: $$LinksTableReferences
                              ._pingLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LinksTableReferences(
                                db,
                                table,
                                p0,
                              ).pingLogsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.linkId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (eventsRefs)
                        await $_getPrefetchedData<Link, $LinksTable, Event>(
                          currentTable: table,
                          referencedTable: $$LinksTableReferences
                              ._eventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LinksTableReferences(db, table, p0).eventsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.linkId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (outagesRefs)
                        await $_getPrefetchedData<Link, $LinksTable, Outage>(
                          currentTable: table,
                          referencedTable: $$LinksTableReferences
                              ._outagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LinksTableReferences(db, table, p0).outagesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.linkId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LinksTable,
      Link,
      $$LinksTableFilterComposer,
      $$LinksTableOrderingComposer,
      $$LinksTableAnnotationComposer,
      $$LinksTableCreateCompanionBuilder,
      $$LinksTableUpdateCompanionBuilder,
      (Link, $$LinksTableReferences),
      Link,
      PrefetchHooks Function({
        bool pingLogsRefs,
        bool eventsRefs,
        bool outagesRefs,
      })
    >;
typedef $$PingLogsTableCreateCompanionBuilder =
    PingLogsCompanion Function({
      Value<int> id,
      required int linkId,
      Value<double?> latency,
      required String status,
      required DateTime timestamp,
    });
typedef $$PingLogsTableUpdateCompanionBuilder =
    PingLogsCompanion Function({
      Value<int> id,
      Value<int> linkId,
      Value<double?> latency,
      Value<String> status,
      Value<DateTime> timestamp,
    });

final class $$PingLogsTableReferences
    extends BaseReferences<_$AppDatabase, $PingLogsTable, PingLog> {
  $$PingLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LinksTable _linkIdTable(_$AppDatabase db) => db.links.createAlias(
    $_aliasNameGenerator(db.pingLogs.linkId, db.links.id),
  );

  $$LinksTableProcessedTableManager get linkId {
    final $_column = $_itemColumn<int>('link_id')!;

    final manager = $$LinksTableTableManager(
      $_db,
      $_db.links,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_linkIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PingLogsTableFilterComposer
    extends Composer<_$AppDatabase, $PingLogsTable> {
  $$PingLogsTableFilterComposer({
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

  ColumnFilters<double> get latency => $composableBuilder(
    column: $table.latency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  $$LinksTableFilterComposer get linkId {
    final $$LinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkId,
      referencedTable: $db.links,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LinksTableFilterComposer(
            $db: $db,
            $table: $db.links,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PingLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $PingLogsTable> {
  $$PingLogsTableOrderingComposer({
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

  ColumnOrderings<double> get latency => $composableBuilder(
    column: $table.latency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  $$LinksTableOrderingComposer get linkId {
    final $$LinksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkId,
      referencedTable: $db.links,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LinksTableOrderingComposer(
            $db: $db,
            $table: $db.links,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PingLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PingLogsTable> {
  $$PingLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get latency =>
      $composableBuilder(column: $table.latency, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  $$LinksTableAnnotationComposer get linkId {
    final $$LinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkId,
      referencedTable: $db.links,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LinksTableAnnotationComposer(
            $db: $db,
            $table: $db.links,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PingLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PingLogsTable,
          PingLog,
          $$PingLogsTableFilterComposer,
          $$PingLogsTableOrderingComposer,
          $$PingLogsTableAnnotationComposer,
          $$PingLogsTableCreateCompanionBuilder,
          $$PingLogsTableUpdateCompanionBuilder,
          (PingLog, $$PingLogsTableReferences),
          PingLog,
          PrefetchHooks Function({bool linkId})
        > {
  $$PingLogsTableTableManager(_$AppDatabase db, $PingLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PingLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PingLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PingLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> linkId = const Value.absent(),
                Value<double?> latency = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
              }) => PingLogsCompanion(
                id: id,
                linkId: linkId,
                latency: latency,
                status: status,
                timestamp: timestamp,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int linkId,
                Value<double?> latency = const Value.absent(),
                required String status,
                required DateTime timestamp,
              }) => PingLogsCompanion.insert(
                id: id,
                linkId: linkId,
                latency: latency,
                status: status,
                timestamp: timestamp,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PingLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({linkId = false}) {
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
                    if (linkId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.linkId,
                                referencedTable: $$PingLogsTableReferences
                                    ._linkIdTable(db),
                                referencedColumn: $$PingLogsTableReferences
                                    ._linkIdTable(db)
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

typedef $$PingLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PingLogsTable,
      PingLog,
      $$PingLogsTableFilterComposer,
      $$PingLogsTableOrderingComposer,
      $$PingLogsTableAnnotationComposer,
      $$PingLogsTableCreateCompanionBuilder,
      $$PingLogsTableUpdateCompanionBuilder,
      (PingLog, $$PingLogsTableReferences),
      PingLog,
      PrefetchHooks Function({bool linkId})
    >;
typedef $$EventsTableCreateCompanionBuilder =
    EventsCompanion Function({
      Value<int> id,
      required int linkId,
      required String eventType,
      required String message,
      required DateTime timestamp,
    });
typedef $$EventsTableUpdateCompanionBuilder =
    EventsCompanion Function({
      Value<int> id,
      Value<int> linkId,
      Value<String> eventType,
      Value<String> message,
      Value<DateTime> timestamp,
    });

final class $$EventsTableReferences
    extends BaseReferences<_$AppDatabase, $EventsTable, Event> {
  $$EventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LinksTable _linkIdTable(_$AppDatabase db) =>
      db.links.createAlias($_aliasNameGenerator(db.events.linkId, db.links.id));

  $$LinksTableProcessedTableManager get linkId {
    final $_column = $_itemColumn<int>('link_id')!;

    final manager = $$LinksTableTableManager(
      $_db,
      $_db.links,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_linkIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EventsTableFilterComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableFilterComposer({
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

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  $$LinksTableFilterComposer get linkId {
    final $$LinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkId,
      referencedTable: $db.links,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LinksTableFilterComposer(
            $db: $db,
            $table: $db.links,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableOrderingComposer({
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

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  $$LinksTableOrderingComposer get linkId {
    final $$LinksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkId,
      referencedTable: $db.links,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LinksTableOrderingComposer(
            $db: $db,
            $table: $db.links,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  $$LinksTableAnnotationComposer get linkId {
    final $$LinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkId,
      referencedTable: $db.links,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LinksTableAnnotationComposer(
            $db: $db,
            $table: $db.links,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventsTable,
          Event,
          $$EventsTableFilterComposer,
          $$EventsTableOrderingComposer,
          $$EventsTableAnnotationComposer,
          $$EventsTableCreateCompanionBuilder,
          $$EventsTableUpdateCompanionBuilder,
          (Event, $$EventsTableReferences),
          Event,
          PrefetchHooks Function({bool linkId})
        > {
  $$EventsTableTableManager(_$AppDatabase db, $EventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> linkId = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
              }) => EventsCompanion(
                id: id,
                linkId: linkId,
                eventType: eventType,
                message: message,
                timestamp: timestamp,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int linkId,
                required String eventType,
                required String message,
                required DateTime timestamp,
              }) => EventsCompanion.insert(
                id: id,
                linkId: linkId,
                eventType: eventType,
                message: message,
                timestamp: timestamp,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$EventsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({linkId = false}) {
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
                    if (linkId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.linkId,
                                referencedTable: $$EventsTableReferences
                                    ._linkIdTable(db),
                                referencedColumn: $$EventsTableReferences
                                    ._linkIdTable(db)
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

typedef $$EventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventsTable,
      Event,
      $$EventsTableFilterComposer,
      $$EventsTableOrderingComposer,
      $$EventsTableAnnotationComposer,
      $$EventsTableCreateCompanionBuilder,
      $$EventsTableUpdateCompanionBuilder,
      (Event, $$EventsTableReferences),
      Event,
      PrefetchHooks Function({bool linkId})
    >;
typedef $$OutagesTableCreateCompanionBuilder =
    OutagesCompanion Function({
      Value<int> id,
      required int linkId,
      required DateTime downTime,
      Value<DateTime?> upTime,
      Value<int?> duration,
    });
typedef $$OutagesTableUpdateCompanionBuilder =
    OutagesCompanion Function({
      Value<int> id,
      Value<int> linkId,
      Value<DateTime> downTime,
      Value<DateTime?> upTime,
      Value<int?> duration,
    });

final class $$OutagesTableReferences
    extends BaseReferences<_$AppDatabase, $OutagesTable, Outage> {
  $$OutagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LinksTable _linkIdTable(_$AppDatabase db) => db.links.createAlias(
    $_aliasNameGenerator(db.outages.linkId, db.links.id),
  );

  $$LinksTableProcessedTableManager get linkId {
    final $_column = $_itemColumn<int>('link_id')!;

    final manager = $$LinksTableTableManager(
      $_db,
      $_db.links,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_linkIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OutagesTableFilterComposer
    extends Composer<_$AppDatabase, $OutagesTable> {
  $$OutagesTableFilterComposer({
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

  ColumnFilters<DateTime> get downTime => $composableBuilder(
    column: $table.downTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get upTime => $composableBuilder(
    column: $table.upTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnFilters(column),
  );

  $$LinksTableFilterComposer get linkId {
    final $$LinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkId,
      referencedTable: $db.links,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LinksTableFilterComposer(
            $db: $db,
            $table: $db.links,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutagesTableOrderingComposer
    extends Composer<_$AppDatabase, $OutagesTable> {
  $$OutagesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get downTime => $composableBuilder(
    column: $table.downTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get upTime => $composableBuilder(
    column: $table.upTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnOrderings(column),
  );

  $$LinksTableOrderingComposer get linkId {
    final $$LinksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkId,
      referencedTable: $db.links,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LinksTableOrderingComposer(
            $db: $db,
            $table: $db.links,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutagesTable> {
  $$OutagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get downTime =>
      $composableBuilder(column: $table.downTime, builder: (column) => column);

  GeneratedColumn<DateTime> get upTime =>
      $composableBuilder(column: $table.upTime, builder: (column) => column);

  GeneratedColumn<int> get duration =>
      $composableBuilder(column: $table.duration, builder: (column) => column);

  $$LinksTableAnnotationComposer get linkId {
    final $$LinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkId,
      referencedTable: $db.links,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LinksTableAnnotationComposer(
            $db: $db,
            $table: $db.links,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutagesTable,
          Outage,
          $$OutagesTableFilterComposer,
          $$OutagesTableOrderingComposer,
          $$OutagesTableAnnotationComposer,
          $$OutagesTableCreateCompanionBuilder,
          $$OutagesTableUpdateCompanionBuilder,
          (Outage, $$OutagesTableReferences),
          Outage,
          PrefetchHooks Function({bool linkId})
        > {
  $$OutagesTableTableManager(_$AppDatabase db, $OutagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> linkId = const Value.absent(),
                Value<DateTime> downTime = const Value.absent(),
                Value<DateTime?> upTime = const Value.absent(),
                Value<int?> duration = const Value.absent(),
              }) => OutagesCompanion(
                id: id,
                linkId: linkId,
                downTime: downTime,
                upTime: upTime,
                duration: duration,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int linkId,
                required DateTime downTime,
                Value<DateTime?> upTime = const Value.absent(),
                Value<int?> duration = const Value.absent(),
              }) => OutagesCompanion.insert(
                id: id,
                linkId: linkId,
                downTime: downTime,
                upTime: upTime,
                duration: duration,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$OutagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({linkId = false}) {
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
                    if (linkId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.linkId,
                                referencedTable: $$OutagesTableReferences
                                    ._linkIdTable(db),
                                referencedColumn: $$OutagesTableReferences
                                    ._linkIdTable(db)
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

typedef $$OutagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutagesTable,
      Outage,
      $$OutagesTableFilterComposer,
      $$OutagesTableOrderingComposer,
      $$OutagesTableAnnotationComposer,
      $$OutagesTableCreateCompanionBuilder,
      $$OutagesTableUpdateCompanionBuilder,
      (Outage, $$OutagesTableReferences),
      Outage,
      PrefetchHooks Function({bool linkId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LinksTableTableManager get links =>
      $$LinksTableTableManager(_db, _db.links);
  $$PingLogsTableTableManager get pingLogs =>
      $$PingLogsTableTableManager(_db, _db.pingLogs);
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db, _db.events);
  $$OutagesTableTableManager get outages =>
      $$OutagesTableTableManager(_db, _db.outages);
}
