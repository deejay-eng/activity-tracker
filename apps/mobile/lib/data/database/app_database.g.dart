// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $RawChunksTable extends RawChunks
    with TableInfo<$RawChunksTable, RawChunk> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RawChunksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _chunkIdMeta =
      const VerificationMeta('chunkId');
  @override
  late final GeneratedColumn<String> chunkId = GeneratedColumn<String>(
      'chunk_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _chunkIndexMeta =
      const VerificationMeta('chunkIndex');
  @override
  late final GeneratedColumn<int> chunkIndex = GeneratedColumn<int>(
      'chunk_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _chunkStartTimeMeta =
      const VerificationMeta('chunkStartTime');
  @override
  late final GeneratedColumn<DateTime> chunkStartTime =
      GeneratedColumn<DateTime>('chunk_start_time', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _chunkEndTimeMeta =
      const VerificationMeta('chunkEndTime');
  @override
  late final GeneratedColumn<DateTime> chunkEndTime = GeneratedColumn<DateTime>(
      'chunk_end_time', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _timezoneMeta =
      const VerificationMeta('timezone');
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
      'timezone', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('UTC'));
  static const VerificationMeta _healthDataJsonMeta =
      const VerificationMeta('healthDataJson');
  @override
  late final GeneratedColumn<String> healthDataJson = GeneratedColumn<String>(
      'health_data_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sensorDataJsonMeta =
      const VerificationMeta('sensorDataJson');
  @override
  late final GeneratedColumn<String> sensorDataJson = GeneratedColumn<String>(
      'sensor_data_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _gpsDataJsonMeta =
      const VerificationMeta('gpsDataJson');
  @override
  late final GeneratedColumn<String> gpsDataJson = GeneratedColumn<String>(
      'gps_data_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _activityDataJsonMeta =
      const VerificationMeta('activityDataJson');
  @override
  late final GeneratedColumn<String> activityDataJson = GeneratedColumn<String>(
      'activity_data_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _deviceInfoJsonMeta =
      const VerificationMeta('deviceInfoJson');
  @override
  late final GeneratedColumn<String> deviceInfoJson = GeneratedColumn<String>(
      'device_info_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dataSourcesMeta =
      const VerificationMeta('dataSources');
  @override
  late final GeneratedColumn<String> dataSources = GeneratedColumn<String>(
      'data_sources', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _receivedAtMeta =
      const VerificationMeta('receivedAt');
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
      'received_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _hmacSignatureMeta =
      const VerificationMeta('hmacSignature');
  @override
  late final GeneratedColumn<String> hmacSignature = GeneratedColumn<String>(
      'hmac_signature', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        chunkId,
        userId,
        date,
        chunkIndex,
        chunkStartTime,
        chunkEndTime,
        timezone,
        healthDataJson,
        sensorDataJson,
        gpsDataJson,
        activityDataJson,
        deviceInfoJson,
        dataSources,
        receivedAt,
        syncStatus,
        hmacSignature
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'raw_chunks';
  @override
  VerificationContext validateIntegrity(Insertable<RawChunk> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('chunk_id')) {
      context.handle(_chunkIdMeta,
          chunkId.isAcceptableOrUnknown(data['chunk_id']!, _chunkIdMeta));
    } else if (isInserting) {
      context.missing(_chunkIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('chunk_index')) {
      context.handle(
          _chunkIndexMeta,
          chunkIndex.isAcceptableOrUnknown(
              data['chunk_index']!, _chunkIndexMeta));
    } else if (isInserting) {
      context.missing(_chunkIndexMeta);
    }
    if (data.containsKey('chunk_start_time')) {
      context.handle(
          _chunkStartTimeMeta,
          chunkStartTime.isAcceptableOrUnknown(
              data['chunk_start_time']!, _chunkStartTimeMeta));
    } else if (isInserting) {
      context.missing(_chunkStartTimeMeta);
    }
    if (data.containsKey('chunk_end_time')) {
      context.handle(
          _chunkEndTimeMeta,
          chunkEndTime.isAcceptableOrUnknown(
              data['chunk_end_time']!, _chunkEndTimeMeta));
    } else if (isInserting) {
      context.missing(_chunkEndTimeMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(_timezoneMeta,
          timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta));
    }
    if (data.containsKey('health_data_json')) {
      context.handle(
          _healthDataJsonMeta,
          healthDataJson.isAcceptableOrUnknown(
              data['health_data_json']!, _healthDataJsonMeta));
    }
    if (data.containsKey('sensor_data_json')) {
      context.handle(
          _sensorDataJsonMeta,
          sensorDataJson.isAcceptableOrUnknown(
              data['sensor_data_json']!, _sensorDataJsonMeta));
    }
    if (data.containsKey('gps_data_json')) {
      context.handle(
          _gpsDataJsonMeta,
          gpsDataJson.isAcceptableOrUnknown(
              data['gps_data_json']!, _gpsDataJsonMeta));
    }
    if (data.containsKey('activity_data_json')) {
      context.handle(
          _activityDataJsonMeta,
          activityDataJson.isAcceptableOrUnknown(
              data['activity_data_json']!, _activityDataJsonMeta));
    }
    if (data.containsKey('device_info_json')) {
      context.handle(
          _deviceInfoJsonMeta,
          deviceInfoJson.isAcceptableOrUnknown(
              data['device_info_json']!, _deviceInfoJsonMeta));
    }
    if (data.containsKey('data_sources')) {
      context.handle(
          _dataSourcesMeta,
          dataSources.isAcceptableOrUnknown(
              data['data_sources']!, _dataSourcesMeta));
    }
    if (data.containsKey('received_at')) {
      context.handle(
          _receivedAtMeta,
          receivedAt.isAcceptableOrUnknown(
              data['received_at']!, _receivedAtMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('hmac_signature')) {
      context.handle(
          _hmacSignatureMeta,
          hmacSignature.isAcceptableOrUnknown(
              data['hmac_signature']!, _hmacSignatureMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RawChunk map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RawChunk(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      chunkId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}chunk_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      chunkIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chunk_index'])!,
      chunkStartTime: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}chunk_start_time'])!,
      chunkEndTime: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}chunk_end_time'])!,
      timezone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}timezone'])!,
      healthDataJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}health_data_json']),
      sensorDataJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}sensor_data_json']),
      gpsDataJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}gps_data_json']),
      activityDataJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}activity_data_json']),
      deviceInfoJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}device_info_json']),
      dataSources: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}data_sources'])!,
      receivedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}received_at'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      hmacSignature: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hmac_signature']),
    );
  }

  @override
  $RawChunksTable createAlias(String alias) {
    return $RawChunksTable(attachedDatabase, alias);
  }
}

class RawChunk extends DataClass implements Insertable<RawChunk> {
  final int id;
  final String chunkId;
  final String userId;
  final String date;
  final int chunkIndex;
  final DateTime chunkStartTime;
  final DateTime chunkEndTime;
  final String timezone;
  final String? healthDataJson;
  final String? sensorDataJson;
  final String? gpsDataJson;
  final String? activityDataJson;
  final String? deviceInfoJson;
  final String dataSources;
  final DateTime receivedAt;
  final String syncStatus;
  final String? hmacSignature;
  const RawChunk(
      {required this.id,
      required this.chunkId,
      required this.userId,
      required this.date,
      required this.chunkIndex,
      required this.chunkStartTime,
      required this.chunkEndTime,
      required this.timezone,
      this.healthDataJson,
      this.sensorDataJson,
      this.gpsDataJson,
      this.activityDataJson,
      this.deviceInfoJson,
      required this.dataSources,
      required this.receivedAt,
      required this.syncStatus,
      this.hmacSignature});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['chunk_id'] = Variable<String>(chunkId);
    map['user_id'] = Variable<String>(userId);
    map['date'] = Variable<String>(date);
    map['chunk_index'] = Variable<int>(chunkIndex);
    map['chunk_start_time'] = Variable<DateTime>(chunkStartTime);
    map['chunk_end_time'] = Variable<DateTime>(chunkEndTime);
    map['timezone'] = Variable<String>(timezone);
    if (!nullToAbsent || healthDataJson != null) {
      map['health_data_json'] = Variable<String>(healthDataJson);
    }
    if (!nullToAbsent || sensorDataJson != null) {
      map['sensor_data_json'] = Variable<String>(sensorDataJson);
    }
    if (!nullToAbsent || gpsDataJson != null) {
      map['gps_data_json'] = Variable<String>(gpsDataJson);
    }
    if (!nullToAbsent || activityDataJson != null) {
      map['activity_data_json'] = Variable<String>(activityDataJson);
    }
    if (!nullToAbsent || deviceInfoJson != null) {
      map['device_info_json'] = Variable<String>(deviceInfoJson);
    }
    map['data_sources'] = Variable<String>(dataSources);
    map['received_at'] = Variable<DateTime>(receivedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    if (!nullToAbsent || hmacSignature != null) {
      map['hmac_signature'] = Variable<String>(hmacSignature);
    }
    return map;
  }

  RawChunksCompanion toCompanion(bool nullToAbsent) {
    return RawChunksCompanion(
      id: Value(id),
      chunkId: Value(chunkId),
      userId: Value(userId),
      date: Value(date),
      chunkIndex: Value(chunkIndex),
      chunkStartTime: Value(chunkStartTime),
      chunkEndTime: Value(chunkEndTime),
      timezone: Value(timezone),
      healthDataJson: healthDataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(healthDataJson),
      sensorDataJson: sensorDataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(sensorDataJson),
      gpsDataJson: gpsDataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(gpsDataJson),
      activityDataJson: activityDataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(activityDataJson),
      deviceInfoJson: deviceInfoJson == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceInfoJson),
      dataSources: Value(dataSources),
      receivedAt: Value(receivedAt),
      syncStatus: Value(syncStatus),
      hmacSignature: hmacSignature == null && nullToAbsent
          ? const Value.absent()
          : Value(hmacSignature),
    );
  }

  factory RawChunk.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RawChunk(
      id: serializer.fromJson<int>(json['id']),
      chunkId: serializer.fromJson<String>(json['chunkId']),
      userId: serializer.fromJson<String>(json['userId']),
      date: serializer.fromJson<String>(json['date']),
      chunkIndex: serializer.fromJson<int>(json['chunkIndex']),
      chunkStartTime: serializer.fromJson<DateTime>(json['chunkStartTime']),
      chunkEndTime: serializer.fromJson<DateTime>(json['chunkEndTime']),
      timezone: serializer.fromJson<String>(json['timezone']),
      healthDataJson: serializer.fromJson<String?>(json['healthDataJson']),
      sensorDataJson: serializer.fromJson<String?>(json['sensorDataJson']),
      gpsDataJson: serializer.fromJson<String?>(json['gpsDataJson']),
      activityDataJson: serializer.fromJson<String?>(json['activityDataJson']),
      deviceInfoJson: serializer.fromJson<String?>(json['deviceInfoJson']),
      dataSources: serializer.fromJson<String>(json['dataSources']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      hmacSignature: serializer.fromJson<String?>(json['hmacSignature']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'chunkId': serializer.toJson<String>(chunkId),
      'userId': serializer.toJson<String>(userId),
      'date': serializer.toJson<String>(date),
      'chunkIndex': serializer.toJson<int>(chunkIndex),
      'chunkStartTime': serializer.toJson<DateTime>(chunkStartTime),
      'chunkEndTime': serializer.toJson<DateTime>(chunkEndTime),
      'timezone': serializer.toJson<String>(timezone),
      'healthDataJson': serializer.toJson<String?>(healthDataJson),
      'sensorDataJson': serializer.toJson<String?>(sensorDataJson),
      'gpsDataJson': serializer.toJson<String?>(gpsDataJson),
      'activityDataJson': serializer.toJson<String?>(activityDataJson),
      'deviceInfoJson': serializer.toJson<String?>(deviceInfoJson),
      'dataSources': serializer.toJson<String>(dataSources),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'hmacSignature': serializer.toJson<String?>(hmacSignature),
    };
  }

  RawChunk copyWith(
          {int? id,
          String? chunkId,
          String? userId,
          String? date,
          int? chunkIndex,
          DateTime? chunkStartTime,
          DateTime? chunkEndTime,
          String? timezone,
          Value<String?> healthDataJson = const Value.absent(),
          Value<String?> sensorDataJson = const Value.absent(),
          Value<String?> gpsDataJson = const Value.absent(),
          Value<String?> activityDataJson = const Value.absent(),
          Value<String?> deviceInfoJson = const Value.absent(),
          String? dataSources,
          DateTime? receivedAt,
          String? syncStatus,
          Value<String?> hmacSignature = const Value.absent()}) =>
      RawChunk(
        id: id ?? this.id,
        chunkId: chunkId ?? this.chunkId,
        userId: userId ?? this.userId,
        date: date ?? this.date,
        chunkIndex: chunkIndex ?? this.chunkIndex,
        chunkStartTime: chunkStartTime ?? this.chunkStartTime,
        chunkEndTime: chunkEndTime ?? this.chunkEndTime,
        timezone: timezone ?? this.timezone,
        healthDataJson:
            healthDataJson.present ? healthDataJson.value : this.healthDataJson,
        sensorDataJson:
            sensorDataJson.present ? sensorDataJson.value : this.sensorDataJson,
        gpsDataJson: gpsDataJson.present ? gpsDataJson.value : this.gpsDataJson,
        activityDataJson: activityDataJson.present
            ? activityDataJson.value
            : this.activityDataJson,
        deviceInfoJson:
            deviceInfoJson.present ? deviceInfoJson.value : this.deviceInfoJson,
        dataSources: dataSources ?? this.dataSources,
        receivedAt: receivedAt ?? this.receivedAt,
        syncStatus: syncStatus ?? this.syncStatus,
        hmacSignature:
            hmacSignature.present ? hmacSignature.value : this.hmacSignature,
      );
  RawChunk copyWithCompanion(RawChunksCompanion data) {
    return RawChunk(
      id: data.id.present ? data.id.value : this.id,
      chunkId: data.chunkId.present ? data.chunkId.value : this.chunkId,
      userId: data.userId.present ? data.userId.value : this.userId,
      date: data.date.present ? data.date.value : this.date,
      chunkIndex:
          data.chunkIndex.present ? data.chunkIndex.value : this.chunkIndex,
      chunkStartTime: data.chunkStartTime.present
          ? data.chunkStartTime.value
          : this.chunkStartTime,
      chunkEndTime: data.chunkEndTime.present
          ? data.chunkEndTime.value
          : this.chunkEndTime,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      healthDataJson: data.healthDataJson.present
          ? data.healthDataJson.value
          : this.healthDataJson,
      sensorDataJson: data.sensorDataJson.present
          ? data.sensorDataJson.value
          : this.sensorDataJson,
      gpsDataJson:
          data.gpsDataJson.present ? data.gpsDataJson.value : this.gpsDataJson,
      activityDataJson: data.activityDataJson.present
          ? data.activityDataJson.value
          : this.activityDataJson,
      deviceInfoJson: data.deviceInfoJson.present
          ? data.deviceInfoJson.value
          : this.deviceInfoJson,
      dataSources:
          data.dataSources.present ? data.dataSources.value : this.dataSources,
      receivedAt:
          data.receivedAt.present ? data.receivedAt.value : this.receivedAt,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      hmacSignature: data.hmacSignature.present
          ? data.hmacSignature.value
          : this.hmacSignature,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RawChunk(')
          ..write('id: $id, ')
          ..write('chunkId: $chunkId, ')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('chunkIndex: $chunkIndex, ')
          ..write('chunkStartTime: $chunkStartTime, ')
          ..write('chunkEndTime: $chunkEndTime, ')
          ..write('timezone: $timezone, ')
          ..write('healthDataJson: $healthDataJson, ')
          ..write('sensorDataJson: $sensorDataJson, ')
          ..write('gpsDataJson: $gpsDataJson, ')
          ..write('activityDataJson: $activityDataJson, ')
          ..write('deviceInfoJson: $deviceInfoJson, ')
          ..write('dataSources: $dataSources, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('hmacSignature: $hmacSignature')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      chunkId,
      userId,
      date,
      chunkIndex,
      chunkStartTime,
      chunkEndTime,
      timezone,
      healthDataJson,
      sensorDataJson,
      gpsDataJson,
      activityDataJson,
      deviceInfoJson,
      dataSources,
      receivedAt,
      syncStatus,
      hmacSignature);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RawChunk &&
          other.id == this.id &&
          other.chunkId == this.chunkId &&
          other.userId == this.userId &&
          other.date == this.date &&
          other.chunkIndex == this.chunkIndex &&
          other.chunkStartTime == this.chunkStartTime &&
          other.chunkEndTime == this.chunkEndTime &&
          other.timezone == this.timezone &&
          other.healthDataJson == this.healthDataJson &&
          other.sensorDataJson == this.sensorDataJson &&
          other.gpsDataJson == this.gpsDataJson &&
          other.activityDataJson == this.activityDataJson &&
          other.deviceInfoJson == this.deviceInfoJson &&
          other.dataSources == this.dataSources &&
          other.receivedAt == this.receivedAt &&
          other.syncStatus == this.syncStatus &&
          other.hmacSignature == this.hmacSignature);
}

class RawChunksCompanion extends UpdateCompanion<RawChunk> {
  final Value<int> id;
  final Value<String> chunkId;
  final Value<String> userId;
  final Value<String> date;
  final Value<int> chunkIndex;
  final Value<DateTime> chunkStartTime;
  final Value<DateTime> chunkEndTime;
  final Value<String> timezone;
  final Value<String?> healthDataJson;
  final Value<String?> sensorDataJson;
  final Value<String?> gpsDataJson;
  final Value<String?> activityDataJson;
  final Value<String?> deviceInfoJson;
  final Value<String> dataSources;
  final Value<DateTime> receivedAt;
  final Value<String> syncStatus;
  final Value<String?> hmacSignature;
  const RawChunksCompanion({
    this.id = const Value.absent(),
    this.chunkId = const Value.absent(),
    this.userId = const Value.absent(),
    this.date = const Value.absent(),
    this.chunkIndex = const Value.absent(),
    this.chunkStartTime = const Value.absent(),
    this.chunkEndTime = const Value.absent(),
    this.timezone = const Value.absent(),
    this.healthDataJson = const Value.absent(),
    this.sensorDataJson = const Value.absent(),
    this.gpsDataJson = const Value.absent(),
    this.activityDataJson = const Value.absent(),
    this.deviceInfoJson = const Value.absent(),
    this.dataSources = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.hmacSignature = const Value.absent(),
  });
  RawChunksCompanion.insert({
    this.id = const Value.absent(),
    required String chunkId,
    required String userId,
    required String date,
    required int chunkIndex,
    required DateTime chunkStartTime,
    required DateTime chunkEndTime,
    this.timezone = const Value.absent(),
    this.healthDataJson = const Value.absent(),
    this.sensorDataJson = const Value.absent(),
    this.gpsDataJson = const Value.absent(),
    this.activityDataJson = const Value.absent(),
    this.deviceInfoJson = const Value.absent(),
    this.dataSources = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.hmacSignature = const Value.absent(),
  })  : chunkId = Value(chunkId),
        userId = Value(userId),
        date = Value(date),
        chunkIndex = Value(chunkIndex),
        chunkStartTime = Value(chunkStartTime),
        chunkEndTime = Value(chunkEndTime);
  static Insertable<RawChunk> custom({
    Expression<int>? id,
    Expression<String>? chunkId,
    Expression<String>? userId,
    Expression<String>? date,
    Expression<int>? chunkIndex,
    Expression<DateTime>? chunkStartTime,
    Expression<DateTime>? chunkEndTime,
    Expression<String>? timezone,
    Expression<String>? healthDataJson,
    Expression<String>? sensorDataJson,
    Expression<String>? gpsDataJson,
    Expression<String>? activityDataJson,
    Expression<String>? deviceInfoJson,
    Expression<String>? dataSources,
    Expression<DateTime>? receivedAt,
    Expression<String>? syncStatus,
    Expression<String>? hmacSignature,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chunkId != null) 'chunk_id': chunkId,
      if (userId != null) 'user_id': userId,
      if (date != null) 'date': date,
      if (chunkIndex != null) 'chunk_index': chunkIndex,
      if (chunkStartTime != null) 'chunk_start_time': chunkStartTime,
      if (chunkEndTime != null) 'chunk_end_time': chunkEndTime,
      if (timezone != null) 'timezone': timezone,
      if (healthDataJson != null) 'health_data_json': healthDataJson,
      if (sensorDataJson != null) 'sensor_data_json': sensorDataJson,
      if (gpsDataJson != null) 'gps_data_json': gpsDataJson,
      if (activityDataJson != null) 'activity_data_json': activityDataJson,
      if (deviceInfoJson != null) 'device_info_json': deviceInfoJson,
      if (dataSources != null) 'data_sources': dataSources,
      if (receivedAt != null) 'received_at': receivedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (hmacSignature != null) 'hmac_signature': hmacSignature,
    });
  }

  RawChunksCompanion copyWith(
      {Value<int>? id,
      Value<String>? chunkId,
      Value<String>? userId,
      Value<String>? date,
      Value<int>? chunkIndex,
      Value<DateTime>? chunkStartTime,
      Value<DateTime>? chunkEndTime,
      Value<String>? timezone,
      Value<String?>? healthDataJson,
      Value<String?>? sensorDataJson,
      Value<String?>? gpsDataJson,
      Value<String?>? activityDataJson,
      Value<String?>? deviceInfoJson,
      Value<String>? dataSources,
      Value<DateTime>? receivedAt,
      Value<String>? syncStatus,
      Value<String?>? hmacSignature}) {
    return RawChunksCompanion(
      id: id ?? this.id,
      chunkId: chunkId ?? this.chunkId,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      chunkIndex: chunkIndex ?? this.chunkIndex,
      chunkStartTime: chunkStartTime ?? this.chunkStartTime,
      chunkEndTime: chunkEndTime ?? this.chunkEndTime,
      timezone: timezone ?? this.timezone,
      healthDataJson: healthDataJson ?? this.healthDataJson,
      sensorDataJson: sensorDataJson ?? this.sensorDataJson,
      gpsDataJson: gpsDataJson ?? this.gpsDataJson,
      activityDataJson: activityDataJson ?? this.activityDataJson,
      deviceInfoJson: deviceInfoJson ?? this.deviceInfoJson,
      dataSources: dataSources ?? this.dataSources,
      receivedAt: receivedAt ?? this.receivedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      hmacSignature: hmacSignature ?? this.hmacSignature,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (chunkId.present) {
      map['chunk_id'] = Variable<String>(chunkId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (chunkIndex.present) {
      map['chunk_index'] = Variable<int>(chunkIndex.value);
    }
    if (chunkStartTime.present) {
      map['chunk_start_time'] = Variable<DateTime>(chunkStartTime.value);
    }
    if (chunkEndTime.present) {
      map['chunk_end_time'] = Variable<DateTime>(chunkEndTime.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (healthDataJson.present) {
      map['health_data_json'] = Variable<String>(healthDataJson.value);
    }
    if (sensorDataJson.present) {
      map['sensor_data_json'] = Variable<String>(sensorDataJson.value);
    }
    if (gpsDataJson.present) {
      map['gps_data_json'] = Variable<String>(gpsDataJson.value);
    }
    if (activityDataJson.present) {
      map['activity_data_json'] = Variable<String>(activityDataJson.value);
    }
    if (deviceInfoJson.present) {
      map['device_info_json'] = Variable<String>(deviceInfoJson.value);
    }
    if (dataSources.present) {
      map['data_sources'] = Variable<String>(dataSources.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (hmacSignature.present) {
      map['hmac_signature'] = Variable<String>(hmacSignature.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RawChunksCompanion(')
          ..write('id: $id, ')
          ..write('chunkId: $chunkId, ')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('chunkIndex: $chunkIndex, ')
          ..write('chunkStartTime: $chunkStartTime, ')
          ..write('chunkEndTime: $chunkEndTime, ')
          ..write('timezone: $timezone, ')
          ..write('healthDataJson: $healthDataJson, ')
          ..write('sensorDataJson: $sensorDataJson, ')
          ..write('gpsDataJson: $gpsDataJson, ')
          ..write('activityDataJson: $activityDataJson, ')
          ..write('deviceInfoJson: $deviceInfoJson, ')
          ..write('dataSources: $dataSources, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('hmacSignature: $hmacSignature')
          ..write(')'))
        .toString();
  }
}

class $MarkedChunksTable extends MarkedChunks
    with TableInfo<$MarkedChunksTable, MarkedChunk> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MarkedChunksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _chunkIdMeta =
      const VerificationMeta('chunkId');
  @override
  late final GeneratedColumn<String> chunkId = GeneratedColumn<String>(
      'chunk_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _chunkIndexMeta =
      const VerificationMeta('chunkIndex');
  @override
  late final GeneratedColumn<int> chunkIndex = GeneratedColumn<int>(
      'chunk_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _chunkStartTimeMeta =
      const VerificationMeta('chunkStartTime');
  @override
  late final GeneratedColumn<DateTime> chunkStartTime =
      GeneratedColumn<DateTime>('chunk_start_time', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _chunkEndTimeMeta =
      const VerificationMeta('chunkEndTime');
  @override
  late final GeneratedColumn<DateTime> chunkEndTime = GeneratedColumn<DateTime>(
      'chunk_end_time', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _timezoneMeta =
      const VerificationMeta('timezone');
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
      'timezone', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('UTC'));
  static const VerificationMeta _compositeScoreMeta =
      const VerificationMeta('compositeScore');
  @override
  late final GeneratedColumn<int> compositeScore = GeneratedColumn<int>(
      'composite_score', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _riskLabelMeta =
      const VerificationMeta('riskLabel');
  @override
  late final GeneratedColumn<String> riskLabel = GeneratedColumn<String>(
      'risk_label', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('green'));
  static const VerificationMeta _tier1ScoreMeta =
      const VerificationMeta('tier1Score');
  @override
  late final GeneratedColumn<int> tier1Score = GeneratedColumn<int>(
      'tier1_score', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _tier2ScoreMeta =
      const VerificationMeta('tier2Score');
  @override
  late final GeneratedColumn<int> tier2Score = GeneratedColumn<int>(
      'tier2_score', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _tier3ScoreMeta =
      const VerificationMeta('tier3Score');
  @override
  late final GeneratedColumn<int> tier3Score = GeneratedColumn<int>(
      'tier3_score', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _tier4ScoreMeta =
      const VerificationMeta('tier4Score');
  @override
  late final GeneratedColumn<int> tier4Score = GeneratedColumn<int>(
      'tier4_score', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _tier5ScoreMeta =
      const VerificationMeta('tier5Score');
  @override
  late final GeneratedColumn<int> tier5Score = GeneratedColumn<int>(
      'tier5_score', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _flagsJsonMeta =
      const VerificationMeta('flagsJson');
  @override
  late final GeneratedColumn<String> flagsJson = GeneratedColumn<String>(
      'flags_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _rawDataRetainedMeta =
      const VerificationMeta('rawDataRetained');
  @override
  late final GeneratedColumn<bool> rawDataRetained = GeneratedColumn<bool>(
      'raw_data_retained', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("raw_data_retained" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        chunkId,
        userId,
        date,
        chunkIndex,
        chunkStartTime,
        chunkEndTime,
        timezone,
        compositeScore,
        riskLabel,
        tier1Score,
        tier2Score,
        tier3Score,
        tier4Score,
        tier5Score,
        flagsJson,
        syncStatus,
        rawDataRetained
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'marked_chunks';
  @override
  VerificationContext validateIntegrity(Insertable<MarkedChunk> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('chunk_id')) {
      context.handle(_chunkIdMeta,
          chunkId.isAcceptableOrUnknown(data['chunk_id']!, _chunkIdMeta));
    } else if (isInserting) {
      context.missing(_chunkIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('chunk_index')) {
      context.handle(
          _chunkIndexMeta,
          chunkIndex.isAcceptableOrUnknown(
              data['chunk_index']!, _chunkIndexMeta));
    } else if (isInserting) {
      context.missing(_chunkIndexMeta);
    }
    if (data.containsKey('chunk_start_time')) {
      context.handle(
          _chunkStartTimeMeta,
          chunkStartTime.isAcceptableOrUnknown(
              data['chunk_start_time']!, _chunkStartTimeMeta));
    } else if (isInserting) {
      context.missing(_chunkStartTimeMeta);
    }
    if (data.containsKey('chunk_end_time')) {
      context.handle(
          _chunkEndTimeMeta,
          chunkEndTime.isAcceptableOrUnknown(
              data['chunk_end_time']!, _chunkEndTimeMeta));
    } else if (isInserting) {
      context.missing(_chunkEndTimeMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(_timezoneMeta,
          timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta));
    }
    if (data.containsKey('composite_score')) {
      context.handle(
          _compositeScoreMeta,
          compositeScore.isAcceptableOrUnknown(
              data['composite_score']!, _compositeScoreMeta));
    }
    if (data.containsKey('risk_label')) {
      context.handle(_riskLabelMeta,
          riskLabel.isAcceptableOrUnknown(data['risk_label']!, _riskLabelMeta));
    }
    if (data.containsKey('tier1_score')) {
      context.handle(
          _tier1ScoreMeta,
          tier1Score.isAcceptableOrUnknown(
              data['tier1_score']!, _tier1ScoreMeta));
    }
    if (data.containsKey('tier2_score')) {
      context.handle(
          _tier2ScoreMeta,
          tier2Score.isAcceptableOrUnknown(
              data['tier2_score']!, _tier2ScoreMeta));
    }
    if (data.containsKey('tier3_score')) {
      context.handle(
          _tier3ScoreMeta,
          tier3Score.isAcceptableOrUnknown(
              data['tier3_score']!, _tier3ScoreMeta));
    }
    if (data.containsKey('tier4_score')) {
      context.handle(
          _tier4ScoreMeta,
          tier4Score.isAcceptableOrUnknown(
              data['tier4_score']!, _tier4ScoreMeta));
    }
    if (data.containsKey('tier5_score')) {
      context.handle(
          _tier5ScoreMeta,
          tier5Score.isAcceptableOrUnknown(
              data['tier5_score']!, _tier5ScoreMeta));
    }
    if (data.containsKey('flags_json')) {
      context.handle(_flagsJsonMeta,
          flagsJson.isAcceptableOrUnknown(data['flags_json']!, _flagsJsonMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('raw_data_retained')) {
      context.handle(
          _rawDataRetainedMeta,
          rawDataRetained.isAcceptableOrUnknown(
              data['raw_data_retained']!, _rawDataRetainedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MarkedChunk map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MarkedChunk(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      chunkId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}chunk_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      chunkIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chunk_index'])!,
      chunkStartTime: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}chunk_start_time'])!,
      chunkEndTime: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}chunk_end_time'])!,
      timezone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}timezone'])!,
      compositeScore: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}composite_score'])!,
      riskLabel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}risk_label'])!,
      tier1Score: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}tier1_score'])!,
      tier2Score: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}tier2_score'])!,
      tier3Score: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}tier3_score'])!,
      tier4Score: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}tier4_score'])!,
      tier5Score: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}tier5_score'])!,
      flagsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}flags_json'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      rawDataRetained: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}raw_data_retained'])!,
    );
  }

  @override
  $MarkedChunksTable createAlias(String alias) {
    return $MarkedChunksTable(attachedDatabase, alias);
  }
}

class MarkedChunk extends DataClass implements Insertable<MarkedChunk> {
  final int id;
  final String chunkId;
  final String userId;
  final String date;
  final int chunkIndex;
  final DateTime chunkStartTime;
  final DateTime chunkEndTime;
  final String timezone;
  final int compositeScore;
  final String riskLabel;
  final int tier1Score;
  final int tier2Score;
  final int tier3Score;
  final int tier4Score;
  final int tier5Score;
  final String flagsJson;
  final String syncStatus;
  final bool rawDataRetained;
  const MarkedChunk(
      {required this.id,
      required this.chunkId,
      required this.userId,
      required this.date,
      required this.chunkIndex,
      required this.chunkStartTime,
      required this.chunkEndTime,
      required this.timezone,
      required this.compositeScore,
      required this.riskLabel,
      required this.tier1Score,
      required this.tier2Score,
      required this.tier3Score,
      required this.tier4Score,
      required this.tier5Score,
      required this.flagsJson,
      required this.syncStatus,
      required this.rawDataRetained});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['chunk_id'] = Variable<String>(chunkId);
    map['user_id'] = Variable<String>(userId);
    map['date'] = Variable<String>(date);
    map['chunk_index'] = Variable<int>(chunkIndex);
    map['chunk_start_time'] = Variable<DateTime>(chunkStartTime);
    map['chunk_end_time'] = Variable<DateTime>(chunkEndTime);
    map['timezone'] = Variable<String>(timezone);
    map['composite_score'] = Variable<int>(compositeScore);
    map['risk_label'] = Variable<String>(riskLabel);
    map['tier1_score'] = Variable<int>(tier1Score);
    map['tier2_score'] = Variable<int>(tier2Score);
    map['tier3_score'] = Variable<int>(tier3Score);
    map['tier4_score'] = Variable<int>(tier4Score);
    map['tier5_score'] = Variable<int>(tier5Score);
    map['flags_json'] = Variable<String>(flagsJson);
    map['sync_status'] = Variable<String>(syncStatus);
    map['raw_data_retained'] = Variable<bool>(rawDataRetained);
    return map;
  }

  MarkedChunksCompanion toCompanion(bool nullToAbsent) {
    return MarkedChunksCompanion(
      id: Value(id),
      chunkId: Value(chunkId),
      userId: Value(userId),
      date: Value(date),
      chunkIndex: Value(chunkIndex),
      chunkStartTime: Value(chunkStartTime),
      chunkEndTime: Value(chunkEndTime),
      timezone: Value(timezone),
      compositeScore: Value(compositeScore),
      riskLabel: Value(riskLabel),
      tier1Score: Value(tier1Score),
      tier2Score: Value(tier2Score),
      tier3Score: Value(tier3Score),
      tier4Score: Value(tier4Score),
      tier5Score: Value(tier5Score),
      flagsJson: Value(flagsJson),
      syncStatus: Value(syncStatus),
      rawDataRetained: Value(rawDataRetained),
    );
  }

  factory MarkedChunk.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MarkedChunk(
      id: serializer.fromJson<int>(json['id']),
      chunkId: serializer.fromJson<String>(json['chunkId']),
      userId: serializer.fromJson<String>(json['userId']),
      date: serializer.fromJson<String>(json['date']),
      chunkIndex: serializer.fromJson<int>(json['chunkIndex']),
      chunkStartTime: serializer.fromJson<DateTime>(json['chunkStartTime']),
      chunkEndTime: serializer.fromJson<DateTime>(json['chunkEndTime']),
      timezone: serializer.fromJson<String>(json['timezone']),
      compositeScore: serializer.fromJson<int>(json['compositeScore']),
      riskLabel: serializer.fromJson<String>(json['riskLabel']),
      tier1Score: serializer.fromJson<int>(json['tier1Score']),
      tier2Score: serializer.fromJson<int>(json['tier2Score']),
      tier3Score: serializer.fromJson<int>(json['tier3Score']),
      tier4Score: serializer.fromJson<int>(json['tier4Score']),
      tier5Score: serializer.fromJson<int>(json['tier5Score']),
      flagsJson: serializer.fromJson<String>(json['flagsJson']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      rawDataRetained: serializer.fromJson<bool>(json['rawDataRetained']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'chunkId': serializer.toJson<String>(chunkId),
      'userId': serializer.toJson<String>(userId),
      'date': serializer.toJson<String>(date),
      'chunkIndex': serializer.toJson<int>(chunkIndex),
      'chunkStartTime': serializer.toJson<DateTime>(chunkStartTime),
      'chunkEndTime': serializer.toJson<DateTime>(chunkEndTime),
      'timezone': serializer.toJson<String>(timezone),
      'compositeScore': serializer.toJson<int>(compositeScore),
      'riskLabel': serializer.toJson<String>(riskLabel),
      'tier1Score': serializer.toJson<int>(tier1Score),
      'tier2Score': serializer.toJson<int>(tier2Score),
      'tier3Score': serializer.toJson<int>(tier3Score),
      'tier4Score': serializer.toJson<int>(tier4Score),
      'tier5Score': serializer.toJson<int>(tier5Score),
      'flagsJson': serializer.toJson<String>(flagsJson),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'rawDataRetained': serializer.toJson<bool>(rawDataRetained),
    };
  }

  MarkedChunk copyWith(
          {int? id,
          String? chunkId,
          String? userId,
          String? date,
          int? chunkIndex,
          DateTime? chunkStartTime,
          DateTime? chunkEndTime,
          String? timezone,
          int? compositeScore,
          String? riskLabel,
          int? tier1Score,
          int? tier2Score,
          int? tier3Score,
          int? tier4Score,
          int? tier5Score,
          String? flagsJson,
          String? syncStatus,
          bool? rawDataRetained}) =>
      MarkedChunk(
        id: id ?? this.id,
        chunkId: chunkId ?? this.chunkId,
        userId: userId ?? this.userId,
        date: date ?? this.date,
        chunkIndex: chunkIndex ?? this.chunkIndex,
        chunkStartTime: chunkStartTime ?? this.chunkStartTime,
        chunkEndTime: chunkEndTime ?? this.chunkEndTime,
        timezone: timezone ?? this.timezone,
        compositeScore: compositeScore ?? this.compositeScore,
        riskLabel: riskLabel ?? this.riskLabel,
        tier1Score: tier1Score ?? this.tier1Score,
        tier2Score: tier2Score ?? this.tier2Score,
        tier3Score: tier3Score ?? this.tier3Score,
        tier4Score: tier4Score ?? this.tier4Score,
        tier5Score: tier5Score ?? this.tier5Score,
        flagsJson: flagsJson ?? this.flagsJson,
        syncStatus: syncStatus ?? this.syncStatus,
        rawDataRetained: rawDataRetained ?? this.rawDataRetained,
      );
  MarkedChunk copyWithCompanion(MarkedChunksCompanion data) {
    return MarkedChunk(
      id: data.id.present ? data.id.value : this.id,
      chunkId: data.chunkId.present ? data.chunkId.value : this.chunkId,
      userId: data.userId.present ? data.userId.value : this.userId,
      date: data.date.present ? data.date.value : this.date,
      chunkIndex:
          data.chunkIndex.present ? data.chunkIndex.value : this.chunkIndex,
      chunkStartTime: data.chunkStartTime.present
          ? data.chunkStartTime.value
          : this.chunkStartTime,
      chunkEndTime: data.chunkEndTime.present
          ? data.chunkEndTime.value
          : this.chunkEndTime,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      compositeScore: data.compositeScore.present
          ? data.compositeScore.value
          : this.compositeScore,
      riskLabel: data.riskLabel.present ? data.riskLabel.value : this.riskLabel,
      tier1Score:
          data.tier1Score.present ? data.tier1Score.value : this.tier1Score,
      tier2Score:
          data.tier2Score.present ? data.tier2Score.value : this.tier2Score,
      tier3Score:
          data.tier3Score.present ? data.tier3Score.value : this.tier3Score,
      tier4Score:
          data.tier4Score.present ? data.tier4Score.value : this.tier4Score,
      tier5Score:
          data.tier5Score.present ? data.tier5Score.value : this.tier5Score,
      flagsJson: data.flagsJson.present ? data.flagsJson.value : this.flagsJson,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      rawDataRetained: data.rawDataRetained.present
          ? data.rawDataRetained.value
          : this.rawDataRetained,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MarkedChunk(')
          ..write('id: $id, ')
          ..write('chunkId: $chunkId, ')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('chunkIndex: $chunkIndex, ')
          ..write('chunkStartTime: $chunkStartTime, ')
          ..write('chunkEndTime: $chunkEndTime, ')
          ..write('timezone: $timezone, ')
          ..write('compositeScore: $compositeScore, ')
          ..write('riskLabel: $riskLabel, ')
          ..write('tier1Score: $tier1Score, ')
          ..write('tier2Score: $tier2Score, ')
          ..write('tier3Score: $tier3Score, ')
          ..write('tier4Score: $tier4Score, ')
          ..write('tier5Score: $tier5Score, ')
          ..write('flagsJson: $flagsJson, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rawDataRetained: $rawDataRetained')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      chunkId,
      userId,
      date,
      chunkIndex,
      chunkStartTime,
      chunkEndTime,
      timezone,
      compositeScore,
      riskLabel,
      tier1Score,
      tier2Score,
      tier3Score,
      tier4Score,
      tier5Score,
      flagsJson,
      syncStatus,
      rawDataRetained);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MarkedChunk &&
          other.id == this.id &&
          other.chunkId == this.chunkId &&
          other.userId == this.userId &&
          other.date == this.date &&
          other.chunkIndex == this.chunkIndex &&
          other.chunkStartTime == this.chunkStartTime &&
          other.chunkEndTime == this.chunkEndTime &&
          other.timezone == this.timezone &&
          other.compositeScore == this.compositeScore &&
          other.riskLabel == this.riskLabel &&
          other.tier1Score == this.tier1Score &&
          other.tier2Score == this.tier2Score &&
          other.tier3Score == this.tier3Score &&
          other.tier4Score == this.tier4Score &&
          other.tier5Score == this.tier5Score &&
          other.flagsJson == this.flagsJson &&
          other.syncStatus == this.syncStatus &&
          other.rawDataRetained == this.rawDataRetained);
}

class MarkedChunksCompanion extends UpdateCompanion<MarkedChunk> {
  final Value<int> id;
  final Value<String> chunkId;
  final Value<String> userId;
  final Value<String> date;
  final Value<int> chunkIndex;
  final Value<DateTime> chunkStartTime;
  final Value<DateTime> chunkEndTime;
  final Value<String> timezone;
  final Value<int> compositeScore;
  final Value<String> riskLabel;
  final Value<int> tier1Score;
  final Value<int> tier2Score;
  final Value<int> tier3Score;
  final Value<int> tier4Score;
  final Value<int> tier5Score;
  final Value<String> flagsJson;
  final Value<String> syncStatus;
  final Value<bool> rawDataRetained;
  const MarkedChunksCompanion({
    this.id = const Value.absent(),
    this.chunkId = const Value.absent(),
    this.userId = const Value.absent(),
    this.date = const Value.absent(),
    this.chunkIndex = const Value.absent(),
    this.chunkStartTime = const Value.absent(),
    this.chunkEndTime = const Value.absent(),
    this.timezone = const Value.absent(),
    this.compositeScore = const Value.absent(),
    this.riskLabel = const Value.absent(),
    this.tier1Score = const Value.absent(),
    this.tier2Score = const Value.absent(),
    this.tier3Score = const Value.absent(),
    this.tier4Score = const Value.absent(),
    this.tier5Score = const Value.absent(),
    this.flagsJson = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rawDataRetained = const Value.absent(),
  });
  MarkedChunksCompanion.insert({
    this.id = const Value.absent(),
    required String chunkId,
    required String userId,
    required String date,
    required int chunkIndex,
    required DateTime chunkStartTime,
    required DateTime chunkEndTime,
    this.timezone = const Value.absent(),
    this.compositeScore = const Value.absent(),
    this.riskLabel = const Value.absent(),
    this.tier1Score = const Value.absent(),
    this.tier2Score = const Value.absent(),
    this.tier3Score = const Value.absent(),
    this.tier4Score = const Value.absent(),
    this.tier5Score = const Value.absent(),
    this.flagsJson = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rawDataRetained = const Value.absent(),
  })  : chunkId = Value(chunkId),
        userId = Value(userId),
        date = Value(date),
        chunkIndex = Value(chunkIndex),
        chunkStartTime = Value(chunkStartTime),
        chunkEndTime = Value(chunkEndTime);
  static Insertable<MarkedChunk> custom({
    Expression<int>? id,
    Expression<String>? chunkId,
    Expression<String>? userId,
    Expression<String>? date,
    Expression<int>? chunkIndex,
    Expression<DateTime>? chunkStartTime,
    Expression<DateTime>? chunkEndTime,
    Expression<String>? timezone,
    Expression<int>? compositeScore,
    Expression<String>? riskLabel,
    Expression<int>? tier1Score,
    Expression<int>? tier2Score,
    Expression<int>? tier3Score,
    Expression<int>? tier4Score,
    Expression<int>? tier5Score,
    Expression<String>? flagsJson,
    Expression<String>? syncStatus,
    Expression<bool>? rawDataRetained,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chunkId != null) 'chunk_id': chunkId,
      if (userId != null) 'user_id': userId,
      if (date != null) 'date': date,
      if (chunkIndex != null) 'chunk_index': chunkIndex,
      if (chunkStartTime != null) 'chunk_start_time': chunkStartTime,
      if (chunkEndTime != null) 'chunk_end_time': chunkEndTime,
      if (timezone != null) 'timezone': timezone,
      if (compositeScore != null) 'composite_score': compositeScore,
      if (riskLabel != null) 'risk_label': riskLabel,
      if (tier1Score != null) 'tier1_score': tier1Score,
      if (tier2Score != null) 'tier2_score': tier2Score,
      if (tier3Score != null) 'tier3_score': tier3Score,
      if (tier4Score != null) 'tier4_score': tier4Score,
      if (tier5Score != null) 'tier5_score': tier5Score,
      if (flagsJson != null) 'flags_json': flagsJson,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rawDataRetained != null) 'raw_data_retained': rawDataRetained,
    });
  }

  MarkedChunksCompanion copyWith(
      {Value<int>? id,
      Value<String>? chunkId,
      Value<String>? userId,
      Value<String>? date,
      Value<int>? chunkIndex,
      Value<DateTime>? chunkStartTime,
      Value<DateTime>? chunkEndTime,
      Value<String>? timezone,
      Value<int>? compositeScore,
      Value<String>? riskLabel,
      Value<int>? tier1Score,
      Value<int>? tier2Score,
      Value<int>? tier3Score,
      Value<int>? tier4Score,
      Value<int>? tier5Score,
      Value<String>? flagsJson,
      Value<String>? syncStatus,
      Value<bool>? rawDataRetained}) {
    return MarkedChunksCompanion(
      id: id ?? this.id,
      chunkId: chunkId ?? this.chunkId,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      chunkIndex: chunkIndex ?? this.chunkIndex,
      chunkStartTime: chunkStartTime ?? this.chunkStartTime,
      chunkEndTime: chunkEndTime ?? this.chunkEndTime,
      timezone: timezone ?? this.timezone,
      compositeScore: compositeScore ?? this.compositeScore,
      riskLabel: riskLabel ?? this.riskLabel,
      tier1Score: tier1Score ?? this.tier1Score,
      tier2Score: tier2Score ?? this.tier2Score,
      tier3Score: tier3Score ?? this.tier3Score,
      tier4Score: tier4Score ?? this.tier4Score,
      tier5Score: tier5Score ?? this.tier5Score,
      flagsJson: flagsJson ?? this.flagsJson,
      syncStatus: syncStatus ?? this.syncStatus,
      rawDataRetained: rawDataRetained ?? this.rawDataRetained,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (chunkId.present) {
      map['chunk_id'] = Variable<String>(chunkId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (chunkIndex.present) {
      map['chunk_index'] = Variable<int>(chunkIndex.value);
    }
    if (chunkStartTime.present) {
      map['chunk_start_time'] = Variable<DateTime>(chunkStartTime.value);
    }
    if (chunkEndTime.present) {
      map['chunk_end_time'] = Variable<DateTime>(chunkEndTime.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (compositeScore.present) {
      map['composite_score'] = Variable<int>(compositeScore.value);
    }
    if (riskLabel.present) {
      map['risk_label'] = Variable<String>(riskLabel.value);
    }
    if (tier1Score.present) {
      map['tier1_score'] = Variable<int>(tier1Score.value);
    }
    if (tier2Score.present) {
      map['tier2_score'] = Variable<int>(tier2Score.value);
    }
    if (tier3Score.present) {
      map['tier3_score'] = Variable<int>(tier3Score.value);
    }
    if (tier4Score.present) {
      map['tier4_score'] = Variable<int>(tier4Score.value);
    }
    if (tier5Score.present) {
      map['tier5_score'] = Variable<int>(tier5Score.value);
    }
    if (flagsJson.present) {
      map['flags_json'] = Variable<String>(flagsJson.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rawDataRetained.present) {
      map['raw_data_retained'] = Variable<bool>(rawDataRetained.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MarkedChunksCompanion(')
          ..write('id: $id, ')
          ..write('chunkId: $chunkId, ')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('chunkIndex: $chunkIndex, ')
          ..write('chunkStartTime: $chunkStartTime, ')
          ..write('chunkEndTime: $chunkEndTime, ')
          ..write('timezone: $timezone, ')
          ..write('compositeScore: $compositeScore, ')
          ..write('riskLabel: $riskLabel, ')
          ..write('tier1Score: $tier1Score, ')
          ..write('tier2Score: $tier2Score, ')
          ..write('tier3Score: $tier3Score, ')
          ..write('tier4Score: $tier4Score, ')
          ..write('tier5Score: $tier5Score, ')
          ..write('flagsJson: $flagsJson, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rawDataRetained: $rawDataRetained')
          ..write(')'))
        .toString();
  }
}

class $SyncQueueTable extends SyncQueue
    with TableInfo<$SyncQueueTable, SyncQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _chunkIdMeta =
      const VerificationMeta('chunkId');
  @override
  late final GeneratedColumn<String> chunkId = GeneratedColumn<String>(
      'chunk_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _chunkTypeMeta =
      const VerificationMeta('chunkType');
  @override
  late final GeneratedColumn<String> chunkType = GeneratedColumn<String>(
      'chunk_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _lastAttemptAtMeta =
      const VerificationMeta('lastAttemptAt');
  @override
  late final GeneratedColumn<DateTime> lastAttemptAt =
      GeneratedColumn<DateTime>('last_attempt_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _errorMessageMeta =
      const VerificationMeta('errorMessage');
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
      'error_message', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _hmacSignatureMeta =
      const VerificationMeta('hmacSignature');
  @override
  late final GeneratedColumn<String> hmacSignature = GeneratedColumn<String>(
      'hmac_signature', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        chunkId,
        chunkType,
        payloadJson,
        status,
        retryCount,
        createdAt,
        lastAttemptAt,
        errorMessage,
        hmacSignature
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queue';
  @override
  VerificationContext validateIntegrity(Insertable<SyncQueueData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('chunk_id')) {
      context.handle(_chunkIdMeta,
          chunkId.isAcceptableOrUnknown(data['chunk_id']!, _chunkIdMeta));
    } else if (isInserting) {
      context.missing(_chunkIdMeta);
    }
    if (data.containsKey('chunk_type')) {
      context.handle(_chunkTypeMeta,
          chunkType.isAcceptableOrUnknown(data['chunk_type']!, _chunkTypeMeta));
    } else if (isInserting) {
      context.missing(_chunkTypeMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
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
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('last_attempt_at')) {
      context.handle(
          _lastAttemptAtMeta,
          lastAttemptAt.isAcceptableOrUnknown(
              data['last_attempt_at']!, _lastAttemptAtMeta));
    }
    if (data.containsKey('error_message')) {
      context.handle(
          _errorMessageMeta,
          errorMessage.isAcceptableOrUnknown(
              data['error_message']!, _errorMessageMeta));
    }
    if (data.containsKey('hmac_signature')) {
      context.handle(
          _hmacSignatureMeta,
          hmacSignature.isAcceptableOrUnknown(
              data['hmac_signature']!, _hmacSignatureMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueueData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      chunkId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}chunk_id'])!,
      chunkType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}chunk_type'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      lastAttemptAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_attempt_at']),
      errorMessage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}error_message']),
      hmacSignature: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hmac_signature']),
    );
  }

  @override
  $SyncQueueTable createAlias(String alias) {
    return $SyncQueueTable(attachedDatabase, alias);
  }
}

class SyncQueueData extends DataClass implements Insertable<SyncQueueData> {
  final int id;
  final String chunkId;
  final String chunkType;
  final String payloadJson;
  final String status;
  final int retryCount;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;
  final String? errorMessage;
  final String? hmacSignature;
  const SyncQueueData(
      {required this.id,
      required this.chunkId,
      required this.chunkType,
      required this.payloadJson,
      required this.status,
      required this.retryCount,
      required this.createdAt,
      this.lastAttemptAt,
      this.errorMessage,
      this.hmacSignature});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['chunk_id'] = Variable<String>(chunkId);
    map['chunk_type'] = Variable<String>(chunkType);
    map['payload_json'] = Variable<String>(payloadJson);
    map['status'] = Variable<String>(status);
    map['retry_count'] = Variable<int>(retryCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt);
    }
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    if (!nullToAbsent || hmacSignature != null) {
      map['hmac_signature'] = Variable<String>(hmacSignature);
    }
    return map;
  }

  SyncQueueCompanion toCompanion(bool nullToAbsent) {
    return SyncQueueCompanion(
      id: Value(id),
      chunkId: Value(chunkId),
      chunkType: Value(chunkType),
      payloadJson: Value(payloadJson),
      status: Value(status),
      retryCount: Value(retryCount),
      createdAt: Value(createdAt),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      hmacSignature: hmacSignature == null && nullToAbsent
          ? const Value.absent()
          : Value(hmacSignature),
    );
  }

  factory SyncQueueData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueueData(
      id: serializer.fromJson<int>(json['id']),
      chunkId: serializer.fromJson<String>(json['chunkId']),
      chunkType: serializer.fromJson<String>(json['chunkType']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      status: serializer.fromJson<String>(json['status']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastAttemptAt: serializer.fromJson<DateTime?>(json['lastAttemptAt']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      hmacSignature: serializer.fromJson<String?>(json['hmacSignature']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'chunkId': serializer.toJson<String>(chunkId),
      'chunkType': serializer.toJson<String>(chunkType),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'status': serializer.toJson<String>(status),
      'retryCount': serializer.toJson<int>(retryCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastAttemptAt': serializer.toJson<DateTime?>(lastAttemptAt),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'hmacSignature': serializer.toJson<String?>(hmacSignature),
    };
  }

  SyncQueueData copyWith(
          {int? id,
          String? chunkId,
          String? chunkType,
          String? payloadJson,
          String? status,
          int? retryCount,
          DateTime? createdAt,
          Value<DateTime?> lastAttemptAt = const Value.absent(),
          Value<String?> errorMessage = const Value.absent(),
          Value<String?> hmacSignature = const Value.absent()}) =>
      SyncQueueData(
        id: id ?? this.id,
        chunkId: chunkId ?? this.chunkId,
        chunkType: chunkType ?? this.chunkType,
        payloadJson: payloadJson ?? this.payloadJson,
        status: status ?? this.status,
        retryCount: retryCount ?? this.retryCount,
        createdAt: createdAt ?? this.createdAt,
        lastAttemptAt:
            lastAttemptAt.present ? lastAttemptAt.value : this.lastAttemptAt,
        errorMessage:
            errorMessage.present ? errorMessage.value : this.errorMessage,
        hmacSignature:
            hmacSignature.present ? hmacSignature.value : this.hmacSignature,
      );
  SyncQueueData copyWithCompanion(SyncQueueCompanion data) {
    return SyncQueueData(
      id: data.id.present ? data.id.value : this.id,
      chunkId: data.chunkId.present ? data.chunkId.value : this.chunkId,
      chunkType: data.chunkType.present ? data.chunkType.value : this.chunkType,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      status: data.status.present ? data.status.value : this.status,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      hmacSignature: data.hmacSignature.present
          ? data.hmacSignature.value
          : this.hmacSignature,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueData(')
          ..write('id: $id, ')
          ..write('chunkId: $chunkId, ')
          ..write('chunkType: $chunkType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('hmacSignature: $hmacSignature')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, chunkId, chunkType, payloadJson, status,
      retryCount, createdAt, lastAttemptAt, errorMessage, hmacSignature);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueueData &&
          other.id == this.id &&
          other.chunkId == this.chunkId &&
          other.chunkType == this.chunkType &&
          other.payloadJson == this.payloadJson &&
          other.status == this.status &&
          other.retryCount == this.retryCount &&
          other.createdAt == this.createdAt &&
          other.lastAttemptAt == this.lastAttemptAt &&
          other.errorMessage == this.errorMessage &&
          other.hmacSignature == this.hmacSignature);
}

class SyncQueueCompanion extends UpdateCompanion<SyncQueueData> {
  final Value<int> id;
  final Value<String> chunkId;
  final Value<String> chunkType;
  final Value<String> payloadJson;
  final Value<String> status;
  final Value<int> retryCount;
  final Value<DateTime> createdAt;
  final Value<DateTime?> lastAttemptAt;
  final Value<String?> errorMessage;
  final Value<String?> hmacSignature;
  const SyncQueueCompanion({
    this.id = const Value.absent(),
    this.chunkId = const Value.absent(),
    this.chunkType = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.hmacSignature = const Value.absent(),
  });
  SyncQueueCompanion.insert({
    this.id = const Value.absent(),
    required String chunkId,
    required String chunkType,
    required String payloadJson,
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.hmacSignature = const Value.absent(),
  })  : chunkId = Value(chunkId),
        chunkType = Value(chunkType),
        payloadJson = Value(payloadJson);
  static Insertable<SyncQueueData> custom({
    Expression<int>? id,
    Expression<String>? chunkId,
    Expression<String>? chunkType,
    Expression<String>? payloadJson,
    Expression<String>? status,
    Expression<int>? retryCount,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastAttemptAt,
    Expression<String>? errorMessage,
    Expression<String>? hmacSignature,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chunkId != null) 'chunk_id': chunkId,
      if (chunkType != null) 'chunk_type': chunkType,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (status != null) 'status': status,
      if (retryCount != null) 'retry_count': retryCount,
      if (createdAt != null) 'created_at': createdAt,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (errorMessage != null) 'error_message': errorMessage,
      if (hmacSignature != null) 'hmac_signature': hmacSignature,
    });
  }

  SyncQueueCompanion copyWith(
      {Value<int>? id,
      Value<String>? chunkId,
      Value<String>? chunkType,
      Value<String>? payloadJson,
      Value<String>? status,
      Value<int>? retryCount,
      Value<DateTime>? createdAt,
      Value<DateTime?>? lastAttemptAt,
      Value<String?>? errorMessage,
      Value<String?>? hmacSignature}) {
    return SyncQueueCompanion(
      id: id ?? this.id,
      chunkId: chunkId ?? this.chunkId,
      chunkType: chunkType ?? this.chunkType,
      payloadJson: payloadJson ?? this.payloadJson,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      errorMessage: errorMessage ?? this.errorMessage,
      hmacSignature: hmacSignature ?? this.hmacSignature,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (chunkId.present) {
      map['chunk_id'] = Variable<String>(chunkId.value);
    }
    if (chunkType.present) {
      map['chunk_type'] = Variable<String>(chunkType.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (hmacSignature.present) {
      map['hmac_signature'] = Variable<String>(hmacSignature.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueCompanion(')
          ..write('id: $id, ')
          ..write('chunkId: $chunkId, ')
          ..write('chunkType: $chunkType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('hmacSignature: $hmacSignature')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $RawChunksTable rawChunks = $RawChunksTable(this);
  late final $MarkedChunksTable markedChunks = $MarkedChunksTable(this);
  late final $SyncQueueTable syncQueue = $SyncQueueTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [rawChunks, markedChunks, syncQueue];
}

typedef $$RawChunksTableCreateCompanionBuilder = RawChunksCompanion Function({
  Value<int> id,
  required String chunkId,
  required String userId,
  required String date,
  required int chunkIndex,
  required DateTime chunkStartTime,
  required DateTime chunkEndTime,
  Value<String> timezone,
  Value<String?> healthDataJson,
  Value<String?> sensorDataJson,
  Value<String?> gpsDataJson,
  Value<String?> activityDataJson,
  Value<String?> deviceInfoJson,
  Value<String> dataSources,
  Value<DateTime> receivedAt,
  Value<String> syncStatus,
  Value<String?> hmacSignature,
});
typedef $$RawChunksTableUpdateCompanionBuilder = RawChunksCompanion Function({
  Value<int> id,
  Value<String> chunkId,
  Value<String> userId,
  Value<String> date,
  Value<int> chunkIndex,
  Value<DateTime> chunkStartTime,
  Value<DateTime> chunkEndTime,
  Value<String> timezone,
  Value<String?> healthDataJson,
  Value<String?> sensorDataJson,
  Value<String?> gpsDataJson,
  Value<String?> activityDataJson,
  Value<String?> deviceInfoJson,
  Value<String> dataSources,
  Value<DateTime> receivedAt,
  Value<String> syncStatus,
  Value<String?> hmacSignature,
});

class $$RawChunksTableFilterComposer
    extends Composer<_$AppDatabase, $RawChunksTable> {
  $$RawChunksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chunkId => $composableBuilder(
      column: $table.chunkId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chunkIndex => $composableBuilder(
      column: $table.chunkIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get chunkStartTime => $composableBuilder(
      column: $table.chunkStartTime,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get chunkEndTime => $composableBuilder(
      column: $table.chunkEndTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get timezone => $composableBuilder(
      column: $table.timezone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get healthDataJson => $composableBuilder(
      column: $table.healthDataJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sensorDataJson => $composableBuilder(
      column: $table.sensorDataJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gpsDataJson => $composableBuilder(
      column: $table.gpsDataJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get activityDataJson => $composableBuilder(
      column: $table.activityDataJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceInfoJson => $composableBuilder(
      column: $table.deviceInfoJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dataSources => $composableBuilder(
      column: $table.dataSources, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get receivedAt => $composableBuilder(
      column: $table.receivedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hmacSignature => $composableBuilder(
      column: $table.hmacSignature, builder: (column) => ColumnFilters(column));
}

class $$RawChunksTableOrderingComposer
    extends Composer<_$AppDatabase, $RawChunksTable> {
  $$RawChunksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chunkId => $composableBuilder(
      column: $table.chunkId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chunkIndex => $composableBuilder(
      column: $table.chunkIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get chunkStartTime => $composableBuilder(
      column: $table.chunkStartTime,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get chunkEndTime => $composableBuilder(
      column: $table.chunkEndTime,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get timezone => $composableBuilder(
      column: $table.timezone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get healthDataJson => $composableBuilder(
      column: $table.healthDataJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sensorDataJson => $composableBuilder(
      column: $table.sensorDataJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gpsDataJson => $composableBuilder(
      column: $table.gpsDataJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get activityDataJson => $composableBuilder(
      column: $table.activityDataJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceInfoJson => $composableBuilder(
      column: $table.deviceInfoJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dataSources => $composableBuilder(
      column: $table.dataSources, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get receivedAt => $composableBuilder(
      column: $table.receivedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hmacSignature => $composableBuilder(
      column: $table.hmacSignature,
      builder: (column) => ColumnOrderings(column));
}

class $$RawChunksTableAnnotationComposer
    extends Composer<_$AppDatabase, $RawChunksTable> {
  $$RawChunksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chunkId =>
      $composableBuilder(column: $table.chunkId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get chunkIndex => $composableBuilder(
      column: $table.chunkIndex, builder: (column) => column);

  GeneratedColumn<DateTime> get chunkStartTime => $composableBuilder(
      column: $table.chunkStartTime, builder: (column) => column);

  GeneratedColumn<DateTime> get chunkEndTime => $composableBuilder(
      column: $table.chunkEndTime, builder: (column) => column);

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get healthDataJson => $composableBuilder(
      column: $table.healthDataJson, builder: (column) => column);

  GeneratedColumn<String> get sensorDataJson => $composableBuilder(
      column: $table.sensorDataJson, builder: (column) => column);

  GeneratedColumn<String> get gpsDataJson => $composableBuilder(
      column: $table.gpsDataJson, builder: (column) => column);

  GeneratedColumn<String> get activityDataJson => $composableBuilder(
      column: $table.activityDataJson, builder: (column) => column);

  GeneratedColumn<String> get deviceInfoJson => $composableBuilder(
      column: $table.deviceInfoJson, builder: (column) => column);

  GeneratedColumn<String> get dataSources => $composableBuilder(
      column: $table.dataSources, builder: (column) => column);

  GeneratedColumn<DateTime> get receivedAt => $composableBuilder(
      column: $table.receivedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<String> get hmacSignature => $composableBuilder(
      column: $table.hmacSignature, builder: (column) => column);
}

class $$RawChunksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RawChunksTable,
    RawChunk,
    $$RawChunksTableFilterComposer,
    $$RawChunksTableOrderingComposer,
    $$RawChunksTableAnnotationComposer,
    $$RawChunksTableCreateCompanionBuilder,
    $$RawChunksTableUpdateCompanionBuilder,
    (RawChunk, BaseReferences<_$AppDatabase, $RawChunksTable, RawChunk>),
    RawChunk,
    PrefetchHooks Function()> {
  $$RawChunksTableTableManager(_$AppDatabase db, $RawChunksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RawChunksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RawChunksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RawChunksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> chunkId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<int> chunkIndex = const Value.absent(),
            Value<DateTime> chunkStartTime = const Value.absent(),
            Value<DateTime> chunkEndTime = const Value.absent(),
            Value<String> timezone = const Value.absent(),
            Value<String?> healthDataJson = const Value.absent(),
            Value<String?> sensorDataJson = const Value.absent(),
            Value<String?> gpsDataJson = const Value.absent(),
            Value<String?> activityDataJson = const Value.absent(),
            Value<String?> deviceInfoJson = const Value.absent(),
            Value<String> dataSources = const Value.absent(),
            Value<DateTime> receivedAt = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<String?> hmacSignature = const Value.absent(),
          }) =>
              RawChunksCompanion(
            id: id,
            chunkId: chunkId,
            userId: userId,
            date: date,
            chunkIndex: chunkIndex,
            chunkStartTime: chunkStartTime,
            chunkEndTime: chunkEndTime,
            timezone: timezone,
            healthDataJson: healthDataJson,
            sensorDataJson: sensorDataJson,
            gpsDataJson: gpsDataJson,
            activityDataJson: activityDataJson,
            deviceInfoJson: deviceInfoJson,
            dataSources: dataSources,
            receivedAt: receivedAt,
            syncStatus: syncStatus,
            hmacSignature: hmacSignature,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String chunkId,
            required String userId,
            required String date,
            required int chunkIndex,
            required DateTime chunkStartTime,
            required DateTime chunkEndTime,
            Value<String> timezone = const Value.absent(),
            Value<String?> healthDataJson = const Value.absent(),
            Value<String?> sensorDataJson = const Value.absent(),
            Value<String?> gpsDataJson = const Value.absent(),
            Value<String?> activityDataJson = const Value.absent(),
            Value<String?> deviceInfoJson = const Value.absent(),
            Value<String> dataSources = const Value.absent(),
            Value<DateTime> receivedAt = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<String?> hmacSignature = const Value.absent(),
          }) =>
              RawChunksCompanion.insert(
            id: id,
            chunkId: chunkId,
            userId: userId,
            date: date,
            chunkIndex: chunkIndex,
            chunkStartTime: chunkStartTime,
            chunkEndTime: chunkEndTime,
            timezone: timezone,
            healthDataJson: healthDataJson,
            sensorDataJson: sensorDataJson,
            gpsDataJson: gpsDataJson,
            activityDataJson: activityDataJson,
            deviceInfoJson: deviceInfoJson,
            dataSources: dataSources,
            receivedAt: receivedAt,
            syncStatus: syncStatus,
            hmacSignature: hmacSignature,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RawChunksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RawChunksTable,
    RawChunk,
    $$RawChunksTableFilterComposer,
    $$RawChunksTableOrderingComposer,
    $$RawChunksTableAnnotationComposer,
    $$RawChunksTableCreateCompanionBuilder,
    $$RawChunksTableUpdateCompanionBuilder,
    (RawChunk, BaseReferences<_$AppDatabase, $RawChunksTable, RawChunk>),
    RawChunk,
    PrefetchHooks Function()>;
typedef $$MarkedChunksTableCreateCompanionBuilder = MarkedChunksCompanion
    Function({
  Value<int> id,
  required String chunkId,
  required String userId,
  required String date,
  required int chunkIndex,
  required DateTime chunkStartTime,
  required DateTime chunkEndTime,
  Value<String> timezone,
  Value<int> compositeScore,
  Value<String> riskLabel,
  Value<int> tier1Score,
  Value<int> tier2Score,
  Value<int> tier3Score,
  Value<int> tier4Score,
  Value<int> tier5Score,
  Value<String> flagsJson,
  Value<String> syncStatus,
  Value<bool> rawDataRetained,
});
typedef $$MarkedChunksTableUpdateCompanionBuilder = MarkedChunksCompanion
    Function({
  Value<int> id,
  Value<String> chunkId,
  Value<String> userId,
  Value<String> date,
  Value<int> chunkIndex,
  Value<DateTime> chunkStartTime,
  Value<DateTime> chunkEndTime,
  Value<String> timezone,
  Value<int> compositeScore,
  Value<String> riskLabel,
  Value<int> tier1Score,
  Value<int> tier2Score,
  Value<int> tier3Score,
  Value<int> tier4Score,
  Value<int> tier5Score,
  Value<String> flagsJson,
  Value<String> syncStatus,
  Value<bool> rawDataRetained,
});

class $$MarkedChunksTableFilterComposer
    extends Composer<_$AppDatabase, $MarkedChunksTable> {
  $$MarkedChunksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chunkId => $composableBuilder(
      column: $table.chunkId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chunkIndex => $composableBuilder(
      column: $table.chunkIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get chunkStartTime => $composableBuilder(
      column: $table.chunkStartTime,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get chunkEndTime => $composableBuilder(
      column: $table.chunkEndTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get timezone => $composableBuilder(
      column: $table.timezone, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get compositeScore => $composableBuilder(
      column: $table.compositeScore,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get riskLabel => $composableBuilder(
      column: $table.riskLabel, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get tier1Score => $composableBuilder(
      column: $table.tier1Score, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get tier2Score => $composableBuilder(
      column: $table.tier2Score, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get tier3Score => $composableBuilder(
      column: $table.tier3Score, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get tier4Score => $composableBuilder(
      column: $table.tier4Score, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get tier5Score => $composableBuilder(
      column: $table.tier5Score, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get flagsJson => $composableBuilder(
      column: $table.flagsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get rawDataRetained => $composableBuilder(
      column: $table.rawDataRetained,
      builder: (column) => ColumnFilters(column));
}

class $$MarkedChunksTableOrderingComposer
    extends Composer<_$AppDatabase, $MarkedChunksTable> {
  $$MarkedChunksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chunkId => $composableBuilder(
      column: $table.chunkId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chunkIndex => $composableBuilder(
      column: $table.chunkIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get chunkStartTime => $composableBuilder(
      column: $table.chunkStartTime,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get chunkEndTime => $composableBuilder(
      column: $table.chunkEndTime,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get timezone => $composableBuilder(
      column: $table.timezone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get compositeScore => $composableBuilder(
      column: $table.compositeScore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get riskLabel => $composableBuilder(
      column: $table.riskLabel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tier1Score => $composableBuilder(
      column: $table.tier1Score, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tier2Score => $composableBuilder(
      column: $table.tier2Score, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tier3Score => $composableBuilder(
      column: $table.tier3Score, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tier4Score => $composableBuilder(
      column: $table.tier4Score, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tier5Score => $composableBuilder(
      column: $table.tier5Score, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get flagsJson => $composableBuilder(
      column: $table.flagsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get rawDataRetained => $composableBuilder(
      column: $table.rawDataRetained,
      builder: (column) => ColumnOrderings(column));
}

class $$MarkedChunksTableAnnotationComposer
    extends Composer<_$AppDatabase, $MarkedChunksTable> {
  $$MarkedChunksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chunkId =>
      $composableBuilder(column: $table.chunkId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get chunkIndex => $composableBuilder(
      column: $table.chunkIndex, builder: (column) => column);

  GeneratedColumn<DateTime> get chunkStartTime => $composableBuilder(
      column: $table.chunkStartTime, builder: (column) => column);

  GeneratedColumn<DateTime> get chunkEndTime => $composableBuilder(
      column: $table.chunkEndTime, builder: (column) => column);

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<int> get compositeScore => $composableBuilder(
      column: $table.compositeScore, builder: (column) => column);

  GeneratedColumn<String> get riskLabel =>
      $composableBuilder(column: $table.riskLabel, builder: (column) => column);

  GeneratedColumn<int> get tier1Score => $composableBuilder(
      column: $table.tier1Score, builder: (column) => column);

  GeneratedColumn<int> get tier2Score => $composableBuilder(
      column: $table.tier2Score, builder: (column) => column);

  GeneratedColumn<int> get tier3Score => $composableBuilder(
      column: $table.tier3Score, builder: (column) => column);

  GeneratedColumn<int> get tier4Score => $composableBuilder(
      column: $table.tier4Score, builder: (column) => column);

  GeneratedColumn<int> get tier5Score => $composableBuilder(
      column: $table.tier5Score, builder: (column) => column);

  GeneratedColumn<String> get flagsJson =>
      $composableBuilder(column: $table.flagsJson, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<bool> get rawDataRetained => $composableBuilder(
      column: $table.rawDataRetained, builder: (column) => column);
}

class $$MarkedChunksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MarkedChunksTable,
    MarkedChunk,
    $$MarkedChunksTableFilterComposer,
    $$MarkedChunksTableOrderingComposer,
    $$MarkedChunksTableAnnotationComposer,
    $$MarkedChunksTableCreateCompanionBuilder,
    $$MarkedChunksTableUpdateCompanionBuilder,
    (
      MarkedChunk,
      BaseReferences<_$AppDatabase, $MarkedChunksTable, MarkedChunk>
    ),
    MarkedChunk,
    PrefetchHooks Function()> {
  $$MarkedChunksTableTableManager(_$AppDatabase db, $MarkedChunksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MarkedChunksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MarkedChunksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MarkedChunksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> chunkId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<int> chunkIndex = const Value.absent(),
            Value<DateTime> chunkStartTime = const Value.absent(),
            Value<DateTime> chunkEndTime = const Value.absent(),
            Value<String> timezone = const Value.absent(),
            Value<int> compositeScore = const Value.absent(),
            Value<String> riskLabel = const Value.absent(),
            Value<int> tier1Score = const Value.absent(),
            Value<int> tier2Score = const Value.absent(),
            Value<int> tier3Score = const Value.absent(),
            Value<int> tier4Score = const Value.absent(),
            Value<int> tier5Score = const Value.absent(),
            Value<String> flagsJson = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<bool> rawDataRetained = const Value.absent(),
          }) =>
              MarkedChunksCompanion(
            id: id,
            chunkId: chunkId,
            userId: userId,
            date: date,
            chunkIndex: chunkIndex,
            chunkStartTime: chunkStartTime,
            chunkEndTime: chunkEndTime,
            timezone: timezone,
            compositeScore: compositeScore,
            riskLabel: riskLabel,
            tier1Score: tier1Score,
            tier2Score: tier2Score,
            tier3Score: tier3Score,
            tier4Score: tier4Score,
            tier5Score: tier5Score,
            flagsJson: flagsJson,
            syncStatus: syncStatus,
            rawDataRetained: rawDataRetained,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String chunkId,
            required String userId,
            required String date,
            required int chunkIndex,
            required DateTime chunkStartTime,
            required DateTime chunkEndTime,
            Value<String> timezone = const Value.absent(),
            Value<int> compositeScore = const Value.absent(),
            Value<String> riskLabel = const Value.absent(),
            Value<int> tier1Score = const Value.absent(),
            Value<int> tier2Score = const Value.absent(),
            Value<int> tier3Score = const Value.absent(),
            Value<int> tier4Score = const Value.absent(),
            Value<int> tier5Score = const Value.absent(),
            Value<String> flagsJson = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<bool> rawDataRetained = const Value.absent(),
          }) =>
              MarkedChunksCompanion.insert(
            id: id,
            chunkId: chunkId,
            userId: userId,
            date: date,
            chunkIndex: chunkIndex,
            chunkStartTime: chunkStartTime,
            chunkEndTime: chunkEndTime,
            timezone: timezone,
            compositeScore: compositeScore,
            riskLabel: riskLabel,
            tier1Score: tier1Score,
            tier2Score: tier2Score,
            tier3Score: tier3Score,
            tier4Score: tier4Score,
            tier5Score: tier5Score,
            flagsJson: flagsJson,
            syncStatus: syncStatus,
            rawDataRetained: rawDataRetained,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MarkedChunksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MarkedChunksTable,
    MarkedChunk,
    $$MarkedChunksTableFilterComposer,
    $$MarkedChunksTableOrderingComposer,
    $$MarkedChunksTableAnnotationComposer,
    $$MarkedChunksTableCreateCompanionBuilder,
    $$MarkedChunksTableUpdateCompanionBuilder,
    (
      MarkedChunk,
      BaseReferences<_$AppDatabase, $MarkedChunksTable, MarkedChunk>
    ),
    MarkedChunk,
    PrefetchHooks Function()>;
typedef $$SyncQueueTableCreateCompanionBuilder = SyncQueueCompanion Function({
  Value<int> id,
  required String chunkId,
  required String chunkType,
  required String payloadJson,
  Value<String> status,
  Value<int> retryCount,
  Value<DateTime> createdAt,
  Value<DateTime?> lastAttemptAt,
  Value<String?> errorMessage,
  Value<String?> hmacSignature,
});
typedef $$SyncQueueTableUpdateCompanionBuilder = SyncQueueCompanion Function({
  Value<int> id,
  Value<String> chunkId,
  Value<String> chunkType,
  Value<String> payloadJson,
  Value<String> status,
  Value<int> retryCount,
  Value<DateTime> createdAt,
  Value<DateTime?> lastAttemptAt,
  Value<String?> errorMessage,
  Value<String?> hmacSignature,
});

class $$SyncQueueTableFilterComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chunkId => $composableBuilder(
      column: $table.chunkId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chunkType => $composableBuilder(
      column: $table.chunkType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hmacSignature => $composableBuilder(
      column: $table.hmacSignature, builder: (column) => ColumnFilters(column));
}

class $$SyncQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chunkId => $composableBuilder(
      column: $table.chunkId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chunkType => $composableBuilder(
      column: $table.chunkType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hmacSignature => $composableBuilder(
      column: $table.hmacSignature,
      builder: (column) => ColumnOrderings(column));
}

class $$SyncQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chunkId =>
      $composableBuilder(column: $table.chunkId, builder: (column) => column);

  GeneratedColumn<String> get chunkType =>
      $composableBuilder(column: $table.chunkType, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage, builder: (column) => column);

  GeneratedColumn<String> get hmacSignature => $composableBuilder(
      column: $table.hmacSignature, builder: (column) => column);
}

class $$SyncQueueTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncQueueTable,
    SyncQueueData,
    $$SyncQueueTableFilterComposer,
    $$SyncQueueTableOrderingComposer,
    $$SyncQueueTableAnnotationComposer,
    $$SyncQueueTableCreateCompanionBuilder,
    $$SyncQueueTableUpdateCompanionBuilder,
    (
      SyncQueueData,
      BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueData>
    ),
    SyncQueueData,
    PrefetchHooks Function()> {
  $$SyncQueueTableTableManager(_$AppDatabase db, $SyncQueueTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> chunkId = const Value.absent(),
            Value<String> chunkType = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> lastAttemptAt = const Value.absent(),
            Value<String?> errorMessage = const Value.absent(),
            Value<String?> hmacSignature = const Value.absent(),
          }) =>
              SyncQueueCompanion(
            id: id,
            chunkId: chunkId,
            chunkType: chunkType,
            payloadJson: payloadJson,
            status: status,
            retryCount: retryCount,
            createdAt: createdAt,
            lastAttemptAt: lastAttemptAt,
            errorMessage: errorMessage,
            hmacSignature: hmacSignature,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String chunkId,
            required String chunkType,
            required String payloadJson,
            Value<String> status = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> lastAttemptAt = const Value.absent(),
            Value<String?> errorMessage = const Value.absent(),
            Value<String?> hmacSignature = const Value.absent(),
          }) =>
              SyncQueueCompanion.insert(
            id: id,
            chunkId: chunkId,
            chunkType: chunkType,
            payloadJson: payloadJson,
            status: status,
            retryCount: retryCount,
            createdAt: createdAt,
            lastAttemptAt: lastAttemptAt,
            errorMessage: errorMessage,
            hmacSignature: hmacSignature,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncQueueTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncQueueTable,
    SyncQueueData,
    $$SyncQueueTableFilterComposer,
    $$SyncQueueTableOrderingComposer,
    $$SyncQueueTableAnnotationComposer,
    $$SyncQueueTableCreateCompanionBuilder,
    $$SyncQueueTableUpdateCompanionBuilder,
    (
      SyncQueueData,
      BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueData>
    ),
    SyncQueueData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$RawChunksTableTableManager get rawChunks =>
      $$RawChunksTableTableManager(_db, _db.rawChunks);
  $$MarkedChunksTableTableManager get markedChunks =>
      $$MarkedChunksTableTableManager(_db, _db.markedChunks);
  $$SyncQueueTableTableManager get syncQueue =>
      $$SyncQueueTableTableManager(_db, _db.syncQueue);
}
