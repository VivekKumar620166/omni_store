// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppSettingsEntriesTable extends AppSettingsEntries
    with TableInfo<$AppSettingsEntriesTable, AppSettingsEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _namespaceMeta =
      const VerificationMeta('namespace');
  @override
  late final GeneratedColumn<String> namespace = GeneratedColumn<String>(
      'namespace', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _storageKeyMeta =
      const VerificationMeta('storageKey');
  @override
  late final GeneratedColumn<String> storageKey = GeneratedColumn<String>(
      'storage_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueJsonMeta =
      const VerificationMeta('valueJson');
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
      'value_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueTypeMeta =
      const VerificationMeta('valueType');
  @override
  late final GeneratedColumn<String> valueType = GeneratedColumn<String>(
      'value_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _expiresAtMsMeta =
      const VerificationMeta('expiresAtMs');
  @override
  late final GeneratedColumn<int> expiresAtMs = GeneratedColumn<int>(
      'expires_at_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMsMeta =
      const VerificationMeta('updatedAtMs');
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
      'updated_at_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [namespace, storageKey, valueJson, valueType, expiresAtMs, updatedAtMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings_entries';
  @override
  VerificationContext validateIntegrity(Insertable<AppSettingsEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('namespace')) {
      context.handle(_namespaceMeta,
          namespace.isAcceptableOrUnknown(data['namespace']!, _namespaceMeta));
    } else if (isInserting) {
      context.missing(_namespaceMeta);
    }
    if (data.containsKey('storage_key')) {
      context.handle(
          _storageKeyMeta,
          storageKey.isAcceptableOrUnknown(
              data['storage_key']!, _storageKeyMeta));
    } else if (isInserting) {
      context.missing(_storageKeyMeta);
    }
    if (data.containsKey('value_json')) {
      context.handle(_valueJsonMeta,
          valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta));
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    if (data.containsKey('value_type')) {
      context.handle(_valueTypeMeta,
          valueType.isAcceptableOrUnknown(data['value_type']!, _valueTypeMeta));
    } else if (isInserting) {
      context.missing(_valueTypeMeta);
    }
    if (data.containsKey('expires_at_ms')) {
      context.handle(
          _expiresAtMsMeta,
          expiresAtMs.isAcceptableOrUnknown(
              data['expires_at_ms']!, _expiresAtMsMeta));
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
          _updatedAtMsMeta,
          updatedAtMs.isAcceptableOrUnknown(
              data['updated_at_ms']!, _updatedAtMsMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {namespace, storageKey};
  @override
  AppSettingsEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsEntry(
      namespace: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}namespace'])!,
      storageKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}storage_key'])!,
      valueJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value_json'])!,
      valueType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value_type'])!,
      expiresAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}expires_at_ms']),
      updatedAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at_ms'])!,
    );
  }

  @override
  $AppSettingsEntriesTable createAlias(String alias) {
    return $AppSettingsEntriesTable(attachedDatabase, alias);
  }
}

class AppSettingsEntry extends DataClass
    implements Insertable<AppSettingsEntry> {
  final String namespace;
  final String storageKey;
  final String valueJson;
  final String valueType;
  final int? expiresAtMs;
  final int updatedAtMs;
  const AppSettingsEntry(
      {required this.namespace,
      required this.storageKey,
      required this.valueJson,
      required this.valueType,
      this.expiresAtMs,
      required this.updatedAtMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['namespace'] = Variable<String>(namespace);
    map['storage_key'] = Variable<String>(storageKey);
    map['value_json'] = Variable<String>(valueJson);
    map['value_type'] = Variable<String>(valueType);
    if (!nullToAbsent || expiresAtMs != null) {
      map['expires_at_ms'] = Variable<int>(expiresAtMs);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  AppSettingsEntriesCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsEntriesCompanion(
      namespace: Value(namespace),
      storageKey: Value(storageKey),
      valueJson: Value(valueJson),
      valueType: Value(valueType),
      expiresAtMs: expiresAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAtMs),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory AppSettingsEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsEntry(
      namespace: serializer.fromJson<String>(json['namespace']),
      storageKey: serializer.fromJson<String>(json['storageKey']),
      valueJson: serializer.fromJson<String>(json['valueJson']),
      valueType: serializer.fromJson<String>(json['valueType']),
      expiresAtMs: serializer.fromJson<int?>(json['expiresAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'namespace': serializer.toJson<String>(namespace),
      'storageKey': serializer.toJson<String>(storageKey),
      'valueJson': serializer.toJson<String>(valueJson),
      'valueType': serializer.toJson<String>(valueType),
      'expiresAtMs': serializer.toJson<int?>(expiresAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  AppSettingsEntry copyWith(
          {String? namespace,
          String? storageKey,
          String? valueJson,
          String? valueType,
          Value<int?> expiresAtMs = const Value.absent(),
          int? updatedAtMs}) =>
      AppSettingsEntry(
        namespace: namespace ?? this.namespace,
        storageKey: storageKey ?? this.storageKey,
        valueJson: valueJson ?? this.valueJson,
        valueType: valueType ?? this.valueType,
        expiresAtMs: expiresAtMs.present ? expiresAtMs.value : this.expiresAtMs,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      );
  AppSettingsEntry copyWithCompanion(AppSettingsEntriesCompanion data) {
    return AppSettingsEntry(
      namespace: data.namespace.present ? data.namespace.value : this.namespace,
      storageKey:
          data.storageKey.present ? data.storageKey.value : this.storageKey,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
      valueType: data.valueType.present ? data.valueType.value : this.valueType,
      expiresAtMs:
          data.expiresAtMs.present ? data.expiresAtMs.value : this.expiresAtMs,
      updatedAtMs:
          data.updatedAtMs.present ? data.updatedAtMs.value : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsEntry(')
          ..write('namespace: $namespace, ')
          ..write('storageKey: $storageKey, ')
          ..write('valueJson: $valueJson, ')
          ..write('valueType: $valueType, ')
          ..write('expiresAtMs: $expiresAtMs, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      namespace, storageKey, valueJson, valueType, expiresAtMs, updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsEntry &&
          other.namespace == this.namespace &&
          other.storageKey == this.storageKey &&
          other.valueJson == this.valueJson &&
          other.valueType == this.valueType &&
          other.expiresAtMs == this.expiresAtMs &&
          other.updatedAtMs == this.updatedAtMs);
}

class AppSettingsEntriesCompanion extends UpdateCompanion<AppSettingsEntry> {
  final Value<String> namespace;
  final Value<String> storageKey;
  final Value<String> valueJson;
  final Value<String> valueType;
  final Value<int?> expiresAtMs;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const AppSettingsEntriesCompanion({
    this.namespace = const Value.absent(),
    this.storageKey = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.valueType = const Value.absent(),
    this.expiresAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsEntriesCompanion.insert({
    required String namespace,
    required String storageKey,
    required String valueJson,
    required String valueType,
    this.expiresAtMs = const Value.absent(),
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  })  : namespace = Value(namespace),
        storageKey = Value(storageKey),
        valueJson = Value(valueJson),
        valueType = Value(valueType),
        updatedAtMs = Value(updatedAtMs);
  static Insertable<AppSettingsEntry> custom({
    Expression<String>? namespace,
    Expression<String>? storageKey,
    Expression<String>? valueJson,
    Expression<String>? valueType,
    Expression<int>? expiresAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (namespace != null) 'namespace': namespace,
      if (storageKey != null) 'storage_key': storageKey,
      if (valueJson != null) 'value_json': valueJson,
      if (valueType != null) 'value_type': valueType,
      if (expiresAtMs != null) 'expires_at_ms': expiresAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsEntriesCompanion copyWith(
      {Value<String>? namespace,
      Value<String>? storageKey,
      Value<String>? valueJson,
      Value<String>? valueType,
      Value<int?>? expiresAtMs,
      Value<int>? updatedAtMs,
      Value<int>? rowid}) {
    return AppSettingsEntriesCompanion(
      namespace: namespace ?? this.namespace,
      storageKey: storageKey ?? this.storageKey,
      valueJson: valueJson ?? this.valueJson,
      valueType: valueType ?? this.valueType,
      expiresAtMs: expiresAtMs ?? this.expiresAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (namespace.present) {
      map['namespace'] = Variable<String>(namespace.value);
    }
    if (storageKey.present) {
      map['storage_key'] = Variable<String>(storageKey.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (valueType.present) {
      map['value_type'] = Variable<String>(valueType.value);
    }
    if (expiresAtMs.present) {
      map['expires_at_ms'] = Variable<int>(expiresAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsEntriesCompanion(')
          ..write('namespace: $namespace, ')
          ..write('storageKey: $storageKey, ')
          ..write('valueJson: $valueJson, ')
          ..write('valueType: $valueType, ')
          ..write('expiresAtMs: $expiresAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingOutboxEntriesTable extends PendingOutboxEntries
    with TableInfo<$PendingOutboxEntriesTable, PendingOutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingOutboxEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _operationMeta =
      const VerificationMeta('operation');
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
      'operation', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _priorityMeta =
      const VerificationMeta('priority');
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
      'priority', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _payloadVersionMeta =
      const VerificationMeta('payloadVersion');
  @override
  late final GeneratedColumn<int> payloadVersion = GeneratedColumn<int>(
      'payload_version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _localFilePathsJsonMeta =
      const VerificationMeta('localFilePathsJson');
  @override
  late final GeneratedColumn<String> localFilePathsJson =
      GeneratedColumn<String>('local_file_paths_json', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('[]'));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(OutboxStatus.pending));
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMsMeta =
      const VerificationMeta('createdAtMs');
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
      'created_at_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMsMeta =
      const VerificationMeta('updatedAtMs');
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
      'updated_at_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        entityType,
        operation,
        priority,
        payloadVersion,
        payloadJson,
        localFilePathsJson,
        status,
        retryCount,
        lastError,
        createdAtMs,
        updatedAtMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_outbox_entries';
  @override
  VerificationContext validateIntegrity(Insertable<PendingOutboxEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(_operationMeta,
          operation.isAcceptableOrUnknown(data['operation']!, _operationMeta));
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(_priorityMeta,
          priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta));
    }
    if (data.containsKey('payload_version')) {
      context.handle(
          _payloadVersionMeta,
          payloadVersion.isAcceptableOrUnknown(
              data['payload_version']!, _payloadVersionMeta));
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('local_file_paths_json')) {
      context.handle(
          _localFilePathsJsonMeta,
          localFilePathsJson.isAcceptableOrUnknown(
              data['local_file_paths_json']!, _localFilePathsJsonMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
          _createdAtMsMeta,
          createdAtMs.isAcceptableOrUnknown(
              data['created_at_ms']!, _createdAtMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
          _updatedAtMsMeta,
          updatedAtMs.isAcceptableOrUnknown(
              data['updated_at_ms']!, _updatedAtMsMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingOutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingOutboxEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      operation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation'])!,
      priority: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}priority'])!,
      payloadVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}payload_version'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      localFilePathsJson: attachedDatabase.typeMapping.read(DriftSqlType.string,
          data['${effectivePrefix}local_file_paths_json'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      createdAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at_ms'])!,
      updatedAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at_ms'])!,
    );
  }

  @override
  $PendingOutboxEntriesTable createAlias(String alias) {
    return $PendingOutboxEntriesTable(attachedDatabase, alias);
  }
}

class PendingOutboxEntry extends DataClass
    implements Insertable<PendingOutboxEntry> {
  /// Client-generated RFC 4122 UUID v4 used as `X-Idempotency-Key`.
  final String id;
  final String userId;
  final String entityType;
  final String operation;
  final int priority;
  final int payloadVersion;
  final String payloadJson;
  final String localFilePathsJson;
  final String status;
  final int retryCount;
  final String? lastError;
  final int createdAtMs;
  final int updatedAtMs;
  const PendingOutboxEntry(
      {required this.id,
      required this.userId,
      required this.entityType,
      required this.operation,
      required this.priority,
      required this.payloadVersion,
      required this.payloadJson,
      required this.localFilePathsJson,
      required this.status,
      required this.retryCount,
      this.lastError,
      required this.createdAtMs,
      required this.updatedAtMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['entity_type'] = Variable<String>(entityType);
    map['operation'] = Variable<String>(operation);
    map['priority'] = Variable<int>(priority);
    map['payload_version'] = Variable<int>(payloadVersion);
    map['payload_json'] = Variable<String>(payloadJson);
    map['local_file_paths_json'] = Variable<String>(localFilePathsJson);
    map['status'] = Variable<String>(status);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  PendingOutboxEntriesCompanion toCompanion(bool nullToAbsent) {
    return PendingOutboxEntriesCompanion(
      id: Value(id),
      userId: Value(userId),
      entityType: Value(entityType),
      operation: Value(operation),
      priority: Value(priority),
      payloadVersion: Value(payloadVersion),
      payloadJson: Value(payloadJson),
      localFilePathsJson: Value(localFilePathsJson),
      status: Value(status),
      retryCount: Value(retryCount),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory PendingOutboxEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingOutboxEntry(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      operation: serializer.fromJson<String>(json['operation']),
      priority: serializer.fromJson<int>(json['priority']),
      payloadVersion: serializer.fromJson<int>(json['payloadVersion']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      localFilePathsJson:
          serializer.fromJson<String>(json['localFilePathsJson']),
      status: serializer.fromJson<String>(json['status']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'entityType': serializer.toJson<String>(entityType),
      'operation': serializer.toJson<String>(operation),
      'priority': serializer.toJson<int>(priority),
      'payloadVersion': serializer.toJson<int>(payloadVersion),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'localFilePathsJson': serializer.toJson<String>(localFilePathsJson),
      'status': serializer.toJson<String>(status),
      'retryCount': serializer.toJson<int>(retryCount),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  PendingOutboxEntry copyWith(
          {String? id,
          String? userId,
          String? entityType,
          String? operation,
          int? priority,
          int? payloadVersion,
          String? payloadJson,
          String? localFilePathsJson,
          String? status,
          int? retryCount,
          Value<String?> lastError = const Value.absent(),
          int? createdAtMs,
          int? updatedAtMs}) =>
      PendingOutboxEntry(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        entityType: entityType ?? this.entityType,
        operation: operation ?? this.operation,
        priority: priority ?? this.priority,
        payloadVersion: payloadVersion ?? this.payloadVersion,
        payloadJson: payloadJson ?? this.payloadJson,
        localFilePathsJson: localFilePathsJson ?? this.localFilePathsJson,
        status: status ?? this.status,
        retryCount: retryCount ?? this.retryCount,
        lastError: lastError.present ? lastError.value : this.lastError,
        createdAtMs: createdAtMs ?? this.createdAtMs,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      );
  PendingOutboxEntry copyWithCompanion(PendingOutboxEntriesCompanion data) {
    return PendingOutboxEntry(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      operation: data.operation.present ? data.operation.value : this.operation,
      priority: data.priority.present ? data.priority.value : this.priority,
      payloadVersion: data.payloadVersion.present
          ? data.payloadVersion.value
          : this.payloadVersion,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      localFilePathsJson: data.localFilePathsJson.present
          ? data.localFilePathsJson.value
          : this.localFilePathsJson,
      status: data.status.present ? data.status.value : this.status,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAtMs:
          data.createdAtMs.present ? data.createdAtMs.value : this.createdAtMs,
      updatedAtMs:
          data.updatedAtMs.present ? data.updatedAtMs.value : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingOutboxEntry(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('entityType: $entityType, ')
          ..write('operation: $operation, ')
          ..write('priority: $priority, ')
          ..write('payloadVersion: $payloadVersion, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('localFilePathsJson: $localFilePathsJson, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      userId,
      entityType,
      operation,
      priority,
      payloadVersion,
      payloadJson,
      localFilePathsJson,
      status,
      retryCount,
      lastError,
      createdAtMs,
      updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingOutboxEntry &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.entityType == this.entityType &&
          other.operation == this.operation &&
          other.priority == this.priority &&
          other.payloadVersion == this.payloadVersion &&
          other.payloadJson == this.payloadJson &&
          other.localFilePathsJson == this.localFilePathsJson &&
          other.status == this.status &&
          other.retryCount == this.retryCount &&
          other.lastError == this.lastError &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs);
}

class PendingOutboxEntriesCompanion
    extends UpdateCompanion<PendingOutboxEntry> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> entityType;
  final Value<String> operation;
  final Value<int> priority;
  final Value<int> payloadVersion;
  final Value<String> payloadJson;
  final Value<String> localFilePathsJson;
  final Value<String> status;
  final Value<int> retryCount;
  final Value<String?> lastError;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const PendingOutboxEntriesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.operation = const Value.absent(),
    this.priority = const Value.absent(),
    this.payloadVersion = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.localFilePathsJson = const Value.absent(),
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingOutboxEntriesCompanion.insert({
    required String id,
    required String userId,
    required String entityType,
    required String operation,
    this.priority = const Value.absent(),
    this.payloadVersion = const Value.absent(),
    required String payloadJson,
    this.localFilePathsJson = const Value.absent(),
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    required int createdAtMs,
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        entityType = Value(entityType),
        operation = Value(operation),
        payloadJson = Value(payloadJson),
        createdAtMs = Value(createdAtMs),
        updatedAtMs = Value(updatedAtMs);
  static Insertable<PendingOutboxEntry> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? entityType,
    Expression<String>? operation,
    Expression<int>? priority,
    Expression<int>? payloadVersion,
    Expression<String>? payloadJson,
    Expression<String>? localFilePathsJson,
    Expression<String>? status,
    Expression<int>? retryCount,
    Expression<String>? lastError,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (entityType != null) 'entity_type': entityType,
      if (operation != null) 'operation': operation,
      if (priority != null) 'priority': priority,
      if (payloadVersion != null) 'payload_version': payloadVersion,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (localFilePathsJson != null)
        'local_file_paths_json': localFilePathsJson,
      if (status != null) 'status': status,
      if (retryCount != null) 'retry_count': retryCount,
      if (lastError != null) 'last_error': lastError,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingOutboxEntriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? entityType,
      Value<String>? operation,
      Value<int>? priority,
      Value<int>? payloadVersion,
      Value<String>? payloadJson,
      Value<String>? localFilePathsJson,
      Value<String>? status,
      Value<int>? retryCount,
      Value<String?>? lastError,
      Value<int>? createdAtMs,
      Value<int>? updatedAtMs,
      Value<int>? rowid}) {
    return PendingOutboxEntriesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      entityType: entityType ?? this.entityType,
      operation: operation ?? this.operation,
      priority: priority ?? this.priority,
      payloadVersion: payloadVersion ?? this.payloadVersion,
      payloadJson: payloadJson ?? this.payloadJson,
      localFilePathsJson: localFilePathsJson ?? this.localFilePathsJson,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (payloadVersion.present) {
      map['payload_version'] = Variable<int>(payloadVersion.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (localFilePathsJson.present) {
      map['local_file_paths_json'] = Variable<String>(localFilePathsJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingOutboxEntriesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('entityType: $entityType, ')
          ..write('operation: $operation, ')
          ..write('priority: $priority, ')
          ..write('payloadVersion: $payloadVersion, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('localFilePathsJson: $localFilePathsJson, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MediaCacheEntriesTable extends MediaCacheEntries
    with TableInfo<$MediaCacheEntriesTable, MediaCacheEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaCacheEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta =
      const VerificationMeta('cacheKey');
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
      'cache_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _localPathMeta =
      const VerificationMeta('localPath');
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
      'local_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _mimeTypeMeta =
      const VerificationMeta('mimeType');
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
      'mime_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sizeBytesMeta =
      const VerificationMeta('sizeBytes');
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
      'size_bytes', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _isPinnedMeta =
      const VerificationMeta('isPinned');
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
      'is_pinned', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_pinned" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _lastAccessedAtMsMeta =
      const VerificationMeta('lastAccessedAtMs');
  @override
  late final GeneratedColumn<int> lastAccessedAtMs = GeneratedColumn<int>(
      'last_accessed_at_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMsMeta =
      const VerificationMeta('createdAtMs');
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
      'created_at_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        cacheKey,
        localPath,
        mimeType,
        sizeBytes,
        isPinned,
        lastAccessedAtMs,
        createdAtMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_cache_entries';
  @override
  VerificationContext validateIntegrity(Insertable<MediaCacheEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(_cacheKeyMeta,
          cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta));
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(_localPathMeta,
          localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta));
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(_mimeTypeMeta,
          mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta));
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(_sizeBytesMeta,
          sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta));
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('is_pinned')) {
      context.handle(_isPinnedMeta,
          isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta));
    }
    if (data.containsKey('last_accessed_at_ms')) {
      context.handle(
          _lastAccessedAtMsMeta,
          lastAccessedAtMs.isAcceptableOrUnknown(
              data['last_accessed_at_ms']!, _lastAccessedAtMsMeta));
    } else if (isInserting) {
      context.missing(_lastAccessedAtMsMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
          _createdAtMsMeta,
          createdAtMs.isAcceptableOrUnknown(
              data['created_at_ms']!, _createdAtMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  MediaCacheEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaCacheEntry(
      cacheKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cache_key'])!,
      localPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}local_path'])!,
      mimeType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mime_type'])!,
      sizeBytes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}size_bytes'])!,
      isPinned: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_pinned'])!,
      lastAccessedAtMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}last_accessed_at_ms'])!,
      createdAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at_ms'])!,
    );
  }

  @override
  $MediaCacheEntriesTable createAlias(String alias) {
    return $MediaCacheEntriesTable(attachedDatabase, alias);
  }
}

class MediaCacheEntry extends DataClass implements Insertable<MediaCacheEntry> {
  final String cacheKey;
  final String localPath;
  final String mimeType;
  final int sizeBytes;
  final bool isPinned;
  final int lastAccessedAtMs;
  final int createdAtMs;
  const MediaCacheEntry(
      {required this.cacheKey,
      required this.localPath,
      required this.mimeType,
      required this.sizeBytes,
      required this.isPinned,
      required this.lastAccessedAtMs,
      required this.createdAtMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    map['local_path'] = Variable<String>(localPath);
    map['mime_type'] = Variable<String>(mimeType);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['is_pinned'] = Variable<bool>(isPinned);
    map['last_accessed_at_ms'] = Variable<int>(lastAccessedAtMs);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    return map;
  }

  MediaCacheEntriesCompanion toCompanion(bool nullToAbsent) {
    return MediaCacheEntriesCompanion(
      cacheKey: Value(cacheKey),
      localPath: Value(localPath),
      mimeType: Value(mimeType),
      sizeBytes: Value(sizeBytes),
      isPinned: Value(isPinned),
      lastAccessedAtMs: Value(lastAccessedAtMs),
      createdAtMs: Value(createdAtMs),
    );
  }

  factory MediaCacheEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaCacheEntry(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      localPath: serializer.fromJson<String>(json['localPath']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      lastAccessedAtMs: serializer.fromJson<int>(json['lastAccessedAtMs']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'localPath': serializer.toJson<String>(localPath),
      'mimeType': serializer.toJson<String>(mimeType),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'isPinned': serializer.toJson<bool>(isPinned),
      'lastAccessedAtMs': serializer.toJson<int>(lastAccessedAtMs),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
    };
  }

  MediaCacheEntry copyWith(
          {String? cacheKey,
          String? localPath,
          String? mimeType,
          int? sizeBytes,
          bool? isPinned,
          int? lastAccessedAtMs,
          int? createdAtMs}) =>
      MediaCacheEntry(
        cacheKey: cacheKey ?? this.cacheKey,
        localPath: localPath ?? this.localPath,
        mimeType: mimeType ?? this.mimeType,
        sizeBytes: sizeBytes ?? this.sizeBytes,
        isPinned: isPinned ?? this.isPinned,
        lastAccessedAtMs: lastAccessedAtMs ?? this.lastAccessedAtMs,
        createdAtMs: createdAtMs ?? this.createdAtMs,
      );
  MediaCacheEntry copyWithCompanion(MediaCacheEntriesCompanion data) {
    return MediaCacheEntry(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      lastAccessedAtMs: data.lastAccessedAtMs.present
          ? data.lastAccessedAtMs.value
          : this.lastAccessedAtMs,
      createdAtMs:
          data.createdAtMs.present ? data.createdAtMs.value : this.createdAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaCacheEntry(')
          ..write('cacheKey: $cacheKey, ')
          ..write('localPath: $localPath, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('isPinned: $isPinned, ')
          ..write('lastAccessedAtMs: $lastAccessedAtMs, ')
          ..write('createdAtMs: $createdAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cacheKey, localPath, mimeType, sizeBytes,
      isPinned, lastAccessedAtMs, createdAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaCacheEntry &&
          other.cacheKey == this.cacheKey &&
          other.localPath == this.localPath &&
          other.mimeType == this.mimeType &&
          other.sizeBytes == this.sizeBytes &&
          other.isPinned == this.isPinned &&
          other.lastAccessedAtMs == this.lastAccessedAtMs &&
          other.createdAtMs == this.createdAtMs);
}

class MediaCacheEntriesCompanion extends UpdateCompanion<MediaCacheEntry> {
  final Value<String> cacheKey;
  final Value<String> localPath;
  final Value<String> mimeType;
  final Value<int> sizeBytes;
  final Value<bool> isPinned;
  final Value<int> lastAccessedAtMs;
  final Value<int> createdAtMs;
  final Value<int> rowid;
  const MediaCacheEntriesCompanion({
    this.cacheKey = const Value.absent(),
    this.localPath = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.lastAccessedAtMs = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaCacheEntriesCompanion.insert({
    required String cacheKey,
    required String localPath,
    required String mimeType,
    required int sizeBytes,
    this.isPinned = const Value.absent(),
    required int lastAccessedAtMs,
    required int createdAtMs,
    this.rowid = const Value.absent(),
  })  : cacheKey = Value(cacheKey),
        localPath = Value(localPath),
        mimeType = Value(mimeType),
        sizeBytes = Value(sizeBytes),
        lastAccessedAtMs = Value(lastAccessedAtMs),
        createdAtMs = Value(createdAtMs);
  static Insertable<MediaCacheEntry> custom({
    Expression<String>? cacheKey,
    Expression<String>? localPath,
    Expression<String>? mimeType,
    Expression<int>? sizeBytes,
    Expression<bool>? isPinned,
    Expression<int>? lastAccessedAtMs,
    Expression<int>? createdAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (localPath != null) 'local_path': localPath,
      if (mimeType != null) 'mime_type': mimeType,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (isPinned != null) 'is_pinned': isPinned,
      if (lastAccessedAtMs != null) 'last_accessed_at_ms': lastAccessedAtMs,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaCacheEntriesCompanion copyWith(
      {Value<String>? cacheKey,
      Value<String>? localPath,
      Value<String>? mimeType,
      Value<int>? sizeBytes,
      Value<bool>? isPinned,
      Value<int>? lastAccessedAtMs,
      Value<int>? createdAtMs,
      Value<int>? rowid}) {
    return MediaCacheEntriesCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      localPath: localPath ?? this.localPath,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      isPinned: isPinned ?? this.isPinned,
      lastAccessedAtMs: lastAccessedAtMs ?? this.lastAccessedAtMs,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (lastAccessedAtMs.present) {
      map['last_accessed_at_ms'] = Variable<int>(lastAccessedAtMs.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaCacheEntriesCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('localPath: $localPath, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('isPinned: $isPinned, ')
          ..write('lastAccessedAtMs: $lastAccessedAtMs, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncCatalogEntriesTable extends SyncCatalogEntries
    with TableInfo<$SyncCatalogEntriesTable, SyncCatalogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncCatalogEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _subtitleMeta =
      const VerificationMeta('subtitle');
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
      'subtitle', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _divisionMeta =
      const VerificationMeta('division');
  @override
  late final GeneratedColumn<String> division = GeneratedColumn<String>(
      'division', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
      'price', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _stockQtyMeta =
      const VerificationMeta('stockQty');
  @override
  late final GeneratedColumn<int> stockQty = GeneratedColumn<int>(
      'stock_qty', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _expiryEpochMsMeta =
      const VerificationMeta('expiryEpochMs');
  @override
  late final GeneratedColumn<int> expiryEpochMs = GeneratedColumn<int>(
      'expiry_epoch_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _checksumMeta =
      const VerificationMeta('checksum');
  @override
  late final GeneratedColumn<String> checksum = GeneratedColumn<String>(
      'checksum', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncBatchIdMeta =
      const VerificationMeta('syncBatchId');
  @override
  late final GeneratedColumn<String> syncBatchId = GeneratedColumn<String>(
      'sync_batch_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMsMeta =
      const VerificationMeta('updatedAtMs');
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
      'updated_at_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _isSyncedMeta =
      const VerificationMeta('isSynced');
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
      'is_synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_synced" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        entityType,
        id,
        userId,
        title,
        subtitle,
        division,
        category,
        price,
        stockQty,
        expiryEpochMs,
        payloadJson,
        checksum,
        syncBatchId,
        updatedAtMs,
        isSynced,
        isDeleted
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_catalog_entries';
  @override
  VerificationContext validateIntegrity(Insertable<SyncCatalogEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subtitle')) {
      context.handle(_subtitleMeta,
          subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta));
    }
    if (data.containsKey('division')) {
      context.handle(_divisionMeta,
          division.isAcceptableOrUnknown(data['division']!, _divisionMeta));
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    }
    if (data.containsKey('price')) {
      context.handle(
          _priceMeta, price.isAcceptableOrUnknown(data['price']!, _priceMeta));
    }
    if (data.containsKey('stock_qty')) {
      context.handle(_stockQtyMeta,
          stockQty.isAcceptableOrUnknown(data['stock_qty']!, _stockQtyMeta));
    }
    if (data.containsKey('expiry_epoch_ms')) {
      context.handle(
          _expiryEpochMsMeta,
          expiryEpochMs.isAcceptableOrUnknown(
              data['expiry_epoch_ms']!, _expiryEpochMsMeta));
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('checksum')) {
      context.handle(_checksumMeta,
          checksum.isAcceptableOrUnknown(data['checksum']!, _checksumMeta));
    } else if (isInserting) {
      context.missing(_checksumMeta);
    }
    if (data.containsKey('sync_batch_id')) {
      context.handle(
          _syncBatchIdMeta,
          syncBatchId.isAcceptableOrUnknown(
              data['sync_batch_id']!, _syncBatchIdMeta));
    } else if (isInserting) {
      context.missing(_syncBatchIdMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
          _updatedAtMsMeta,
          updatedAtMs.isAcceptableOrUnknown(
              data['updated_at_ms']!, _updatedAtMsMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('is_synced')) {
      context.handle(_isSyncedMeta,
          isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entityType, id};
  @override
  SyncCatalogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncCatalogEntry(
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      subtitle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subtitle'])!,
      division: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}division'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      price: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}price']),
      stockQty: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}stock_qty']),
      expiryEpochMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}expiry_epoch_ms']),
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      checksum: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}checksum'])!,
      syncBatchId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_batch_id'])!,
      updatedAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at_ms'])!,
      isSynced: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_synced'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
    );
  }

  @override
  $SyncCatalogEntriesTable createAlias(String alias) {
    return $SyncCatalogEntriesTable(attachedDatabase, alias);
  }
}

class SyncCatalogEntry extends DataClass
    implements Insertable<SyncCatalogEntry> {
  final String entityType;
  final String id;
  final String userId;
  final String title;
  final String subtitle;
  final String division;
  final String category;
  final double? price;
  final int? stockQty;
  final int? expiryEpochMs;
  final String payloadJson;
  final String checksum;
  final String syncBatchId;
  final int updatedAtMs;
  final bool isSynced;
  final bool isDeleted;
  const SyncCatalogEntry(
      {required this.entityType,
      required this.id,
      required this.userId,
      required this.title,
      required this.subtitle,
      required this.division,
      required this.category,
      this.price,
      this.stockQty,
      this.expiryEpochMs,
      required this.payloadJson,
      required this.checksum,
      required this.syncBatchId,
      required this.updatedAtMs,
      required this.isSynced,
      required this.isDeleted});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entity_type'] = Variable<String>(entityType);
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['title'] = Variable<String>(title);
    map['subtitle'] = Variable<String>(subtitle);
    map['division'] = Variable<String>(division);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || price != null) {
      map['price'] = Variable<double>(price);
    }
    if (!nullToAbsent || stockQty != null) {
      map['stock_qty'] = Variable<int>(stockQty);
    }
    if (!nullToAbsent || expiryEpochMs != null) {
      map['expiry_epoch_ms'] = Variable<int>(expiryEpochMs);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    map['checksum'] = Variable<String>(checksum);
    map['sync_batch_id'] = Variable<String>(syncBatchId);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    map['is_synced'] = Variable<bool>(isSynced);
    map['is_deleted'] = Variable<bool>(isDeleted);
    return map;
  }

  SyncCatalogEntriesCompanion toCompanion(bool nullToAbsent) {
    return SyncCatalogEntriesCompanion(
      entityType: Value(entityType),
      id: Value(id),
      userId: Value(userId),
      title: Value(title),
      subtitle: Value(subtitle),
      division: Value(division),
      category: Value(category),
      price:
          price == null && nullToAbsent ? const Value.absent() : Value(price),
      stockQty: stockQty == null && nullToAbsent
          ? const Value.absent()
          : Value(stockQty),
      expiryEpochMs: expiryEpochMs == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryEpochMs),
      payloadJson: Value(payloadJson),
      checksum: Value(checksum),
      syncBatchId: Value(syncBatchId),
      updatedAtMs: Value(updatedAtMs),
      isSynced: Value(isSynced),
      isDeleted: Value(isDeleted),
    );
  }

  factory SyncCatalogEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncCatalogEntry(
      entityType: serializer.fromJson<String>(json['entityType']),
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      title: serializer.fromJson<String>(json['title']),
      subtitle: serializer.fromJson<String>(json['subtitle']),
      division: serializer.fromJson<String>(json['division']),
      category: serializer.fromJson<String>(json['category']),
      price: serializer.fromJson<double?>(json['price']),
      stockQty: serializer.fromJson<int?>(json['stockQty']),
      expiryEpochMs: serializer.fromJson<int?>(json['expiryEpochMs']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      checksum: serializer.fromJson<String>(json['checksum']),
      syncBatchId: serializer.fromJson<String>(json['syncBatchId']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entityType': serializer.toJson<String>(entityType),
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'title': serializer.toJson<String>(title),
      'subtitle': serializer.toJson<String>(subtitle),
      'division': serializer.toJson<String>(division),
      'category': serializer.toJson<String>(category),
      'price': serializer.toJson<double?>(price),
      'stockQty': serializer.toJson<int?>(stockQty),
      'expiryEpochMs': serializer.toJson<int?>(expiryEpochMs),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'checksum': serializer.toJson<String>(checksum),
      'syncBatchId': serializer.toJson<String>(syncBatchId),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'isSynced': serializer.toJson<bool>(isSynced),
      'isDeleted': serializer.toJson<bool>(isDeleted),
    };
  }

  SyncCatalogEntry copyWith(
          {String? entityType,
          String? id,
          String? userId,
          String? title,
          String? subtitle,
          String? division,
          String? category,
          Value<double?> price = const Value.absent(),
          Value<int?> stockQty = const Value.absent(),
          Value<int?> expiryEpochMs = const Value.absent(),
          String? payloadJson,
          String? checksum,
          String? syncBatchId,
          int? updatedAtMs,
          bool? isSynced,
          bool? isDeleted}) =>
      SyncCatalogEntry(
        entityType: entityType ?? this.entityType,
        id: id ?? this.id,
        userId: userId ?? this.userId,
        title: title ?? this.title,
        subtitle: subtitle ?? this.subtitle,
        division: division ?? this.division,
        category: category ?? this.category,
        price: price.present ? price.value : this.price,
        stockQty: stockQty.present ? stockQty.value : this.stockQty,
        expiryEpochMs:
            expiryEpochMs.present ? expiryEpochMs.value : this.expiryEpochMs,
        payloadJson: payloadJson ?? this.payloadJson,
        checksum: checksum ?? this.checksum,
        syncBatchId: syncBatchId ?? this.syncBatchId,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
        isSynced: isSynced ?? this.isSynced,
        isDeleted: isDeleted ?? this.isDeleted,
      );
  SyncCatalogEntry copyWithCompanion(SyncCatalogEntriesCompanion data) {
    return SyncCatalogEntry(
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      title: data.title.present ? data.title.value : this.title,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      division: data.division.present ? data.division.value : this.division,
      category: data.category.present ? data.category.value : this.category,
      price: data.price.present ? data.price.value : this.price,
      stockQty: data.stockQty.present ? data.stockQty.value : this.stockQty,
      expiryEpochMs: data.expiryEpochMs.present
          ? data.expiryEpochMs.value
          : this.expiryEpochMs,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      checksum: data.checksum.present ? data.checksum.value : this.checksum,
      syncBatchId:
          data.syncBatchId.present ? data.syncBatchId.value : this.syncBatchId,
      updatedAtMs:
          data.updatedAtMs.present ? data.updatedAtMs.value : this.updatedAtMs,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncCatalogEntry(')
          ..write('entityType: $entityType, ')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('division: $division, ')
          ..write('category: $category, ')
          ..write('price: $price, ')
          ..write('stockQty: $stockQty, ')
          ..write('expiryEpochMs: $expiryEpochMs, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('checksum: $checksum, ')
          ..write('syncBatchId: $syncBatchId, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('isSynced: $isSynced, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      entityType,
      id,
      userId,
      title,
      subtitle,
      division,
      category,
      price,
      stockQty,
      expiryEpochMs,
      payloadJson,
      checksum,
      syncBatchId,
      updatedAtMs,
      isSynced,
      isDeleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncCatalogEntry &&
          other.entityType == this.entityType &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.title == this.title &&
          other.subtitle == this.subtitle &&
          other.division == this.division &&
          other.category == this.category &&
          other.price == this.price &&
          other.stockQty == this.stockQty &&
          other.expiryEpochMs == this.expiryEpochMs &&
          other.payloadJson == this.payloadJson &&
          other.checksum == this.checksum &&
          other.syncBatchId == this.syncBatchId &&
          other.updatedAtMs == this.updatedAtMs &&
          other.isSynced == this.isSynced &&
          other.isDeleted == this.isDeleted);
}

class SyncCatalogEntriesCompanion extends UpdateCompanion<SyncCatalogEntry> {
  final Value<String> entityType;
  final Value<String> id;
  final Value<String> userId;
  final Value<String> title;
  final Value<String> subtitle;
  final Value<String> division;
  final Value<String> category;
  final Value<double?> price;
  final Value<int?> stockQty;
  final Value<int?> expiryEpochMs;
  final Value<String> payloadJson;
  final Value<String> checksum;
  final Value<String> syncBatchId;
  final Value<int> updatedAtMs;
  final Value<bool> isSynced;
  final Value<bool> isDeleted;
  final Value<int> rowid;
  const SyncCatalogEntriesCompanion({
    this.entityType = const Value.absent(),
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.title = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.division = const Value.absent(),
    this.category = const Value.absent(),
    this.price = const Value.absent(),
    this.stockQty = const Value.absent(),
    this.expiryEpochMs = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.checksum = const Value.absent(),
    this.syncBatchId = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncCatalogEntriesCompanion.insert({
    required String entityType,
    required String id,
    this.userId = const Value.absent(),
    required String title,
    this.subtitle = const Value.absent(),
    this.division = const Value.absent(),
    this.category = const Value.absent(),
    this.price = const Value.absent(),
    this.stockQty = const Value.absent(),
    this.expiryEpochMs = const Value.absent(),
    required String payloadJson,
    required String checksum,
    required String syncBatchId,
    required int updatedAtMs,
    this.isSynced = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : entityType = Value(entityType),
        id = Value(id),
        title = Value(title),
        payloadJson = Value(payloadJson),
        checksum = Value(checksum),
        syncBatchId = Value(syncBatchId),
        updatedAtMs = Value(updatedAtMs);
  static Insertable<SyncCatalogEntry> custom({
    Expression<String>? entityType,
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? title,
    Expression<String>? subtitle,
    Expression<String>? division,
    Expression<String>? category,
    Expression<double>? price,
    Expression<int>? stockQty,
    Expression<int>? expiryEpochMs,
    Expression<String>? payloadJson,
    Expression<String>? checksum,
    Expression<String>? syncBatchId,
    Expression<int>? updatedAtMs,
    Expression<bool>? isSynced,
    Expression<bool>? isDeleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entityType != null) 'entity_type': entityType,
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (division != null) 'division': division,
      if (category != null) 'category': category,
      if (price != null) 'price': price,
      if (stockQty != null) 'stock_qty': stockQty,
      if (expiryEpochMs != null) 'expiry_epoch_ms': expiryEpochMs,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (checksum != null) 'checksum': checksum,
      if (syncBatchId != null) 'sync_batch_id': syncBatchId,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (isSynced != null) 'is_synced': isSynced,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncCatalogEntriesCompanion copyWith(
      {Value<String>? entityType,
      Value<String>? id,
      Value<String>? userId,
      Value<String>? title,
      Value<String>? subtitle,
      Value<String>? division,
      Value<String>? category,
      Value<double?>? price,
      Value<int?>? stockQty,
      Value<int?>? expiryEpochMs,
      Value<String>? payloadJson,
      Value<String>? checksum,
      Value<String>? syncBatchId,
      Value<int>? updatedAtMs,
      Value<bool>? isSynced,
      Value<bool>? isDeleted,
      Value<int>? rowid}) {
    return SyncCatalogEntriesCompanion(
      entityType: entityType ?? this.entityType,
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      division: division ?? this.division,
      category: category ?? this.category,
      price: price ?? this.price,
      stockQty: stockQty ?? this.stockQty,
      expiryEpochMs: expiryEpochMs ?? this.expiryEpochMs,
      payloadJson: payloadJson ?? this.payloadJson,
      checksum: checksum ?? this.checksum,
      syncBatchId: syncBatchId ?? this.syncBatchId,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      isSynced: isSynced ?? this.isSynced,
      isDeleted: isDeleted ?? this.isDeleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (division.present) {
      map['division'] = Variable<String>(division.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (stockQty.present) {
      map['stock_qty'] = Variable<int>(stockQty.value);
    }
    if (expiryEpochMs.present) {
      map['expiry_epoch_ms'] = Variable<int>(expiryEpochMs.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (checksum.present) {
      map['checksum'] = Variable<String>(checksum.value);
    }
    if (syncBatchId.present) {
      map['sync_batch_id'] = Variable<String>(syncBatchId.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncCatalogEntriesCompanion(')
          ..write('entityType: $entityType, ')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('division: $division, ')
          ..write('category: $category, ')
          ..write('price: $price, ')
          ..write('stockQty: $stockQty, ')
          ..write('expiryEpochMs: $expiryEpochMs, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('checksum: $checksum, ')
          ..write('syncBatchId: $syncBatchId, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('isSynced: $isSynced, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppSettingsEntriesTable appSettingsEntries =
      $AppSettingsEntriesTable(this);
  late final $PendingOutboxEntriesTable pendingOutboxEntries =
      $PendingOutboxEntriesTable(this);
  late final $MediaCacheEntriesTable mediaCacheEntries =
      $MediaCacheEntriesTable(this);
  late final $SyncCatalogEntriesTable syncCatalogEntries =
      $SyncCatalogEntriesTable(this);
  late final SettingsDao settingsDao = SettingsDao(this as AppDatabase);
  late final OutboxDao outboxDao = OutboxDao(this as AppDatabase);
  late final CatalogDao catalogDao = CatalogDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        appSettingsEntries,
        pendingOutboxEntries,
        mediaCacheEntries,
        syncCatalogEntries
      ];
}

typedef $$AppSettingsEntriesTableCreateCompanionBuilder
    = AppSettingsEntriesCompanion Function({
  required String namespace,
  required String storageKey,
  required String valueJson,
  required String valueType,
  Value<int?> expiresAtMs,
  required int updatedAtMs,
  Value<int> rowid,
});
typedef $$AppSettingsEntriesTableUpdateCompanionBuilder
    = AppSettingsEntriesCompanion Function({
  Value<String> namespace,
  Value<String> storageKey,
  Value<String> valueJson,
  Value<String> valueType,
  Value<int?> expiresAtMs,
  Value<int> updatedAtMs,
  Value<int> rowid,
});

class $$AppSettingsEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsEntriesTable> {
  $$AppSettingsEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get namespace => $composableBuilder(
      column: $table.namespace, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get storageKey => $composableBuilder(
      column: $table.storageKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get valueJson => $composableBuilder(
      column: $table.valueJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get valueType => $composableBuilder(
      column: $table.valueType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get expiresAtMs => $composableBuilder(
      column: $table.expiresAtMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnFilters(column));
}

class $$AppSettingsEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsEntriesTable> {
  $$AppSettingsEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get namespace => $composableBuilder(
      column: $table.namespace, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get storageKey => $composableBuilder(
      column: $table.storageKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get valueJson => $composableBuilder(
      column: $table.valueJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get valueType => $composableBuilder(
      column: $table.valueType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get expiresAtMs => $composableBuilder(
      column: $table.expiresAtMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnOrderings(column));
}

class $$AppSettingsEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsEntriesTable> {
  $$AppSettingsEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get namespace =>
      $composableBuilder(column: $table.namespace, builder: (column) => column);

  GeneratedColumn<String> get storageKey => $composableBuilder(
      column: $table.storageKey, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);

  GeneratedColumn<String> get valueType =>
      $composableBuilder(column: $table.valueType, builder: (column) => column);

  GeneratedColumn<int> get expiresAtMs => $composableBuilder(
      column: $table.expiresAtMs, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => column);
}

class $$AppSettingsEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AppSettingsEntriesTable,
    AppSettingsEntry,
    $$AppSettingsEntriesTableFilterComposer,
    $$AppSettingsEntriesTableOrderingComposer,
    $$AppSettingsEntriesTableAnnotationComposer,
    $$AppSettingsEntriesTableCreateCompanionBuilder,
    $$AppSettingsEntriesTableUpdateCompanionBuilder,
    (
      AppSettingsEntry,
      BaseReferences<_$AppDatabase, $AppSettingsEntriesTable, AppSettingsEntry>
    ),
    AppSettingsEntry,
    PrefetchHooks Function()> {
  $$AppSettingsEntriesTableTableManager(
      _$AppDatabase db, $AppSettingsEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsEntriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> namespace = const Value.absent(),
            Value<String> storageKey = const Value.absent(),
            Value<String> valueJson = const Value.absent(),
            Value<String> valueType = const Value.absent(),
            Value<int?> expiresAtMs = const Value.absent(),
            Value<int> updatedAtMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AppSettingsEntriesCompanion(
            namespace: namespace,
            storageKey: storageKey,
            valueJson: valueJson,
            valueType: valueType,
            expiresAtMs: expiresAtMs,
            updatedAtMs: updatedAtMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String namespace,
            required String storageKey,
            required String valueJson,
            required String valueType,
            Value<int?> expiresAtMs = const Value.absent(),
            required int updatedAtMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              AppSettingsEntriesCompanion.insert(
            namespace: namespace,
            storageKey: storageKey,
            valueJson: valueJson,
            valueType: valueType,
            expiresAtMs: expiresAtMs,
            updatedAtMs: updatedAtMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AppSettingsEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AppSettingsEntriesTable,
    AppSettingsEntry,
    $$AppSettingsEntriesTableFilterComposer,
    $$AppSettingsEntriesTableOrderingComposer,
    $$AppSettingsEntriesTableAnnotationComposer,
    $$AppSettingsEntriesTableCreateCompanionBuilder,
    $$AppSettingsEntriesTableUpdateCompanionBuilder,
    (
      AppSettingsEntry,
      BaseReferences<_$AppDatabase, $AppSettingsEntriesTable, AppSettingsEntry>
    ),
    AppSettingsEntry,
    PrefetchHooks Function()>;
typedef $$PendingOutboxEntriesTableCreateCompanionBuilder
    = PendingOutboxEntriesCompanion Function({
  required String id,
  required String userId,
  required String entityType,
  required String operation,
  Value<int> priority,
  Value<int> payloadVersion,
  required String payloadJson,
  Value<String> localFilePathsJson,
  Value<String> status,
  Value<int> retryCount,
  Value<String?> lastError,
  required int createdAtMs,
  required int updatedAtMs,
  Value<int> rowid,
});
typedef $$PendingOutboxEntriesTableUpdateCompanionBuilder
    = PendingOutboxEntriesCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String> entityType,
  Value<String> operation,
  Value<int> priority,
  Value<int> payloadVersion,
  Value<String> payloadJson,
  Value<String> localFilePathsJson,
  Value<String> status,
  Value<int> retryCount,
  Value<String?> lastError,
  Value<int> createdAtMs,
  Value<int> updatedAtMs,
  Value<int> rowid,
});

class $$PendingOutboxEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $PendingOutboxEntriesTable> {
  $$PendingOutboxEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get payloadVersion => $composableBuilder(
      column: $table.payloadVersion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localFilePathsJson => $composableBuilder(
      column: $table.localFilePathsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtMs => $composableBuilder(
      column: $table.createdAtMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnFilters(column));
}

class $$PendingOutboxEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingOutboxEntriesTable> {
  $$PendingOutboxEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get payloadVersion => $composableBuilder(
      column: $table.payloadVersion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localFilePathsJson => $composableBuilder(
      column: $table.localFilePathsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
      column: $table.createdAtMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnOrderings(column));
}

class $$PendingOutboxEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingOutboxEntriesTable> {
  $$PendingOutboxEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get payloadVersion => $composableBuilder(
      column: $table.payloadVersion, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<String> get localFilePathsJson => $composableBuilder(
      column: $table.localFilePathsJson, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
      column: $table.createdAtMs, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => column);
}

class $$PendingOutboxEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PendingOutboxEntriesTable,
    PendingOutboxEntry,
    $$PendingOutboxEntriesTableFilterComposer,
    $$PendingOutboxEntriesTableOrderingComposer,
    $$PendingOutboxEntriesTableAnnotationComposer,
    $$PendingOutboxEntriesTableCreateCompanionBuilder,
    $$PendingOutboxEntriesTableUpdateCompanionBuilder,
    (
      PendingOutboxEntry,
      BaseReferences<_$AppDatabase, $PendingOutboxEntriesTable,
          PendingOutboxEntry>
    ),
    PendingOutboxEntry,
    PrefetchHooks Function()> {
  $$PendingOutboxEntriesTableTableManager(
      _$AppDatabase db, $PendingOutboxEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingOutboxEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingOutboxEntriesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingOutboxEntriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> operation = const Value.absent(),
            Value<int> priority = const Value.absent(),
            Value<int> payloadVersion = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<String> localFilePathsJson = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<int> createdAtMs = const Value.absent(),
            Value<int> updatedAtMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PendingOutboxEntriesCompanion(
            id: id,
            userId: userId,
            entityType: entityType,
            operation: operation,
            priority: priority,
            payloadVersion: payloadVersion,
            payloadJson: payloadJson,
            localFilePathsJson: localFilePathsJson,
            status: status,
            retryCount: retryCount,
            lastError: lastError,
            createdAtMs: createdAtMs,
            updatedAtMs: updatedAtMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String entityType,
            required String operation,
            Value<int> priority = const Value.absent(),
            Value<int> payloadVersion = const Value.absent(),
            required String payloadJson,
            Value<String> localFilePathsJson = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            required int createdAtMs,
            required int updatedAtMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              PendingOutboxEntriesCompanion.insert(
            id: id,
            userId: userId,
            entityType: entityType,
            operation: operation,
            priority: priority,
            payloadVersion: payloadVersion,
            payloadJson: payloadJson,
            localFilePathsJson: localFilePathsJson,
            status: status,
            retryCount: retryCount,
            lastError: lastError,
            createdAtMs: createdAtMs,
            updatedAtMs: updatedAtMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PendingOutboxEntriesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $PendingOutboxEntriesTable,
        PendingOutboxEntry,
        $$PendingOutboxEntriesTableFilterComposer,
        $$PendingOutboxEntriesTableOrderingComposer,
        $$PendingOutboxEntriesTableAnnotationComposer,
        $$PendingOutboxEntriesTableCreateCompanionBuilder,
        $$PendingOutboxEntriesTableUpdateCompanionBuilder,
        (
          PendingOutboxEntry,
          BaseReferences<_$AppDatabase, $PendingOutboxEntriesTable,
              PendingOutboxEntry>
        ),
        PendingOutboxEntry,
        PrefetchHooks Function()>;
typedef $$MediaCacheEntriesTableCreateCompanionBuilder
    = MediaCacheEntriesCompanion Function({
  required String cacheKey,
  required String localPath,
  required String mimeType,
  required int sizeBytes,
  Value<bool> isPinned,
  required int lastAccessedAtMs,
  required int createdAtMs,
  Value<int> rowid,
});
typedef $$MediaCacheEntriesTableUpdateCompanionBuilder
    = MediaCacheEntriesCompanion Function({
  Value<String> cacheKey,
  Value<String> localPath,
  Value<String> mimeType,
  Value<int> sizeBytes,
  Value<bool> isPinned,
  Value<int> lastAccessedAtMs,
  Value<int> createdAtMs,
  Value<int> rowid,
});

class $$MediaCacheEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $MediaCacheEntriesTable> {
  $$MediaCacheEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
      column: $table.cacheKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localPath => $composableBuilder(
      column: $table.localPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mimeType => $composableBuilder(
      column: $table.mimeType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sizeBytes => $composableBuilder(
      column: $table.sizeBytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPinned => $composableBuilder(
      column: $table.isPinned, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastAccessedAtMs => $composableBuilder(
      column: $table.lastAccessedAtMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtMs => $composableBuilder(
      column: $table.createdAtMs, builder: (column) => ColumnFilters(column));
}

class $$MediaCacheEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaCacheEntriesTable> {
  $$MediaCacheEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
      column: $table.cacheKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localPath => $composableBuilder(
      column: $table.localPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mimeType => $composableBuilder(
      column: $table.mimeType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
      column: $table.sizeBytes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPinned => $composableBuilder(
      column: $table.isPinned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastAccessedAtMs => $composableBuilder(
      column: $table.lastAccessedAtMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
      column: $table.createdAtMs, builder: (column) => ColumnOrderings(column));
}

class $$MediaCacheEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaCacheEntriesTable> {
  $$MediaCacheEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<int> get lastAccessedAtMs => $composableBuilder(
      column: $table.lastAccessedAtMs, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
      column: $table.createdAtMs, builder: (column) => column);
}

class $$MediaCacheEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MediaCacheEntriesTable,
    MediaCacheEntry,
    $$MediaCacheEntriesTableFilterComposer,
    $$MediaCacheEntriesTableOrderingComposer,
    $$MediaCacheEntriesTableAnnotationComposer,
    $$MediaCacheEntriesTableCreateCompanionBuilder,
    $$MediaCacheEntriesTableUpdateCompanionBuilder,
    (
      MediaCacheEntry,
      BaseReferences<_$AppDatabase, $MediaCacheEntriesTable, MediaCacheEntry>
    ),
    MediaCacheEntry,
    PrefetchHooks Function()> {
  $$MediaCacheEntriesTableTableManager(
      _$AppDatabase db, $MediaCacheEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaCacheEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaCacheEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaCacheEntriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> cacheKey = const Value.absent(),
            Value<String> localPath = const Value.absent(),
            Value<String> mimeType = const Value.absent(),
            Value<int> sizeBytes = const Value.absent(),
            Value<bool> isPinned = const Value.absent(),
            Value<int> lastAccessedAtMs = const Value.absent(),
            Value<int> createdAtMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MediaCacheEntriesCompanion(
            cacheKey: cacheKey,
            localPath: localPath,
            mimeType: mimeType,
            sizeBytes: sizeBytes,
            isPinned: isPinned,
            lastAccessedAtMs: lastAccessedAtMs,
            createdAtMs: createdAtMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String cacheKey,
            required String localPath,
            required String mimeType,
            required int sizeBytes,
            Value<bool> isPinned = const Value.absent(),
            required int lastAccessedAtMs,
            required int createdAtMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              MediaCacheEntriesCompanion.insert(
            cacheKey: cacheKey,
            localPath: localPath,
            mimeType: mimeType,
            sizeBytes: sizeBytes,
            isPinned: isPinned,
            lastAccessedAtMs: lastAccessedAtMs,
            createdAtMs: createdAtMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MediaCacheEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MediaCacheEntriesTable,
    MediaCacheEntry,
    $$MediaCacheEntriesTableFilterComposer,
    $$MediaCacheEntriesTableOrderingComposer,
    $$MediaCacheEntriesTableAnnotationComposer,
    $$MediaCacheEntriesTableCreateCompanionBuilder,
    $$MediaCacheEntriesTableUpdateCompanionBuilder,
    (
      MediaCacheEntry,
      BaseReferences<_$AppDatabase, $MediaCacheEntriesTable, MediaCacheEntry>
    ),
    MediaCacheEntry,
    PrefetchHooks Function()>;
typedef $$SyncCatalogEntriesTableCreateCompanionBuilder
    = SyncCatalogEntriesCompanion Function({
  required String entityType,
  required String id,
  Value<String> userId,
  required String title,
  Value<String> subtitle,
  Value<String> division,
  Value<String> category,
  Value<double?> price,
  Value<int?> stockQty,
  Value<int?> expiryEpochMs,
  required String payloadJson,
  required String checksum,
  required String syncBatchId,
  required int updatedAtMs,
  Value<bool> isSynced,
  Value<bool> isDeleted,
  Value<int> rowid,
});
typedef $$SyncCatalogEntriesTableUpdateCompanionBuilder
    = SyncCatalogEntriesCompanion Function({
  Value<String> entityType,
  Value<String> id,
  Value<String> userId,
  Value<String> title,
  Value<String> subtitle,
  Value<String> division,
  Value<String> category,
  Value<double?> price,
  Value<int?> stockQty,
  Value<int?> expiryEpochMs,
  Value<String> payloadJson,
  Value<String> checksum,
  Value<String> syncBatchId,
  Value<int> updatedAtMs,
  Value<bool> isSynced,
  Value<bool> isDeleted,
  Value<int> rowid,
});

class $$SyncCatalogEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncCatalogEntriesTable> {
  $$SyncCatalogEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subtitle => $composableBuilder(
      column: $table.subtitle, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get division => $composableBuilder(
      column: $table.division, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stockQty => $composableBuilder(
      column: $table.stockQty, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get expiryEpochMs => $composableBuilder(
      column: $table.expiryEpochMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get checksum => $composableBuilder(
      column: $table.checksum, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncBatchId => $composableBuilder(
      column: $table.syncBatchId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));
}

class $$SyncCatalogEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncCatalogEntriesTable> {
  $$SyncCatalogEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subtitle => $composableBuilder(
      column: $table.subtitle, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get division => $composableBuilder(
      column: $table.division, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stockQty => $composableBuilder(
      column: $table.stockQty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get expiryEpochMs => $composableBuilder(
      column: $table.expiryEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get checksum => $composableBuilder(
      column: $table.checksum, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncBatchId => $composableBuilder(
      column: $table.syncBatchId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));
}

class $$SyncCatalogEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncCatalogEntriesTable> {
  $$SyncCatalogEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<String> get division =>
      $composableBuilder(column: $table.division, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<int> get stockQty =>
      $composableBuilder(column: $table.stockQty, builder: (column) => column);

  GeneratedColumn<int> get expiryEpochMs => $composableBuilder(
      column: $table.expiryEpochMs, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<String> get checksum =>
      $composableBuilder(column: $table.checksum, builder: (column) => column);

  GeneratedColumn<String> get syncBatchId => $composableBuilder(
      column: $table.syncBatchId, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);
}

class $$SyncCatalogEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncCatalogEntriesTable,
    SyncCatalogEntry,
    $$SyncCatalogEntriesTableFilterComposer,
    $$SyncCatalogEntriesTableOrderingComposer,
    $$SyncCatalogEntriesTableAnnotationComposer,
    $$SyncCatalogEntriesTableCreateCompanionBuilder,
    $$SyncCatalogEntriesTableUpdateCompanionBuilder,
    (
      SyncCatalogEntry,
      BaseReferences<_$AppDatabase, $SyncCatalogEntriesTable, SyncCatalogEntry>
    ),
    SyncCatalogEntry,
    PrefetchHooks Function()> {
  $$SyncCatalogEntriesTableTableManager(
      _$AppDatabase db, $SyncCatalogEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncCatalogEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncCatalogEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncCatalogEntriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> entityType = const Value.absent(),
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> subtitle = const Value.absent(),
            Value<String> division = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<double?> price = const Value.absent(),
            Value<int?> stockQty = const Value.absent(),
            Value<int?> expiryEpochMs = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<String> checksum = const Value.absent(),
            Value<String> syncBatchId = const Value.absent(),
            Value<int> updatedAtMs = const Value.absent(),
            Value<bool> isSynced = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncCatalogEntriesCompanion(
            entityType: entityType,
            id: id,
            userId: userId,
            title: title,
            subtitle: subtitle,
            division: division,
            category: category,
            price: price,
            stockQty: stockQty,
            expiryEpochMs: expiryEpochMs,
            payloadJson: payloadJson,
            checksum: checksum,
            syncBatchId: syncBatchId,
            updatedAtMs: updatedAtMs,
            isSynced: isSynced,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String entityType,
            required String id,
            Value<String> userId = const Value.absent(),
            required String title,
            Value<String> subtitle = const Value.absent(),
            Value<String> division = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<double?> price = const Value.absent(),
            Value<int?> stockQty = const Value.absent(),
            Value<int?> expiryEpochMs = const Value.absent(),
            required String payloadJson,
            required String checksum,
            required String syncBatchId,
            required int updatedAtMs,
            Value<bool> isSynced = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncCatalogEntriesCompanion.insert(
            entityType: entityType,
            id: id,
            userId: userId,
            title: title,
            subtitle: subtitle,
            division: division,
            category: category,
            price: price,
            stockQty: stockQty,
            expiryEpochMs: expiryEpochMs,
            payloadJson: payloadJson,
            checksum: checksum,
            syncBatchId: syncBatchId,
            updatedAtMs: updatedAtMs,
            isSynced: isSynced,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncCatalogEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncCatalogEntriesTable,
    SyncCatalogEntry,
    $$SyncCatalogEntriesTableFilterComposer,
    $$SyncCatalogEntriesTableOrderingComposer,
    $$SyncCatalogEntriesTableAnnotationComposer,
    $$SyncCatalogEntriesTableCreateCompanionBuilder,
    $$SyncCatalogEntriesTableUpdateCompanionBuilder,
    (
      SyncCatalogEntry,
      BaseReferences<_$AppDatabase, $SyncCatalogEntriesTable, SyncCatalogEntry>
    ),
    SyncCatalogEntry,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppSettingsEntriesTableTableManager get appSettingsEntries =>
      $$AppSettingsEntriesTableTableManager(_db, _db.appSettingsEntries);
  $$PendingOutboxEntriesTableTableManager get pendingOutboxEntries =>
      $$PendingOutboxEntriesTableTableManager(_db, _db.pendingOutboxEntries);
  $$MediaCacheEntriesTableTableManager get mediaCacheEntries =>
      $$MediaCacheEntriesTableTableManager(_db, _db.mediaCacheEntries);
  $$SyncCatalogEntriesTableTableManager get syncCatalogEntries =>
      $$SyncCatalogEntriesTableTableManager(_db, _db.syncCatalogEntries);
}
