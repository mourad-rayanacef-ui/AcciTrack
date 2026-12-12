// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $InsurerTableTable extends InsurerTable
    with TableInfo<$InsurerTableTable, InsurerEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InsurerTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _supportPhoneMeta =
      const VerificationMeta('supportPhone');
  @override
  late final GeneratedColumn<String> supportPhone = GeneratedColumn<String>(
      'support_phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _declarationDeadlineDaysMeta =
      const VerificationMeta('declarationDeadlineDays');
  @override
  late final GeneratedColumn<int> declarationDeadlineDays =
      GeneratedColumn<int>('declaration_deadline_days', aliasedName, false,
          type: DriftSqlType.int,
          requiredDuringInsert: false,
          defaultValue: const Constant(7));
  static const VerificationMeta _fetchedAtMeta =
      const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
      'fetched_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, supportPhone, declarationDeadlineDays, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'insurer';
  @override
  VerificationContext validateIntegrity(Insertable<InsurerEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('support_phone')) {
      context.handle(
          _supportPhoneMeta,
          supportPhone.isAcceptableOrUnknown(
              data['support_phone']!, _supportPhoneMeta));
    }
    if (data.containsKey('declaration_deadline_days')) {
      context.handle(
          _declarationDeadlineDaysMeta,
          declarationDeadlineDays.isAcceptableOrUnknown(
              data['declaration_deadline_days']!,
              _declarationDeadlineDaysMeta));
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta,
          fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InsurerEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InsurerEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      supportPhone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}support_phone']),
      declarationDeadlineDays: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}declaration_deadline_days'])!,
      fetchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $InsurerTableTable createAlias(String alias) {
    return $InsurerTableTable(attachedDatabase, alias);
  }
}

class InsurerEntry extends DataClass implements Insertable<InsurerEntry> {
  final String id;
  final String name;
  final String? supportPhone;
  final int declarationDeadlineDays;
  final int fetchedAt;
  const InsurerEntry(
      {required this.id,
      required this.name,
      this.supportPhone,
      required this.declarationDeadlineDays,
      required this.fetchedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || supportPhone != null) {
      map['support_phone'] = Variable<String>(supportPhone);
    }
    map['declaration_deadline_days'] = Variable<int>(declarationDeadlineDays);
    map['fetched_at'] = Variable<int>(fetchedAt);
    return map;
  }

  InsurerTableCompanion toCompanion(bool nullToAbsent) {
    return InsurerTableCompanion(
      id: Value(id),
      name: Value(name),
      supportPhone: supportPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(supportPhone),
      declarationDeadlineDays: Value(declarationDeadlineDays),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory InsurerEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InsurerEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      supportPhone: serializer.fromJson<String?>(json['supportPhone']),
      declarationDeadlineDays:
          serializer.fromJson<int>(json['declarationDeadlineDays']),
      fetchedAt: serializer.fromJson<int>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'supportPhone': serializer.toJson<String?>(supportPhone),
      'declarationDeadlineDays':
          serializer.toJson<int>(declarationDeadlineDays),
      'fetchedAt': serializer.toJson<int>(fetchedAt),
    };
  }

  InsurerEntry copyWith(
          {String? id,
          String? name,
          Value<String?> supportPhone = const Value.absent(),
          int? declarationDeadlineDays,
          int? fetchedAt}) =>
      InsurerEntry(
        id: id ?? this.id,
        name: name ?? this.name,
        supportPhone:
            supportPhone.present ? supportPhone.value : this.supportPhone,
        declarationDeadlineDays:
            declarationDeadlineDays ?? this.declarationDeadlineDays,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  InsurerEntry copyWithCompanion(InsurerTableCompanion data) {
    return InsurerEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      supportPhone: data.supportPhone.present
          ? data.supportPhone.value
          : this.supportPhone,
      declarationDeadlineDays: data.declarationDeadlineDays.present
          ? data.declarationDeadlineDays.value
          : this.declarationDeadlineDays,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InsurerEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('supportPhone: $supportPhone, ')
          ..write('declarationDeadlineDays: $declarationDeadlineDays, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, supportPhone, declarationDeadlineDays, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InsurerEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.supportPhone == this.supportPhone &&
          other.declarationDeadlineDays == this.declarationDeadlineDays &&
          other.fetchedAt == this.fetchedAt);
}

class InsurerTableCompanion extends UpdateCompanion<InsurerEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> supportPhone;
  final Value<int> declarationDeadlineDays;
  final Value<int> fetchedAt;
  final Value<int> rowid;
  const InsurerTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.supportPhone = const Value.absent(),
    this.declarationDeadlineDays = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InsurerTableCompanion.insert({
    required String id,
    required String name,
    this.supportPhone = const Value.absent(),
    this.declarationDeadlineDays = const Value.absent(),
    required int fetchedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        fetchedAt = Value(fetchedAt);
  static Insertable<InsurerEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? supportPhone,
    Expression<int>? declarationDeadlineDays,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (supportPhone != null) 'support_phone': supportPhone,
      if (declarationDeadlineDays != null)
        'declaration_deadline_days': declarationDeadlineDays,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InsurerTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? supportPhone,
      Value<int>? declarationDeadlineDays,
      Value<int>? fetchedAt,
      Value<int>? rowid}) {
    return InsurerTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      supportPhone: supportPhone ?? this.supportPhone,
      declarationDeadlineDays:
          declarationDeadlineDays ?? this.declarationDeadlineDays,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (supportPhone.present) {
      map['support_phone'] = Variable<String>(supportPhone.value);
    }
    if (declarationDeadlineDays.present) {
      map['declaration_deadline_days'] =
          Variable<int>(declarationDeadlineDays.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InsurerTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('supportPhone: $supportPhone, ')
          ..write('declarationDeadlineDays: $declarationDeadlineDays, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BranchTableTable extends BranchTable
    with TableInfo<$BranchTableTable, BranchEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BranchTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _insurerIdMeta =
      const VerificationMeta('insurerId');
  @override
  late final GeneratedColumn<String> insurerId = GeneratedColumn<String>(
      'insurer_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES insurer (id) ON DELETE CASCADE'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _addressMeta =
      const VerificationMeta('address');
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
      'address', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _wilayaCodeMeta =
      const VerificationMeta('wilayaCode');
  @override
  late final GeneratedColumn<int> wilayaCode = GeneratedColumn<int>(
      'wilaya_code', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
      'lat', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
      'lng', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _hoursTextMeta =
      const VerificationMeta('hoursText');
  @override
  late final GeneratedColumn<String> hoursText = GeneratedColumn<String>(
      'hours_text', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _fetchedAtMeta =
      const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
      'fetched_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        insurerId,
        name,
        address,
        wilayaCode,
        lat,
        lng,
        phone,
        hoursText,
        fetchedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'branch';
  @override
  VerificationContext validateIntegrity(Insertable<BranchEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('insurer_id')) {
      context.handle(_insurerIdMeta,
          insurerId.isAcceptableOrUnknown(data['insurer_id']!, _insurerIdMeta));
    } else if (isInserting) {
      context.missing(_insurerIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('address')) {
      context.handle(_addressMeta,
          address.isAcceptableOrUnknown(data['address']!, _addressMeta));
    }
    if (data.containsKey('wilaya_code')) {
      context.handle(
          _wilayaCodeMeta,
          wilayaCode.isAcceptableOrUnknown(
              data['wilaya_code']!, _wilayaCodeMeta));
    }
    if (data.containsKey('lat')) {
      context.handle(
          _latMeta, lat.isAcceptableOrUnknown(data['lat']!, _latMeta));
    }
    if (data.containsKey('lng')) {
      context.handle(
          _lngMeta, lng.isAcceptableOrUnknown(data['lng']!, _lngMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('hours_text')) {
      context.handle(_hoursTextMeta,
          hoursText.isAcceptableOrUnknown(data['hours_text']!, _hoursTextMeta));
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta,
          fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BranchEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BranchEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      insurerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}insurer_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      address: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address']),
      wilayaCode: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}wilaya_code']),
      lat: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lat']),
      lng: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lng']),
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      hoursText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hours_text']),
      fetchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $BranchTableTable createAlias(String alias) {
    return $BranchTableTable(attachedDatabase, alias);
  }
}

class BranchEntry extends DataClass implements Insertable<BranchEntry> {
  final String id;
  final String insurerId;
  final String name;
  final String? address;
  final int? wilayaCode;
  final double? lat;
  final double? lng;
  final String? phone;
  final String? hoursText;
  final int fetchedAt;
  const BranchEntry(
      {required this.id,
      required this.insurerId,
      required this.name,
      this.address,
      this.wilayaCode,
      this.lat,
      this.lng,
      this.phone,
      this.hoursText,
      required this.fetchedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['insurer_id'] = Variable<String>(insurerId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || wilayaCode != null) {
      map['wilaya_code'] = Variable<int>(wilayaCode);
    }
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || hoursText != null) {
      map['hours_text'] = Variable<String>(hoursText);
    }
    map['fetched_at'] = Variable<int>(fetchedAt);
    return map;
  }

  BranchTableCompanion toCompanion(bool nullToAbsent) {
    return BranchTableCompanion(
      id: Value(id),
      insurerId: Value(insurerId),
      name: Value(name),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      wilayaCode: wilayaCode == null && nullToAbsent
          ? const Value.absent()
          : Value(wilayaCode),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      hoursText: hoursText == null && nullToAbsent
          ? const Value.absent()
          : Value(hoursText),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory BranchEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BranchEntry(
      id: serializer.fromJson<String>(json['id']),
      insurerId: serializer.fromJson<String>(json['insurerId']),
      name: serializer.fromJson<String>(json['name']),
      address: serializer.fromJson<String?>(json['address']),
      wilayaCode: serializer.fromJson<int?>(json['wilayaCode']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
      phone: serializer.fromJson<String?>(json['phone']),
      hoursText: serializer.fromJson<String?>(json['hoursText']),
      fetchedAt: serializer.fromJson<int>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'insurerId': serializer.toJson<String>(insurerId),
      'name': serializer.toJson<String>(name),
      'address': serializer.toJson<String?>(address),
      'wilayaCode': serializer.toJson<int?>(wilayaCode),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
      'phone': serializer.toJson<String?>(phone),
      'hoursText': serializer.toJson<String?>(hoursText),
      'fetchedAt': serializer.toJson<int>(fetchedAt),
    };
  }

  BranchEntry copyWith(
          {String? id,
          String? insurerId,
          String? name,
          Value<String?> address = const Value.absent(),
          Value<int?> wilayaCode = const Value.absent(),
          Value<double?> lat = const Value.absent(),
          Value<double?> lng = const Value.absent(),
          Value<String?> phone = const Value.absent(),
          Value<String?> hoursText = const Value.absent(),
          int? fetchedAt}) =>
      BranchEntry(
        id: id ?? this.id,
        insurerId: insurerId ?? this.insurerId,
        name: name ?? this.name,
        address: address.present ? address.value : this.address,
        wilayaCode: wilayaCode.present ? wilayaCode.value : this.wilayaCode,
        lat: lat.present ? lat.value : this.lat,
        lng: lng.present ? lng.value : this.lng,
        phone: phone.present ? phone.value : this.phone,
        hoursText: hoursText.present ? hoursText.value : this.hoursText,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  BranchEntry copyWithCompanion(BranchTableCompanion data) {
    return BranchEntry(
      id: data.id.present ? data.id.value : this.id,
      insurerId: data.insurerId.present ? data.insurerId.value : this.insurerId,
      name: data.name.present ? data.name.value : this.name,
      address: data.address.present ? data.address.value : this.address,
      wilayaCode:
          data.wilayaCode.present ? data.wilayaCode.value : this.wilayaCode,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      phone: data.phone.present ? data.phone.value : this.phone,
      hoursText: data.hoursText.present ? data.hoursText.value : this.hoursText,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BranchEntry(')
          ..write('id: $id, ')
          ..write('insurerId: $insurerId, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('wilayaCode: $wilayaCode, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('phone: $phone, ')
          ..write('hoursText: $hoursText, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, insurerId, name, address, wilayaCode, lat,
      lng, phone, hoursText, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BranchEntry &&
          other.id == this.id &&
          other.insurerId == this.insurerId &&
          other.name == this.name &&
          other.address == this.address &&
          other.wilayaCode == this.wilayaCode &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.phone == this.phone &&
          other.hoursText == this.hoursText &&
          other.fetchedAt == this.fetchedAt);
}

class BranchTableCompanion extends UpdateCompanion<BranchEntry> {
  final Value<String> id;
  final Value<String> insurerId;
  final Value<String> name;
  final Value<String?> address;
  final Value<int?> wilayaCode;
  final Value<double?> lat;
  final Value<double?> lng;
  final Value<String?> phone;
  final Value<String?> hoursText;
  final Value<int> fetchedAt;
  final Value<int> rowid;
  const BranchTableCompanion({
    this.id = const Value.absent(),
    this.insurerId = const Value.absent(),
    this.name = const Value.absent(),
    this.address = const Value.absent(),
    this.wilayaCode = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.phone = const Value.absent(),
    this.hoursText = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BranchTableCompanion.insert({
    required String id,
    required String insurerId,
    required String name,
    this.address = const Value.absent(),
    this.wilayaCode = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.phone = const Value.absent(),
    this.hoursText = const Value.absent(),
    required int fetchedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        insurerId = Value(insurerId),
        name = Value(name),
        fetchedAt = Value(fetchedAt);
  static Insertable<BranchEntry> custom({
    Expression<String>? id,
    Expression<String>? insurerId,
    Expression<String>? name,
    Expression<String>? address,
    Expression<int>? wilayaCode,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<String>? phone,
    Expression<String>? hoursText,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (insurerId != null) 'insurer_id': insurerId,
      if (name != null) 'name': name,
      if (address != null) 'address': address,
      if (wilayaCode != null) 'wilaya_code': wilayaCode,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (phone != null) 'phone': phone,
      if (hoursText != null) 'hours_text': hoursText,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BranchTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? insurerId,
      Value<String>? name,
      Value<String?>? address,
      Value<int?>? wilayaCode,
      Value<double?>? lat,
      Value<double?>? lng,
      Value<String?>? phone,
      Value<String?>? hoursText,
      Value<int>? fetchedAt,
      Value<int>? rowid}) {
    return BranchTableCompanion(
      id: id ?? this.id,
      insurerId: insurerId ?? this.insurerId,
      name: name ?? this.name,
      address: address ?? this.address,
      wilayaCode: wilayaCode ?? this.wilayaCode,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      phone: phone ?? this.phone,
      hoursText: hoursText ?? this.hoursText,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (insurerId.present) {
      map['insurer_id'] = Variable<String>(insurerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (wilayaCode.present) {
      map['wilaya_code'] = Variable<int>(wilayaCode.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (hoursText.present) {
      map['hours_text'] = Variable<String>(hoursText.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BranchTableCompanion(')
          ..write('id: $id, ')
          ..write('insurerId: $insurerId, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('wilayaCode: $wilayaCode, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('phone: $phone, ')
          ..write('hoursText: $hoursText, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VehicleTableTable extends VehicleTable
    with TableInfo<$VehicleTableTable, VehicleEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehicleTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ownerUidMeta =
      const VerificationMeta('ownerUid');
  @override
  late final GeneratedColumn<String> ownerUid = GeneratedColumn<String>(
      'owner_uid', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _plateMeta = const VerificationMeta('plate');
  @override
  late final GeneratedColumn<String> plate = GeneratedColumn<String>(
      'plate', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _makeMeta = const VerificationMeta('make');
  @override
  late final GeneratedColumn<String> make = GeneratedColumn<String>(
      'make', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
      'model', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
      'year', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL CHECK (year BETWEEN 1980 AND 2100)');
  static const VerificationMeta _insurerIdMeta =
      const VerificationMeta('insurerId');
  @override
  late final GeneratedColumn<String> insurerId = GeneratedColumn<String>(
      'insurer_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES insurer (id)'));
  static const VerificationMeta _policyNumberMeta =
      const VerificationMeta('policyNumber');
  @override
  late final GeneratedColumn<String> policyNumber = GeneratedColumn<String>(
      'policy_number', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _policyExpiryMeta =
      const VerificationMeta('policyExpiry');
  @override
  late final GeneratedColumn<int> policyExpiry = GeneratedColumn<int>(
      'policy_expiry', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _verificationStatusMeta =
      const VerificationMeta('verificationStatus');
  @override
  late final GeneratedColumn<String> verificationStatus = GeneratedColumn<
          String>('verification_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL CHECK (verification_status IN (\'unverified\',\'verified\',\'rejected\'))');
  static const VerificationMeta _isPrimaryMeta =
      const VerificationMeta('isPrimary');
  @override
  late final GeneratedColumn<int> isPrimary = GeneratedColumn<int>(
      'is_primary', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT 0 CHECK (is_primary IN (0,1))',
      defaultValue: const CustomExpression('0'));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        ownerUid,
        plate,
        make,
        model,
        year,
        insurerId,
        policyNumber,
        policyExpiry,
        verificationStatus,
        isPrimary,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicle';
  @override
  VerificationContext validateIntegrity(Insertable<VehicleEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_uid')) {
      context.handle(_ownerUidMeta,
          ownerUid.isAcceptableOrUnknown(data['owner_uid']!, _ownerUidMeta));
    } else if (isInserting) {
      context.missing(_ownerUidMeta);
    }
    if (data.containsKey('plate')) {
      context.handle(
          _plateMeta, plate.isAcceptableOrUnknown(data['plate']!, _plateMeta));
    } else if (isInserting) {
      context.missing(_plateMeta);
    }
    if (data.containsKey('make')) {
      context.handle(
          _makeMeta, make.isAcceptableOrUnknown(data['make']!, _makeMeta));
    } else if (isInserting) {
      context.missing(_makeMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
          _modelMeta, model.isAcceptableOrUnknown(data['model']!, _modelMeta));
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
          _yearMeta, year.isAcceptableOrUnknown(data['year']!, _yearMeta));
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('insurer_id')) {
      context.handle(_insurerIdMeta,
          insurerId.isAcceptableOrUnknown(data['insurer_id']!, _insurerIdMeta));
    } else if (isInserting) {
      context.missing(_insurerIdMeta);
    }
    if (data.containsKey('policy_number')) {
      context.handle(
          _policyNumberMeta,
          policyNumber.isAcceptableOrUnknown(
              data['policy_number']!, _policyNumberMeta));
    } else if (isInserting) {
      context.missing(_policyNumberMeta);
    }
    if (data.containsKey('policy_expiry')) {
      context.handle(
          _policyExpiryMeta,
          policyExpiry.isAcceptableOrUnknown(
              data['policy_expiry']!, _policyExpiryMeta));
    } else if (isInserting) {
      context.missing(_policyExpiryMeta);
    }
    if (data.containsKey('verification_status')) {
      context.handle(
          _verificationStatusMeta,
          verificationStatus.isAcceptableOrUnknown(
              data['verification_status']!, _verificationStatusMeta));
    } else if (isInserting) {
      context.missing(_verificationStatusMeta);
    }
    if (data.containsKey('is_primary')) {
      context.handle(_isPrimaryMeta,
          isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {ownerUid, plate},
      ];
  @override
  VehicleEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VehicleEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      ownerUid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_uid'])!,
      plate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}plate'])!,
      make: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}make'])!,
      model: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}model'])!,
      year: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}year'])!,
      insurerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}insurer_id'])!,
      policyNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}policy_number'])!,
      policyExpiry: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}policy_expiry'])!,
      verificationStatus: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}verification_status'])!,
      isPrimary: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}is_primary'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $VehicleTableTable createAlias(String alias) {
    return $VehicleTableTable(attachedDatabase, alias);
  }
}

class VehicleEntry extends DataClass implements Insertable<VehicleEntry> {
  final String id;
  final String ownerUid;
  final String plate;
  final String make;
  final String model;
  final int year;
  final String insurerId;
  final String policyNumber;
  final int policyExpiry;
  final String verificationStatus;
  final int isPrimary;
  final int updatedAt;
  const VehicleEntry(
      {required this.id,
      required this.ownerUid,
      required this.plate,
      required this.make,
      required this.model,
      required this.year,
      required this.insurerId,
      required this.policyNumber,
      required this.policyExpiry,
      required this.verificationStatus,
      required this.isPrimary,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_uid'] = Variable<String>(ownerUid);
    map['plate'] = Variable<String>(plate);
    map['make'] = Variable<String>(make);
    map['model'] = Variable<String>(model);
    map['year'] = Variable<int>(year);
    map['insurer_id'] = Variable<String>(insurerId);
    map['policy_number'] = Variable<String>(policyNumber);
    map['policy_expiry'] = Variable<int>(policyExpiry);
    map['verification_status'] = Variable<String>(verificationStatus);
    map['is_primary'] = Variable<int>(isPrimary);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  VehicleTableCompanion toCompanion(bool nullToAbsent) {
    return VehicleTableCompanion(
      id: Value(id),
      ownerUid: Value(ownerUid),
      plate: Value(plate),
      make: Value(make),
      model: Value(model),
      year: Value(year),
      insurerId: Value(insurerId),
      policyNumber: Value(policyNumber),
      policyExpiry: Value(policyExpiry),
      verificationStatus: Value(verificationStatus),
      isPrimary: Value(isPrimary),
      updatedAt: Value(updatedAt),
    );
  }

  factory VehicleEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VehicleEntry(
      id: serializer.fromJson<String>(json['id']),
      ownerUid: serializer.fromJson<String>(json['ownerUid']),
      plate: serializer.fromJson<String>(json['plate']),
      make: serializer.fromJson<String>(json['make']),
      model: serializer.fromJson<String>(json['model']),
      year: serializer.fromJson<int>(json['year']),
      insurerId: serializer.fromJson<String>(json['insurerId']),
      policyNumber: serializer.fromJson<String>(json['policyNumber']),
      policyExpiry: serializer.fromJson<int>(json['policyExpiry']),
      verificationStatus:
          serializer.fromJson<String>(json['verificationStatus']),
      isPrimary: serializer.fromJson<int>(json['isPrimary']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerUid': serializer.toJson<String>(ownerUid),
      'plate': serializer.toJson<String>(plate),
      'make': serializer.toJson<String>(make),
      'model': serializer.toJson<String>(model),
      'year': serializer.toJson<int>(year),
      'insurerId': serializer.toJson<String>(insurerId),
      'policyNumber': serializer.toJson<String>(policyNumber),
      'policyExpiry': serializer.toJson<int>(policyExpiry),
      'verificationStatus': serializer.toJson<String>(verificationStatus),
      'isPrimary': serializer.toJson<int>(isPrimary),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  VehicleEntry copyWith(
          {String? id,
          String? ownerUid,
          String? plate,
          String? make,
          String? model,
          int? year,
          String? insurerId,
          String? policyNumber,
          int? policyExpiry,
          String? verificationStatus,
          int? isPrimary,
          int? updatedAt}) =>
      VehicleEntry(
        id: id ?? this.id,
        ownerUid: ownerUid ?? this.ownerUid,
        plate: plate ?? this.plate,
        make: make ?? this.make,
        model: model ?? this.model,
        year: year ?? this.year,
        insurerId: insurerId ?? this.insurerId,
        policyNumber: policyNumber ?? this.policyNumber,
        policyExpiry: policyExpiry ?? this.policyExpiry,
        verificationStatus: verificationStatus ?? this.verificationStatus,
        isPrimary: isPrimary ?? this.isPrimary,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  VehicleEntry copyWithCompanion(VehicleTableCompanion data) {
    return VehicleEntry(
      id: data.id.present ? data.id.value : this.id,
      ownerUid: data.ownerUid.present ? data.ownerUid.value : this.ownerUid,
      plate: data.plate.present ? data.plate.value : this.plate,
      make: data.make.present ? data.make.value : this.make,
      model: data.model.present ? data.model.value : this.model,
      year: data.year.present ? data.year.value : this.year,
      insurerId: data.insurerId.present ? data.insurerId.value : this.insurerId,
      policyNumber: data.policyNumber.present
          ? data.policyNumber.value
          : this.policyNumber,
      policyExpiry: data.policyExpiry.present
          ? data.policyExpiry.value
          : this.policyExpiry,
      verificationStatus: data.verificationStatus.present
          ? data.verificationStatus.value
          : this.verificationStatus,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VehicleEntry(')
          ..write('id: $id, ')
          ..write('ownerUid: $ownerUid, ')
          ..write('plate: $plate, ')
          ..write('make: $make, ')
          ..write('model: $model, ')
          ..write('year: $year, ')
          ..write('insurerId: $insurerId, ')
          ..write('policyNumber: $policyNumber, ')
          ..write('policyExpiry: $policyExpiry, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      ownerUid,
      plate,
      make,
      model,
      year,
      insurerId,
      policyNumber,
      policyExpiry,
      verificationStatus,
      isPrimary,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VehicleEntry &&
          other.id == this.id &&
          other.ownerUid == this.ownerUid &&
          other.plate == this.plate &&
          other.make == this.make &&
          other.model == this.model &&
          other.year == this.year &&
          other.insurerId == this.insurerId &&
          other.policyNumber == this.policyNumber &&
          other.policyExpiry == this.policyExpiry &&
          other.verificationStatus == this.verificationStatus &&
          other.isPrimary == this.isPrimary &&
          other.updatedAt == this.updatedAt);
}

class VehicleTableCompanion extends UpdateCompanion<VehicleEntry> {
  final Value<String> id;
  final Value<String> ownerUid;
  final Value<String> plate;
  final Value<String> make;
  final Value<String> model;
  final Value<int> year;
  final Value<String> insurerId;
  final Value<String> policyNumber;
  final Value<int> policyExpiry;
  final Value<String> verificationStatus;
  final Value<int> isPrimary;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const VehicleTableCompanion({
    this.id = const Value.absent(),
    this.ownerUid = const Value.absent(),
    this.plate = const Value.absent(),
    this.make = const Value.absent(),
    this.model = const Value.absent(),
    this.year = const Value.absent(),
    this.insurerId = const Value.absent(),
    this.policyNumber = const Value.absent(),
    this.policyExpiry = const Value.absent(),
    this.verificationStatus = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehicleTableCompanion.insert({
    required String id,
    required String ownerUid,
    required String plate,
    required String make,
    required String model,
    required int year,
    required String insurerId,
    required String policyNumber,
    required int policyExpiry,
    required String verificationStatus,
    this.isPrimary = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        ownerUid = Value(ownerUid),
        plate = Value(plate),
        make = Value(make),
        model = Value(model),
        year = Value(year),
        insurerId = Value(insurerId),
        policyNumber = Value(policyNumber),
        policyExpiry = Value(policyExpiry),
        verificationStatus = Value(verificationStatus),
        updatedAt = Value(updatedAt);
  static Insertable<VehicleEntry> custom({
    Expression<String>? id,
    Expression<String>? ownerUid,
    Expression<String>? plate,
    Expression<String>? make,
    Expression<String>? model,
    Expression<int>? year,
    Expression<String>? insurerId,
    Expression<String>? policyNumber,
    Expression<int>? policyExpiry,
    Expression<String>? verificationStatus,
    Expression<int>? isPrimary,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUid != null) 'owner_uid': ownerUid,
      if (plate != null) 'plate': plate,
      if (make != null) 'make': make,
      if (model != null) 'model': model,
      if (year != null) 'year': year,
      if (insurerId != null) 'insurer_id': insurerId,
      if (policyNumber != null) 'policy_number': policyNumber,
      if (policyExpiry != null) 'policy_expiry': policyExpiry,
      if (verificationStatus != null) 'verification_status': verificationStatus,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehicleTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? ownerUid,
      Value<String>? plate,
      Value<String>? make,
      Value<String>? model,
      Value<int>? year,
      Value<String>? insurerId,
      Value<String>? policyNumber,
      Value<int>? policyExpiry,
      Value<String>? verificationStatus,
      Value<int>? isPrimary,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return VehicleTableCompanion(
      id: id ?? this.id,
      ownerUid: ownerUid ?? this.ownerUid,
      plate: plate ?? this.plate,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      insurerId: insurerId ?? this.insurerId,
      policyNumber: policyNumber ?? this.policyNumber,
      policyExpiry: policyExpiry ?? this.policyExpiry,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      isPrimary: isPrimary ?? this.isPrimary,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerUid.present) {
      map['owner_uid'] = Variable<String>(ownerUid.value);
    }
    if (plate.present) {
      map['plate'] = Variable<String>(plate.value);
    }
    if (make.present) {
      map['make'] = Variable<String>(make.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (insurerId.present) {
      map['insurer_id'] = Variable<String>(insurerId.value);
    }
    if (policyNumber.present) {
      map['policy_number'] = Variable<String>(policyNumber.value);
    }
    if (policyExpiry.present) {
      map['policy_expiry'] = Variable<int>(policyExpiry.value);
    }
    if (verificationStatus.present) {
      map['verification_status'] = Variable<String>(verificationStatus.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<int>(isPrimary.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehicleTableCompanion(')
          ..write('id: $id, ')
          ..write('ownerUid: $ownerUid, ')
          ..write('plate: $plate, ')
          ..write('make: $make, ')
          ..write('model: $model, ')
          ..write('year: $year, ')
          ..write('insurerId: $insurerId, ')
          ..write('policyNumber: $policyNumber, ')
          ..write('policyExpiry: $policyExpiry, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SceneSessionTableTable extends SceneSessionTable
    with TableInfo<$SceneSessionTableTable, SceneSessionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SceneSessionTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ownerUidMeta =
      const VerificationMeta('ownerUid');
  @override
  late final GeneratedColumn<String> ownerUid = GeneratedColumn<String>(
      'owner_uid', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
      'lat', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
      'lng', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _accuracyMMeta =
      const VerificationMeta('accuracyM');
  @override
  late final GeneratedColumn<double> accuracyM = GeneratedColumn<double>(
      'accuracy_m', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints:
          'NOT NULL DEFAULT \'open\' CHECK (status IN (\'open\',\'attached\',\'discarded\'))',
      defaultValue: const CustomExpression('\'open\''));
  @override
  List<GeneratedColumn> get $columns =>
      [id, ownerUid, createdAt, lat, lng, accuracyM, status];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scene_session';
  @override
  VerificationContext validateIntegrity(Insertable<SceneSessionEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_uid')) {
      context.handle(_ownerUidMeta,
          ownerUid.isAcceptableOrUnknown(data['owner_uid']!, _ownerUidMeta));
    } else if (isInserting) {
      context.missing(_ownerUidMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
          _latMeta, lat.isAcceptableOrUnknown(data['lat']!, _latMeta));
    }
    if (data.containsKey('lng')) {
      context.handle(
          _lngMeta, lng.isAcceptableOrUnknown(data['lng']!, _lngMeta));
    }
    if (data.containsKey('accuracy_m')) {
      context.handle(_accuracyMMeta,
          accuracyM.isAcceptableOrUnknown(data['accuracy_m']!, _accuracyMMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SceneSessionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SceneSessionEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      ownerUid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_uid'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      lat: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lat']),
      lng: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lng']),
      accuracyM: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}accuracy_m']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
    );
  }

  @override
  $SceneSessionTableTable createAlias(String alias) {
    return $SceneSessionTableTable(attachedDatabase, alias);
  }
}

class SceneSessionEntry extends DataClass
    implements Insertable<SceneSessionEntry> {
  final String id;
  final String ownerUid;
  final int createdAt;
  final double? lat;
  final double? lng;
  final double? accuracyM;
  final String status;
  const SceneSessionEntry(
      {required this.id,
      required this.ownerUid,
      required this.createdAt,
      this.lat,
      this.lng,
      this.accuracyM,
      required this.status});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_uid'] = Variable<String>(ownerUid);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    if (!nullToAbsent || accuracyM != null) {
      map['accuracy_m'] = Variable<double>(accuracyM);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  SceneSessionTableCompanion toCompanion(bool nullToAbsent) {
    return SceneSessionTableCompanion(
      id: Value(id),
      ownerUid: Value(ownerUid),
      createdAt: Value(createdAt),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
      accuracyM: accuracyM == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracyM),
      status: Value(status),
    );
  }

  factory SceneSessionEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SceneSessionEntry(
      id: serializer.fromJson<String>(json['id']),
      ownerUid: serializer.fromJson<String>(json['ownerUid']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
      accuracyM: serializer.fromJson<double?>(json['accuracyM']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerUid': serializer.toJson<String>(ownerUid),
      'createdAt': serializer.toJson<int>(createdAt),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
      'accuracyM': serializer.toJson<double?>(accuracyM),
      'status': serializer.toJson<String>(status),
    };
  }

  SceneSessionEntry copyWith(
          {String? id,
          String? ownerUid,
          int? createdAt,
          Value<double?> lat = const Value.absent(),
          Value<double?> lng = const Value.absent(),
          Value<double?> accuracyM = const Value.absent(),
          String? status}) =>
      SceneSessionEntry(
        id: id ?? this.id,
        ownerUid: ownerUid ?? this.ownerUid,
        createdAt: createdAt ?? this.createdAt,
        lat: lat.present ? lat.value : this.lat,
        lng: lng.present ? lng.value : this.lng,
        accuracyM: accuracyM.present ? accuracyM.value : this.accuracyM,
        status: status ?? this.status,
      );
  SceneSessionEntry copyWithCompanion(SceneSessionTableCompanion data) {
    return SceneSessionEntry(
      id: data.id.present ? data.id.value : this.id,
      ownerUid: data.ownerUid.present ? data.ownerUid.value : this.ownerUid,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      accuracyM: data.accuracyM.present ? data.accuracyM.value : this.accuracyM,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SceneSessionEntry(')
          ..write('id: $id, ')
          ..write('ownerUid: $ownerUid, ')
          ..write('createdAt: $createdAt, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, ownerUid, createdAt, lat, lng, accuracyM, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SceneSessionEntry &&
          other.id == this.id &&
          other.ownerUid == this.ownerUid &&
          other.createdAt == this.createdAt &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.accuracyM == this.accuracyM &&
          other.status == this.status);
}

class SceneSessionTableCompanion extends UpdateCompanion<SceneSessionEntry> {
  final Value<String> id;
  final Value<String> ownerUid;
  final Value<int> createdAt;
  final Value<double?> lat;
  final Value<double?> lng;
  final Value<double?> accuracyM;
  final Value<String> status;
  final Value<int> rowid;
  const SceneSessionTableCompanion({
    this.id = const Value.absent(),
    this.ownerUid = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SceneSessionTableCompanion.insert({
    required String id,
    required String ownerUid,
    required int createdAt,
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        ownerUid = Value(ownerUid),
        createdAt = Value(createdAt);
  static Insertable<SceneSessionEntry> custom({
    Expression<String>? id,
    Expression<String>? ownerUid,
    Expression<int>? createdAt,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<double>? accuracyM,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUid != null) 'owner_uid': ownerUid,
      if (createdAt != null) 'created_at': createdAt,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (accuracyM != null) 'accuracy_m': accuracyM,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SceneSessionTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? ownerUid,
      Value<int>? createdAt,
      Value<double?>? lat,
      Value<double?>? lng,
      Value<double?>? accuracyM,
      Value<String>? status,
      Value<int>? rowid}) {
    return SceneSessionTableCompanion(
      id: id ?? this.id,
      ownerUid: ownerUid ?? this.ownerUid,
      createdAt: createdAt ?? this.createdAt,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      accuracyM: accuracyM ?? this.accuracyM,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerUid.present) {
      map['owner_uid'] = Variable<String>(ownerUid.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (accuracyM.present) {
      map['accuracy_m'] = Variable<double>(accuracyM.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SceneSessionTableCompanion(')
          ..write('id: $id, ')
          ..write('ownerUid: $ownerUid, ')
          ..write('createdAt: $createdAt, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EvidenceTableTable extends EvidenceTable
    with TableInfo<$EvidenceTableTable, EvidenceEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EvidenceTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ownerUidMeta =
      const VerificationMeta('ownerUid');
  @override
  late final GeneratedColumn<String> ownerUid = GeneratedColumn<String>(
      'owner_uid', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vehicleIdMeta =
      const VerificationMeta('vehicleId');
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
      'vehicle_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES vehicle (id) ON DELETE SET NULL'));
  static const VerificationMeta _sceneIdMeta =
      const VerificationMeta('sceneId');
  @override
  late final GeneratedColumn<String> sceneId = GeneratedColumn<String>(
      'scene_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES scene_session (id) ON DELETE SET NULL'));
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL CHECK (type IN (\'scene\',\'plate\',\'damage\',\'constat\',\'other_party\',\'document\',\'other\'))');
  static const VerificationMeta _webpPathMeta =
      const VerificationMeta('webpPath');
  @override
  late final GeneratedColumn<String> webpPath = GeneratedColumn<String>(
      'webp_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _thumbPathMeta =
      const VerificationMeta('thumbPath');
  @override
  late final GeneratedColumn<String> thumbPath = GeneratedColumn<String>(
      'thumb_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sha256OriginalMeta =
      const VerificationMeta('sha256Original');
  @override
  late final GeneratedColumn<String> sha256Original = GeneratedColumn<String>(
      'sha256_original', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sha256WebpMeta =
      const VerificationMeta('sha256Webp');
  @override
  late final GeneratedColumn<String> sha256Webp = GeneratedColumn<String>(
      'sha256_webp', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
      'width', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
      'height', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _sizeBytesMeta =
      const VerificationMeta('sizeBytes');
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
      'size_bytes', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _capturedAtMeta =
      const VerificationMeta('capturedAt');
  @override
  late final GeneratedColumn<int> capturedAt = GeneratedColumn<int>(
      'captured_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
      'lat', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
      'lng', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _accuracyMMeta =
      const VerificationMeta('accuracyM');
  @override
  late final GeneratedColumn<double> accuracyM = GeneratedColumn<double>(
      'accuracy_m', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _uploadStateMeta =
      const VerificationMeta('uploadState');
  @override
  late final GeneratedColumn<String> uploadState = GeneratedColumn<String>(
      'upload_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints:
          'NOT NULL DEFAULT \'local\' CHECK (upload_state IN (\'local\',\'uploading\',\'uploaded\',\'failed\'))',
      defaultValue: const CustomExpression('\'local\''));
  static const VerificationMeta _stagingPathMeta =
      const VerificationMeta('stagingPath');
  @override
  late final GeneratedColumn<String> stagingPath = GeneratedColumn<String>(
      'staging_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _attemptsMeta =
      const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
      'attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        ownerUid,
        vehicleId,
        sceneId,
        type,
        webpPath,
        thumbPath,
        sha256Original,
        sha256Webp,
        width,
        height,
        sizeBytes,
        capturedAt,
        lat,
        lng,
        accuracyM,
        uploadState,
        stagingPath,
        attempts,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'evidence';
  @override
  VerificationContext validateIntegrity(Insertable<EvidenceEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_uid')) {
      context.handle(_ownerUidMeta,
          ownerUid.isAcceptableOrUnknown(data['owner_uid']!, _ownerUidMeta));
    } else if (isInserting) {
      context.missing(_ownerUidMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(_vehicleIdMeta,
          vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta));
    }
    if (data.containsKey('scene_id')) {
      context.handle(_sceneIdMeta,
          sceneId.isAcceptableOrUnknown(data['scene_id']!, _sceneIdMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('webp_path')) {
      context.handle(_webpPathMeta,
          webpPath.isAcceptableOrUnknown(data['webp_path']!, _webpPathMeta));
    } else if (isInserting) {
      context.missing(_webpPathMeta);
    }
    if (data.containsKey('thumb_path')) {
      context.handle(_thumbPathMeta,
          thumbPath.isAcceptableOrUnknown(data['thumb_path']!, _thumbPathMeta));
    } else if (isInserting) {
      context.missing(_thumbPathMeta);
    }
    if (data.containsKey('sha256_original')) {
      context.handle(
          _sha256OriginalMeta,
          sha256Original.isAcceptableOrUnknown(
              data['sha256_original']!, _sha256OriginalMeta));
    } else if (isInserting) {
      context.missing(_sha256OriginalMeta);
    }
    if (data.containsKey('sha256_webp')) {
      context.handle(
          _sha256WebpMeta,
          sha256Webp.isAcceptableOrUnknown(
              data['sha256_webp']!, _sha256WebpMeta));
    } else if (isInserting) {
      context.missing(_sha256WebpMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
          _widthMeta, width.isAcceptableOrUnknown(data['width']!, _widthMeta));
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(_heightMeta,
          height.isAcceptableOrUnknown(data['height']!, _heightMeta));
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(_sizeBytesMeta,
          sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta));
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('captured_at')) {
      context.handle(
          _capturedAtMeta,
          capturedAt.isAcceptableOrUnknown(
              data['captured_at']!, _capturedAtMeta));
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
          _latMeta, lat.isAcceptableOrUnknown(data['lat']!, _latMeta));
    }
    if (data.containsKey('lng')) {
      context.handle(
          _lngMeta, lng.isAcceptableOrUnknown(data['lng']!, _lngMeta));
    }
    if (data.containsKey('accuracy_m')) {
      context.handle(_accuracyMMeta,
          accuracyM.isAcceptableOrUnknown(data['accuracy_m']!, _accuracyMMeta));
    }
    if (data.containsKey('upload_state')) {
      context.handle(
          _uploadStateMeta,
          uploadState.isAcceptableOrUnknown(
              data['upload_state']!, _uploadStateMeta));
    }
    if (data.containsKey('staging_path')) {
      context.handle(
          _stagingPathMeta,
          stagingPath.isAcceptableOrUnknown(
              data['staging_path']!, _stagingPathMeta));
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta,
          attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EvidenceEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EvidenceEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      ownerUid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_uid'])!,
      vehicleId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vehicle_id']),
      sceneId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}scene_id']),
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      webpPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}webp_path'])!,
      thumbPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}thumb_path'])!,
      sha256Original: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}sha256_original'])!,
      sha256Webp: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sha256_webp'])!,
      width: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}width'])!,
      height: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}height'])!,
      sizeBytes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}size_bytes'])!,
      capturedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}captured_at'])!,
      lat: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lat']),
      lng: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lng']),
      accuracyM: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}accuracy_m']),
      uploadState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}upload_state'])!,
      stagingPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}staging_path']),
      attempts: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $EvidenceTableTable createAlias(String alias) {
    return $EvidenceTableTable(attachedDatabase, alias);
  }
}

class EvidenceEntry extends DataClass implements Insertable<EvidenceEntry> {
  final String id;
  final String ownerUid;
  final String? vehicleId;
  final String? sceneId;
  final String type;
  final String webpPath;
  final String thumbPath;
  final String sha256Original;
  final String sha256Webp;
  final int width;
  final int height;
  final int sizeBytes;
  final int capturedAt;
  final double? lat;
  final double? lng;
  final double? accuracyM;
  final String uploadState;
  final String? stagingPath;
  final int attempts;
  final int createdAt;
  const EvidenceEntry(
      {required this.id,
      required this.ownerUid,
      this.vehicleId,
      this.sceneId,
      required this.type,
      required this.webpPath,
      required this.thumbPath,
      required this.sha256Original,
      required this.sha256Webp,
      required this.width,
      required this.height,
      required this.sizeBytes,
      required this.capturedAt,
      this.lat,
      this.lng,
      this.accuracyM,
      required this.uploadState,
      this.stagingPath,
      required this.attempts,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_uid'] = Variable<String>(ownerUid);
    if (!nullToAbsent || vehicleId != null) {
      map['vehicle_id'] = Variable<String>(vehicleId);
    }
    if (!nullToAbsent || sceneId != null) {
      map['scene_id'] = Variable<String>(sceneId);
    }
    map['type'] = Variable<String>(type);
    map['webp_path'] = Variable<String>(webpPath);
    map['thumb_path'] = Variable<String>(thumbPath);
    map['sha256_original'] = Variable<String>(sha256Original);
    map['sha256_webp'] = Variable<String>(sha256Webp);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['captured_at'] = Variable<int>(capturedAt);
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    if (!nullToAbsent || accuracyM != null) {
      map['accuracy_m'] = Variable<double>(accuracyM);
    }
    map['upload_state'] = Variable<String>(uploadState);
    if (!nullToAbsent || stagingPath != null) {
      map['staging_path'] = Variable<String>(stagingPath);
    }
    map['attempts'] = Variable<int>(attempts);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  EvidenceTableCompanion toCompanion(bool nullToAbsent) {
    return EvidenceTableCompanion(
      id: Value(id),
      ownerUid: Value(ownerUid),
      vehicleId: vehicleId == null && nullToAbsent
          ? const Value.absent()
          : Value(vehicleId),
      sceneId: sceneId == null && nullToAbsent
          ? const Value.absent()
          : Value(sceneId),
      type: Value(type),
      webpPath: Value(webpPath),
      thumbPath: Value(thumbPath),
      sha256Original: Value(sha256Original),
      sha256Webp: Value(sha256Webp),
      width: Value(width),
      height: Value(height),
      sizeBytes: Value(sizeBytes),
      capturedAt: Value(capturedAt),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
      accuracyM: accuracyM == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracyM),
      uploadState: Value(uploadState),
      stagingPath: stagingPath == null && nullToAbsent
          ? const Value.absent()
          : Value(stagingPath),
      attempts: Value(attempts),
      createdAt: Value(createdAt),
    );
  }

  factory EvidenceEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EvidenceEntry(
      id: serializer.fromJson<String>(json['id']),
      ownerUid: serializer.fromJson<String>(json['ownerUid']),
      vehicleId: serializer.fromJson<String?>(json['vehicleId']),
      sceneId: serializer.fromJson<String?>(json['sceneId']),
      type: serializer.fromJson<String>(json['type']),
      webpPath: serializer.fromJson<String>(json['webpPath']),
      thumbPath: serializer.fromJson<String>(json['thumbPath']),
      sha256Original: serializer.fromJson<String>(json['sha256Original']),
      sha256Webp: serializer.fromJson<String>(json['sha256Webp']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      capturedAt: serializer.fromJson<int>(json['capturedAt']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
      accuracyM: serializer.fromJson<double?>(json['accuracyM']),
      uploadState: serializer.fromJson<String>(json['uploadState']),
      stagingPath: serializer.fromJson<String?>(json['stagingPath']),
      attempts: serializer.fromJson<int>(json['attempts']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerUid': serializer.toJson<String>(ownerUid),
      'vehicleId': serializer.toJson<String?>(vehicleId),
      'sceneId': serializer.toJson<String?>(sceneId),
      'type': serializer.toJson<String>(type),
      'webpPath': serializer.toJson<String>(webpPath),
      'thumbPath': serializer.toJson<String>(thumbPath),
      'sha256Original': serializer.toJson<String>(sha256Original),
      'sha256Webp': serializer.toJson<String>(sha256Webp),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'capturedAt': serializer.toJson<int>(capturedAt),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
      'accuracyM': serializer.toJson<double?>(accuracyM),
      'uploadState': serializer.toJson<String>(uploadState),
      'stagingPath': serializer.toJson<String?>(stagingPath),
      'attempts': serializer.toJson<int>(attempts),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  EvidenceEntry copyWith(
          {String? id,
          String? ownerUid,
          Value<String?> vehicleId = const Value.absent(),
          Value<String?> sceneId = const Value.absent(),
          String? type,
          String? webpPath,
          String? thumbPath,
          String? sha256Original,
          String? sha256Webp,
          int? width,
          int? height,
          int? sizeBytes,
          int? capturedAt,
          Value<double?> lat = const Value.absent(),
          Value<double?> lng = const Value.absent(),
          Value<double?> accuracyM = const Value.absent(),
          String? uploadState,
          Value<String?> stagingPath = const Value.absent(),
          int? attempts,
          int? createdAt}) =>
      EvidenceEntry(
        id: id ?? this.id,
        ownerUid: ownerUid ?? this.ownerUid,
        vehicleId: vehicleId.present ? vehicleId.value : this.vehicleId,
        sceneId: sceneId.present ? sceneId.value : this.sceneId,
        type: type ?? this.type,
        webpPath: webpPath ?? this.webpPath,
        thumbPath: thumbPath ?? this.thumbPath,
        sha256Original: sha256Original ?? this.sha256Original,
        sha256Webp: sha256Webp ?? this.sha256Webp,
        width: width ?? this.width,
        height: height ?? this.height,
        sizeBytes: sizeBytes ?? this.sizeBytes,
        capturedAt: capturedAt ?? this.capturedAt,
        lat: lat.present ? lat.value : this.lat,
        lng: lng.present ? lng.value : this.lng,
        accuracyM: accuracyM.present ? accuracyM.value : this.accuracyM,
        uploadState: uploadState ?? this.uploadState,
        stagingPath: stagingPath.present ? stagingPath.value : this.stagingPath,
        attempts: attempts ?? this.attempts,
        createdAt: createdAt ?? this.createdAt,
      );
  EvidenceEntry copyWithCompanion(EvidenceTableCompanion data) {
    return EvidenceEntry(
      id: data.id.present ? data.id.value : this.id,
      ownerUid: data.ownerUid.present ? data.ownerUid.value : this.ownerUid,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      sceneId: data.sceneId.present ? data.sceneId.value : this.sceneId,
      type: data.type.present ? data.type.value : this.type,
      webpPath: data.webpPath.present ? data.webpPath.value : this.webpPath,
      thumbPath: data.thumbPath.present ? data.thumbPath.value : this.thumbPath,
      sha256Original: data.sha256Original.present
          ? data.sha256Original.value
          : this.sha256Original,
      sha256Webp:
          data.sha256Webp.present ? data.sha256Webp.value : this.sha256Webp,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      capturedAt:
          data.capturedAt.present ? data.capturedAt.value : this.capturedAt,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      accuracyM: data.accuracyM.present ? data.accuracyM.value : this.accuracyM,
      uploadState:
          data.uploadState.present ? data.uploadState.value : this.uploadState,
      stagingPath:
          data.stagingPath.present ? data.stagingPath.value : this.stagingPath,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EvidenceEntry(')
          ..write('id: $id, ')
          ..write('ownerUid: $ownerUid, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('sceneId: $sceneId, ')
          ..write('type: $type, ')
          ..write('webpPath: $webpPath, ')
          ..write('thumbPath: $thumbPath, ')
          ..write('sha256Original: $sha256Original, ')
          ..write('sha256Webp: $sha256Webp, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('uploadState: $uploadState, ')
          ..write('stagingPath: $stagingPath, ')
          ..write('attempts: $attempts, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      ownerUid,
      vehicleId,
      sceneId,
      type,
      webpPath,
      thumbPath,
      sha256Original,
      sha256Webp,
      width,
      height,
      sizeBytes,
      capturedAt,
      lat,
      lng,
      accuracyM,
      uploadState,
      stagingPath,
      attempts,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EvidenceEntry &&
          other.id == this.id &&
          other.ownerUid == this.ownerUid &&
          other.vehicleId == this.vehicleId &&
          other.sceneId == this.sceneId &&
          other.type == this.type &&
          other.webpPath == this.webpPath &&
          other.thumbPath == this.thumbPath &&
          other.sha256Original == this.sha256Original &&
          other.sha256Webp == this.sha256Webp &&
          other.width == this.width &&
          other.height == this.height &&
          other.sizeBytes == this.sizeBytes &&
          other.capturedAt == this.capturedAt &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.accuracyM == this.accuracyM &&
          other.uploadState == this.uploadState &&
          other.stagingPath == this.stagingPath &&
          other.attempts == this.attempts &&
          other.createdAt == this.createdAt);
}

class EvidenceTableCompanion extends UpdateCompanion<EvidenceEntry> {
  final Value<String> id;
  final Value<String> ownerUid;
  final Value<String?> vehicleId;
  final Value<String?> sceneId;
  final Value<String> type;
  final Value<String> webpPath;
  final Value<String> thumbPath;
  final Value<String> sha256Original;
  final Value<String> sha256Webp;
  final Value<int> width;
  final Value<int> height;
  final Value<int> sizeBytes;
  final Value<int> capturedAt;
  final Value<double?> lat;
  final Value<double?> lng;
  final Value<double?> accuracyM;
  final Value<String> uploadState;
  final Value<String?> stagingPath;
  final Value<int> attempts;
  final Value<int> createdAt;
  final Value<int> rowid;
  const EvidenceTableCompanion({
    this.id = const Value.absent(),
    this.ownerUid = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.sceneId = const Value.absent(),
    this.type = const Value.absent(),
    this.webpPath = const Value.absent(),
    this.thumbPath = const Value.absent(),
    this.sha256Original = const Value.absent(),
    this.sha256Webp = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.uploadState = const Value.absent(),
    this.stagingPath = const Value.absent(),
    this.attempts = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EvidenceTableCompanion.insert({
    required String id,
    required String ownerUid,
    this.vehicleId = const Value.absent(),
    this.sceneId = const Value.absent(),
    required String type,
    required String webpPath,
    required String thumbPath,
    required String sha256Original,
    required String sha256Webp,
    required int width,
    required int height,
    required int sizeBytes,
    required int capturedAt,
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.uploadState = const Value.absent(),
    this.stagingPath = const Value.absent(),
    this.attempts = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        ownerUid = Value(ownerUid),
        type = Value(type),
        webpPath = Value(webpPath),
        thumbPath = Value(thumbPath),
        sha256Original = Value(sha256Original),
        sha256Webp = Value(sha256Webp),
        width = Value(width),
        height = Value(height),
        sizeBytes = Value(sizeBytes),
        capturedAt = Value(capturedAt),
        createdAt = Value(createdAt);
  static Insertable<EvidenceEntry> custom({
    Expression<String>? id,
    Expression<String>? ownerUid,
    Expression<String>? vehicleId,
    Expression<String>? sceneId,
    Expression<String>? type,
    Expression<String>? webpPath,
    Expression<String>? thumbPath,
    Expression<String>? sha256Original,
    Expression<String>? sha256Webp,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? sizeBytes,
    Expression<int>? capturedAt,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<double>? accuracyM,
    Expression<String>? uploadState,
    Expression<String>? stagingPath,
    Expression<int>? attempts,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUid != null) 'owner_uid': ownerUid,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (sceneId != null) 'scene_id': sceneId,
      if (type != null) 'type': type,
      if (webpPath != null) 'webp_path': webpPath,
      if (thumbPath != null) 'thumb_path': thumbPath,
      if (sha256Original != null) 'sha256_original': sha256Original,
      if (sha256Webp != null) 'sha256_webp': sha256Webp,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (accuracyM != null) 'accuracy_m': accuracyM,
      if (uploadState != null) 'upload_state': uploadState,
      if (stagingPath != null) 'staging_path': stagingPath,
      if (attempts != null) 'attempts': attempts,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EvidenceTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? ownerUid,
      Value<String?>? vehicleId,
      Value<String?>? sceneId,
      Value<String>? type,
      Value<String>? webpPath,
      Value<String>? thumbPath,
      Value<String>? sha256Original,
      Value<String>? sha256Webp,
      Value<int>? width,
      Value<int>? height,
      Value<int>? sizeBytes,
      Value<int>? capturedAt,
      Value<double?>? lat,
      Value<double?>? lng,
      Value<double?>? accuracyM,
      Value<String>? uploadState,
      Value<String?>? stagingPath,
      Value<int>? attempts,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return EvidenceTableCompanion(
      id: id ?? this.id,
      ownerUid: ownerUid ?? this.ownerUid,
      vehicleId: vehicleId ?? this.vehicleId,
      sceneId: sceneId ?? this.sceneId,
      type: type ?? this.type,
      webpPath: webpPath ?? this.webpPath,
      thumbPath: thumbPath ?? this.thumbPath,
      sha256Original: sha256Original ?? this.sha256Original,
      sha256Webp: sha256Webp ?? this.sha256Webp,
      width: width ?? this.width,
      height: height ?? this.height,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      capturedAt: capturedAt ?? this.capturedAt,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      accuracyM: accuracyM ?? this.accuracyM,
      uploadState: uploadState ?? this.uploadState,
      stagingPath: stagingPath ?? this.stagingPath,
      attempts: attempts ?? this.attempts,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerUid.present) {
      map['owner_uid'] = Variable<String>(ownerUid.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (sceneId.present) {
      map['scene_id'] = Variable<String>(sceneId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (webpPath.present) {
      map['webp_path'] = Variable<String>(webpPath.value);
    }
    if (thumbPath.present) {
      map['thumb_path'] = Variable<String>(thumbPath.value);
    }
    if (sha256Original.present) {
      map['sha256_original'] = Variable<String>(sha256Original.value);
    }
    if (sha256Webp.present) {
      map['sha256_webp'] = Variable<String>(sha256Webp.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<int>(capturedAt.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (accuracyM.present) {
      map['accuracy_m'] = Variable<double>(accuracyM.value);
    }
    if (uploadState.present) {
      map['upload_state'] = Variable<String>(uploadState.value);
    }
    if (stagingPath.present) {
      map['staging_path'] = Variable<String>(stagingPath.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EvidenceTableCompanion(')
          ..write('id: $id, ')
          ..write('ownerUid: $ownerUid, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('sceneId: $sceneId, ')
          ..write('type: $type, ')
          ..write('webpPath: $webpPath, ')
          ..write('thumbPath: $thumbPath, ')
          ..write('sha256Original: $sha256Original, ')
          ..write('sha256Webp: $sha256Webp, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('uploadState: $uploadState, ')
          ..write('stagingPath: $stagingPath, ')
          ..write('attempts: $attempts, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClaimDraftTableTable extends ClaimDraftTable
    with TableInfo<$ClaimDraftTableTable, ClaimDraftEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClaimDraftTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ownerUidMeta =
      const VerificationMeta('ownerUid');
  @override
  late final GeneratedColumn<String> ownerUid = GeneratedColumn<String>(
      'owner_uid', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _schemaIdMeta =
      const VerificationMeta('schemaId');
  @override
  late final GeneratedColumn<String> schemaId = GeneratedColumn<String>(
      'schema_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _schemaVersionMeta =
      const VerificationMeta('schemaVersion');
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
      'schema_version', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _vehicleIdMeta =
      const VerificationMeta('vehicleId');
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
      'vehicle_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES vehicle (id) ON DELETE SET NULL'));
  static const VerificationMeta _currentStepMeta =
      const VerificationMeta('currentStep');
  @override
  late final GeneratedColumn<int> currentStep = GeneratedColumn<int>(
      'current_step', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints:
          'NOT NULL DEFAULT \'draft\' CHECK (status IN (\'draft\',\'queued\',\'sent\'))',
      defaultValue: const CustomExpression('\'draft\''));
  static const VerificationMeta _clientRequestIdMeta =
      const VerificationMeta('clientRequestId');
  @override
  late final GeneratedColumn<String> clientRequestId = GeneratedColumn<String>(
      'client_request_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _serverClaimIdMeta =
      const VerificationMeta('serverClaimId');
  @override
  late final GeneratedColumn<String> serverClaimId = GeneratedColumn<String>(
      'server_claim_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        ownerUid,
        schemaId,
        schemaVersion,
        vehicleId,
        currentStep,
        status,
        clientRequestId,
        serverClaimId,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'claim_draft';
  @override
  VerificationContext validateIntegrity(Insertable<ClaimDraftEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_uid')) {
      context.handle(_ownerUidMeta,
          ownerUid.isAcceptableOrUnknown(data['owner_uid']!, _ownerUidMeta));
    } else if (isInserting) {
      context.missing(_ownerUidMeta);
    }
    if (data.containsKey('schema_id')) {
      context.handle(_schemaIdMeta,
          schemaId.isAcceptableOrUnknown(data['schema_id']!, _schemaIdMeta));
    } else if (isInserting) {
      context.missing(_schemaIdMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
          _schemaVersionMeta,
          schemaVersion.isAcceptableOrUnknown(
              data['schema_version']!, _schemaVersionMeta));
    } else if (isInserting) {
      context.missing(_schemaVersionMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(_vehicleIdMeta,
          vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta));
    }
    if (data.containsKey('current_step')) {
      context.handle(
          _currentStepMeta,
          currentStep.isAcceptableOrUnknown(
              data['current_step']!, _currentStepMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('client_request_id')) {
      context.handle(
          _clientRequestIdMeta,
          clientRequestId.isAcceptableOrUnknown(
              data['client_request_id']!, _clientRequestIdMeta));
    } else if (isInserting) {
      context.missing(_clientRequestIdMeta);
    }
    if (data.containsKey('server_claim_id')) {
      context.handle(
          _serverClaimIdMeta,
          serverClaimId.isAcceptableOrUnknown(
              data['server_claim_id']!, _serverClaimIdMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClaimDraftEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClaimDraftEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      ownerUid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_uid'])!,
      schemaId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}schema_id'])!,
      schemaVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}schema_version'])!,
      vehicleId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vehicle_id']),
      currentStep: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}current_step'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      clientRequestId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}client_request_id'])!,
      serverClaimId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}server_claim_id']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ClaimDraftTableTable createAlias(String alias) {
    return $ClaimDraftTableTable(attachedDatabase, alias);
  }
}

class ClaimDraftEntry extends DataClass implements Insertable<ClaimDraftEntry> {
  final String id;
  final String ownerUid;
  final String schemaId;
  final int schemaVersion;
  final String? vehicleId;
  final int currentStep;
  final String status;
  final String clientRequestId;
  final String? serverClaimId;
  final int createdAt;
  final int updatedAt;
  const ClaimDraftEntry(
      {required this.id,
      required this.ownerUid,
      required this.schemaId,
      required this.schemaVersion,
      this.vehicleId,
      required this.currentStep,
      required this.status,
      required this.clientRequestId,
      this.serverClaimId,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_uid'] = Variable<String>(ownerUid);
    map['schema_id'] = Variable<String>(schemaId);
    map['schema_version'] = Variable<int>(schemaVersion);
    if (!nullToAbsent || vehicleId != null) {
      map['vehicle_id'] = Variable<String>(vehicleId);
    }
    map['current_step'] = Variable<int>(currentStep);
    map['status'] = Variable<String>(status);
    map['client_request_id'] = Variable<String>(clientRequestId);
    if (!nullToAbsent || serverClaimId != null) {
      map['server_claim_id'] = Variable<String>(serverClaimId);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ClaimDraftTableCompanion toCompanion(bool nullToAbsent) {
    return ClaimDraftTableCompanion(
      id: Value(id),
      ownerUid: Value(ownerUid),
      schemaId: Value(schemaId),
      schemaVersion: Value(schemaVersion),
      vehicleId: vehicleId == null && nullToAbsent
          ? const Value.absent()
          : Value(vehicleId),
      currentStep: Value(currentStep),
      status: Value(status),
      clientRequestId: Value(clientRequestId),
      serverClaimId: serverClaimId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverClaimId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ClaimDraftEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClaimDraftEntry(
      id: serializer.fromJson<String>(json['id']),
      ownerUid: serializer.fromJson<String>(json['ownerUid']),
      schemaId: serializer.fromJson<String>(json['schemaId']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      vehicleId: serializer.fromJson<String?>(json['vehicleId']),
      currentStep: serializer.fromJson<int>(json['currentStep']),
      status: serializer.fromJson<String>(json['status']),
      clientRequestId: serializer.fromJson<String>(json['clientRequestId']),
      serverClaimId: serializer.fromJson<String?>(json['serverClaimId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerUid': serializer.toJson<String>(ownerUid),
      'schemaId': serializer.toJson<String>(schemaId),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'vehicleId': serializer.toJson<String?>(vehicleId),
      'currentStep': serializer.toJson<int>(currentStep),
      'status': serializer.toJson<String>(status),
      'clientRequestId': serializer.toJson<String>(clientRequestId),
      'serverClaimId': serializer.toJson<String?>(serverClaimId),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ClaimDraftEntry copyWith(
          {String? id,
          String? ownerUid,
          String? schemaId,
          int? schemaVersion,
          Value<String?> vehicleId = const Value.absent(),
          int? currentStep,
          String? status,
          String? clientRequestId,
          Value<String?> serverClaimId = const Value.absent(),
          int? createdAt,
          int? updatedAt}) =>
      ClaimDraftEntry(
        id: id ?? this.id,
        ownerUid: ownerUid ?? this.ownerUid,
        schemaId: schemaId ?? this.schemaId,
        schemaVersion: schemaVersion ?? this.schemaVersion,
        vehicleId: vehicleId.present ? vehicleId.value : this.vehicleId,
        currentStep: currentStep ?? this.currentStep,
        status: status ?? this.status,
        clientRequestId: clientRequestId ?? this.clientRequestId,
        serverClaimId:
            serverClaimId.present ? serverClaimId.value : this.serverClaimId,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ClaimDraftEntry copyWithCompanion(ClaimDraftTableCompanion data) {
    return ClaimDraftEntry(
      id: data.id.present ? data.id.value : this.id,
      ownerUid: data.ownerUid.present ? data.ownerUid.value : this.ownerUid,
      schemaId: data.schemaId.present ? data.schemaId.value : this.schemaId,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      currentStep:
          data.currentStep.present ? data.currentStep.value : this.currentStep,
      status: data.status.present ? data.status.value : this.status,
      clientRequestId: data.clientRequestId.present
          ? data.clientRequestId.value
          : this.clientRequestId,
      serverClaimId: data.serverClaimId.present
          ? data.serverClaimId.value
          : this.serverClaimId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClaimDraftEntry(')
          ..write('id: $id, ')
          ..write('ownerUid: $ownerUid, ')
          ..write('schemaId: $schemaId, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('currentStep: $currentStep, ')
          ..write('status: $status, ')
          ..write('clientRequestId: $clientRequestId, ')
          ..write('serverClaimId: $serverClaimId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      ownerUid,
      schemaId,
      schemaVersion,
      vehicleId,
      currentStep,
      status,
      clientRequestId,
      serverClaimId,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClaimDraftEntry &&
          other.id == this.id &&
          other.ownerUid == this.ownerUid &&
          other.schemaId == this.schemaId &&
          other.schemaVersion == this.schemaVersion &&
          other.vehicleId == this.vehicleId &&
          other.currentStep == this.currentStep &&
          other.status == this.status &&
          other.clientRequestId == this.clientRequestId &&
          other.serverClaimId == this.serverClaimId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ClaimDraftTableCompanion extends UpdateCompanion<ClaimDraftEntry> {
  final Value<String> id;
  final Value<String> ownerUid;
  final Value<String> schemaId;
  final Value<int> schemaVersion;
  final Value<String?> vehicleId;
  final Value<int> currentStep;
  final Value<String> status;
  final Value<String> clientRequestId;
  final Value<String?> serverClaimId;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ClaimDraftTableCompanion({
    this.id = const Value.absent(),
    this.ownerUid = const Value.absent(),
    this.schemaId = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.currentStep = const Value.absent(),
    this.status = const Value.absent(),
    this.clientRequestId = const Value.absent(),
    this.serverClaimId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClaimDraftTableCompanion.insert({
    required String id,
    required String ownerUid,
    required String schemaId,
    required int schemaVersion,
    this.vehicleId = const Value.absent(),
    this.currentStep = const Value.absent(),
    this.status = const Value.absent(),
    required String clientRequestId,
    this.serverClaimId = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        ownerUid = Value(ownerUid),
        schemaId = Value(schemaId),
        schemaVersion = Value(schemaVersion),
        clientRequestId = Value(clientRequestId),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<ClaimDraftEntry> custom({
    Expression<String>? id,
    Expression<String>? ownerUid,
    Expression<String>? schemaId,
    Expression<int>? schemaVersion,
    Expression<String>? vehicleId,
    Expression<int>? currentStep,
    Expression<String>? status,
    Expression<String>? clientRequestId,
    Expression<String>? serverClaimId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUid != null) 'owner_uid': ownerUid,
      if (schemaId != null) 'schema_id': schemaId,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (currentStep != null) 'current_step': currentStep,
      if (status != null) 'status': status,
      if (clientRequestId != null) 'client_request_id': clientRequestId,
      if (serverClaimId != null) 'server_claim_id': serverClaimId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClaimDraftTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? ownerUid,
      Value<String>? schemaId,
      Value<int>? schemaVersion,
      Value<String?>? vehicleId,
      Value<int>? currentStep,
      Value<String>? status,
      Value<String>? clientRequestId,
      Value<String?>? serverClaimId,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return ClaimDraftTableCompanion(
      id: id ?? this.id,
      ownerUid: ownerUid ?? this.ownerUid,
      schemaId: schemaId ?? this.schemaId,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      vehicleId: vehicleId ?? this.vehicleId,
      currentStep: currentStep ?? this.currentStep,
      status: status ?? this.status,
      clientRequestId: clientRequestId ?? this.clientRequestId,
      serverClaimId: serverClaimId ?? this.serverClaimId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerUid.present) {
      map['owner_uid'] = Variable<String>(ownerUid.value);
    }
    if (schemaId.present) {
      map['schema_id'] = Variable<String>(schemaId.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (currentStep.present) {
      map['current_step'] = Variable<int>(currentStep.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (clientRequestId.present) {
      map['client_request_id'] = Variable<String>(clientRequestId.value);
    }
    if (serverClaimId.present) {
      map['server_claim_id'] = Variable<String>(serverClaimId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClaimDraftTableCompanion(')
          ..write('id: $id, ')
          ..write('ownerUid: $ownerUid, ')
          ..write('schemaId: $schemaId, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('currentStep: $currentStep, ')
          ..write('status: $status, ')
          ..write('clientRequestId: $clientRequestId, ')
          ..write('serverClaimId: $serverClaimId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftAnswerTableTable extends DraftAnswerTable
    with TableInfo<$DraftAnswerTableTable, DraftAnswerEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftAnswerTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _draftIdMeta =
      const VerificationMeta('draftId');
  @override
  late final GeneratedColumn<String> draftId = GeneratedColumn<String>(
      'draft_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES claim_draft (id) ON DELETE CASCADE'));
  static const VerificationMeta _groupKeyMeta =
      const VerificationMeta('groupKey');
  @override
  late final GeneratedColumn<String> groupKey = GeneratedColumn<String>(
      'group_key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _groupIndexMeta =
      const VerificationMeta('groupIndex');
  @override
  late final GeneratedColumn<int> groupIndex = GeneratedColumn<int>(
      'group_index', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _fieldKeyMeta =
      const VerificationMeta('fieldKey');
  @override
  late final GeneratedColumn<String> fieldKey = GeneratedColumn<String>(
      'field_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueJsonMeta =
      const VerificationMeta('valueJson');
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
      'value_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [draftId, groupKey, groupIndex, fieldKey, valueJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft_answer';
  @override
  VerificationContext validateIntegrity(Insertable<DraftAnswerEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('draft_id')) {
      context.handle(_draftIdMeta,
          draftId.isAcceptableOrUnknown(data['draft_id']!, _draftIdMeta));
    } else if (isInserting) {
      context.missing(_draftIdMeta);
    }
    if (data.containsKey('group_key')) {
      context.handle(_groupKeyMeta,
          groupKey.isAcceptableOrUnknown(data['group_key']!, _groupKeyMeta));
    }
    if (data.containsKey('group_index')) {
      context.handle(
          _groupIndexMeta,
          groupIndex.isAcceptableOrUnknown(
              data['group_index']!, _groupIndexMeta));
    }
    if (data.containsKey('field_key')) {
      context.handle(_fieldKeyMeta,
          fieldKey.isAcceptableOrUnknown(data['field_key']!, _fieldKeyMeta));
    } else if (isInserting) {
      context.missing(_fieldKeyMeta);
    }
    if (data.containsKey('value_json')) {
      context.handle(_valueJsonMeta,
          valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta));
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey =>
      {draftId, groupKey, groupIndex, fieldKey};
  @override
  DraftAnswerEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftAnswerEntry(
      draftId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}draft_id'])!,
      groupKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}group_key'])!,
      groupIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}group_index'])!,
      fieldKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}field_key'])!,
      valueJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value_json'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $DraftAnswerTableTable createAlias(String alias) {
    return $DraftAnswerTableTable(attachedDatabase, alias);
  }
}

class DraftAnswerEntry extends DataClass
    implements Insertable<DraftAnswerEntry> {
  final String draftId;
  final String groupKey;
  final int groupIndex;
  final String fieldKey;
  final String valueJson;
  final int updatedAt;
  const DraftAnswerEntry(
      {required this.draftId,
      required this.groupKey,
      required this.groupIndex,
      required this.fieldKey,
      required this.valueJson,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['draft_id'] = Variable<String>(draftId);
    map['group_key'] = Variable<String>(groupKey);
    map['group_index'] = Variable<int>(groupIndex);
    map['field_key'] = Variable<String>(fieldKey);
    map['value_json'] = Variable<String>(valueJson);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DraftAnswerTableCompanion toCompanion(bool nullToAbsent) {
    return DraftAnswerTableCompanion(
      draftId: Value(draftId),
      groupKey: Value(groupKey),
      groupIndex: Value(groupIndex),
      fieldKey: Value(fieldKey),
      valueJson: Value(valueJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory DraftAnswerEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftAnswerEntry(
      draftId: serializer.fromJson<String>(json['draftId']),
      groupKey: serializer.fromJson<String>(json['groupKey']),
      groupIndex: serializer.fromJson<int>(json['groupIndex']),
      fieldKey: serializer.fromJson<String>(json['fieldKey']),
      valueJson: serializer.fromJson<String>(json['valueJson']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'draftId': serializer.toJson<String>(draftId),
      'groupKey': serializer.toJson<String>(groupKey),
      'groupIndex': serializer.toJson<int>(groupIndex),
      'fieldKey': serializer.toJson<String>(fieldKey),
      'valueJson': serializer.toJson<String>(valueJson),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DraftAnswerEntry copyWith(
          {String? draftId,
          String? groupKey,
          int? groupIndex,
          String? fieldKey,
          String? valueJson,
          int? updatedAt}) =>
      DraftAnswerEntry(
        draftId: draftId ?? this.draftId,
        groupKey: groupKey ?? this.groupKey,
        groupIndex: groupIndex ?? this.groupIndex,
        fieldKey: fieldKey ?? this.fieldKey,
        valueJson: valueJson ?? this.valueJson,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  DraftAnswerEntry copyWithCompanion(DraftAnswerTableCompanion data) {
    return DraftAnswerEntry(
      draftId: data.draftId.present ? data.draftId.value : this.draftId,
      groupKey: data.groupKey.present ? data.groupKey.value : this.groupKey,
      groupIndex:
          data.groupIndex.present ? data.groupIndex.value : this.groupIndex,
      fieldKey: data.fieldKey.present ? data.fieldKey.value : this.fieldKey,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftAnswerEntry(')
          ..write('draftId: $draftId, ')
          ..write('groupKey: $groupKey, ')
          ..write('groupIndex: $groupIndex, ')
          ..write('fieldKey: $fieldKey, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      draftId, groupKey, groupIndex, fieldKey, valueJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftAnswerEntry &&
          other.draftId == this.draftId &&
          other.groupKey == this.groupKey &&
          other.groupIndex == this.groupIndex &&
          other.fieldKey == this.fieldKey &&
          other.valueJson == this.valueJson &&
          other.updatedAt == this.updatedAt);
}

class DraftAnswerTableCompanion extends UpdateCompanion<DraftAnswerEntry> {
  final Value<String> draftId;
  final Value<String> groupKey;
  final Value<int> groupIndex;
  final Value<String> fieldKey;
  final Value<String> valueJson;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const DraftAnswerTableCompanion({
    this.draftId = const Value.absent(),
    this.groupKey = const Value.absent(),
    this.groupIndex = const Value.absent(),
    this.fieldKey = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftAnswerTableCompanion.insert({
    required String draftId,
    this.groupKey = const Value.absent(),
    this.groupIndex = const Value.absent(),
    required String fieldKey,
    required String valueJson,
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : draftId = Value(draftId),
        fieldKey = Value(fieldKey),
        valueJson = Value(valueJson),
        updatedAt = Value(updatedAt);
  static Insertable<DraftAnswerEntry> custom({
    Expression<String>? draftId,
    Expression<String>? groupKey,
    Expression<int>? groupIndex,
    Expression<String>? fieldKey,
    Expression<String>? valueJson,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (draftId != null) 'draft_id': draftId,
      if (groupKey != null) 'group_key': groupKey,
      if (groupIndex != null) 'group_index': groupIndex,
      if (fieldKey != null) 'field_key': fieldKey,
      if (valueJson != null) 'value_json': valueJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftAnswerTableCompanion copyWith(
      {Value<String>? draftId,
      Value<String>? groupKey,
      Value<int>? groupIndex,
      Value<String>? fieldKey,
      Value<String>? valueJson,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return DraftAnswerTableCompanion(
      draftId: draftId ?? this.draftId,
      groupKey: groupKey ?? this.groupKey,
      groupIndex: groupIndex ?? this.groupIndex,
      fieldKey: fieldKey ?? this.fieldKey,
      valueJson: valueJson ?? this.valueJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (draftId.present) {
      map['draft_id'] = Variable<String>(draftId.value);
    }
    if (groupKey.present) {
      map['group_key'] = Variable<String>(groupKey.value);
    }
    if (groupIndex.present) {
      map['group_index'] = Variable<int>(groupIndex.value);
    }
    if (fieldKey.present) {
      map['field_key'] = Variable<String>(fieldKey.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftAnswerTableCompanion(')
          ..write('draftId: $draftId, ')
          ..write('groupKey: $groupKey, ')
          ..write('groupIndex: $groupIndex, ')
          ..write('fieldKey: $fieldKey, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EvidenceLinkTableTable extends EvidenceLinkTable
    with TableInfo<$EvidenceLinkTableTable, EvidenceLinkEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EvidenceLinkTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _evidenceIdMeta =
      const VerificationMeta('evidenceId');
  @override
  late final GeneratedColumn<String> evidenceId = GeneratedColumn<String>(
      'evidence_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES evidence (id) ON DELETE CASCADE'));
  static const VerificationMeta _draftIdMeta =
      const VerificationMeta('draftId');
  @override
  late final GeneratedColumn<String> draftId = GeneratedColumn<String>(
      'draft_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES claim_draft (id) ON DELETE CASCADE'));
  static const VerificationMeta _claimIdMeta =
      const VerificationMeta('claimId');
  @override
  late final GeneratedColumn<String> claimId = GeneratedColumn<String>(
      'claim_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _slotKeyMeta =
      const VerificationMeta('slotKey');
  @override
  late final GeneratedColumn<String> slotKey = GeneratedColumn<String>(
      'slot_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _addedLaterMeta =
      const VerificationMeta('addedLater');
  @override
  late final GeneratedColumn<int> addedLater = GeneratedColumn<int>(
      'added_later', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT 0 CHECK (added_later IN (0,1))',
      defaultValue: const CustomExpression('0'));
  static const VerificationMeta _attachedAtMeta =
      const VerificationMeta('attachedAt');
  @override
  late final GeneratedColumn<int> attachedAt = GeneratedColumn<int>(
      'attached_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, evidenceId, draftId, claimId, slotKey, addedLater, attachedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'evidence_link';
  @override
  VerificationContext validateIntegrity(Insertable<EvidenceLinkEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('evidence_id')) {
      context.handle(
          _evidenceIdMeta,
          evidenceId.isAcceptableOrUnknown(
              data['evidence_id']!, _evidenceIdMeta));
    } else if (isInserting) {
      context.missing(_evidenceIdMeta);
    }
    if (data.containsKey('draft_id')) {
      context.handle(_draftIdMeta,
          draftId.isAcceptableOrUnknown(data['draft_id']!, _draftIdMeta));
    }
    if (data.containsKey('claim_id')) {
      context.handle(_claimIdMeta,
          claimId.isAcceptableOrUnknown(data['claim_id']!, _claimIdMeta));
    }
    if (data.containsKey('slot_key')) {
      context.handle(_slotKeyMeta,
          slotKey.isAcceptableOrUnknown(data['slot_key']!, _slotKeyMeta));
    } else if (isInserting) {
      context.missing(_slotKeyMeta);
    }
    if (data.containsKey('added_later')) {
      context.handle(
          _addedLaterMeta,
          addedLater.isAcceptableOrUnknown(
              data['added_later']!, _addedLaterMeta));
    }
    if (data.containsKey('attached_at')) {
      context.handle(
          _attachedAtMeta,
          attachedAt.isAcceptableOrUnknown(
              data['attached_at']!, _attachedAtMeta));
    } else if (isInserting) {
      context.missing(_attachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EvidenceLinkEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EvidenceLinkEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      evidenceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}evidence_id'])!,
      draftId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}draft_id']),
      claimId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}claim_id']),
      slotKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}slot_key'])!,
      addedLater: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}added_later'])!,
      attachedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attached_at'])!,
    );
  }

  @override
  $EvidenceLinkTableTable createAlias(String alias) {
    return $EvidenceLinkTableTable(attachedDatabase, alias);
  }
}

class EvidenceLinkEntry extends DataClass
    implements Insertable<EvidenceLinkEntry> {
  final String id;
  final String evidenceId;
  final String? draftId;
  final String? claimId;
  final String slotKey;
  final int addedLater;
  final int attachedAt;
  const EvidenceLinkEntry(
      {required this.id,
      required this.evidenceId,
      this.draftId,
      this.claimId,
      required this.slotKey,
      required this.addedLater,
      required this.attachedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['evidence_id'] = Variable<String>(evidenceId);
    if (!nullToAbsent || draftId != null) {
      map['draft_id'] = Variable<String>(draftId);
    }
    if (!nullToAbsent || claimId != null) {
      map['claim_id'] = Variable<String>(claimId);
    }
    map['slot_key'] = Variable<String>(slotKey);
    map['added_later'] = Variable<int>(addedLater);
    map['attached_at'] = Variable<int>(attachedAt);
    return map;
  }

  EvidenceLinkTableCompanion toCompanion(bool nullToAbsent) {
    return EvidenceLinkTableCompanion(
      id: Value(id),
      evidenceId: Value(evidenceId),
      draftId: draftId == null && nullToAbsent
          ? const Value.absent()
          : Value(draftId),
      claimId: claimId == null && nullToAbsent
          ? const Value.absent()
          : Value(claimId),
      slotKey: Value(slotKey),
      addedLater: Value(addedLater),
      attachedAt: Value(attachedAt),
    );
  }

  factory EvidenceLinkEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EvidenceLinkEntry(
      id: serializer.fromJson<String>(json['id']),
      evidenceId: serializer.fromJson<String>(json['evidenceId']),
      draftId: serializer.fromJson<String?>(json['draftId']),
      claimId: serializer.fromJson<String?>(json['claimId']),
      slotKey: serializer.fromJson<String>(json['slotKey']),
      addedLater: serializer.fromJson<int>(json['addedLater']),
      attachedAt: serializer.fromJson<int>(json['attachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'evidenceId': serializer.toJson<String>(evidenceId),
      'draftId': serializer.toJson<String?>(draftId),
      'claimId': serializer.toJson<String?>(claimId),
      'slotKey': serializer.toJson<String>(slotKey),
      'addedLater': serializer.toJson<int>(addedLater),
      'attachedAt': serializer.toJson<int>(attachedAt),
    };
  }

  EvidenceLinkEntry copyWith(
          {String? id,
          String? evidenceId,
          Value<String?> draftId = const Value.absent(),
          Value<String?> claimId = const Value.absent(),
          String? slotKey,
          int? addedLater,
          int? attachedAt}) =>
      EvidenceLinkEntry(
        id: id ?? this.id,
        evidenceId: evidenceId ?? this.evidenceId,
        draftId: draftId.present ? draftId.value : this.draftId,
        claimId: claimId.present ? claimId.value : this.claimId,
        slotKey: slotKey ?? this.slotKey,
        addedLater: addedLater ?? this.addedLater,
        attachedAt: attachedAt ?? this.attachedAt,
      );
  EvidenceLinkEntry copyWithCompanion(EvidenceLinkTableCompanion data) {
    return EvidenceLinkEntry(
      id: data.id.present ? data.id.value : this.id,
      evidenceId:
          data.evidenceId.present ? data.evidenceId.value : this.evidenceId,
      draftId: data.draftId.present ? data.draftId.value : this.draftId,
      claimId: data.claimId.present ? data.claimId.value : this.claimId,
      slotKey: data.slotKey.present ? data.slotKey.value : this.slotKey,
      addedLater:
          data.addedLater.present ? data.addedLater.value : this.addedLater,
      attachedAt:
          data.attachedAt.present ? data.attachedAt.value : this.attachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EvidenceLinkEntry(')
          ..write('id: $id, ')
          ..write('evidenceId: $evidenceId, ')
          ..write('draftId: $draftId, ')
          ..write('claimId: $claimId, ')
          ..write('slotKey: $slotKey, ')
          ..write('addedLater: $addedLater, ')
          ..write('attachedAt: $attachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, evidenceId, draftId, claimId, slotKey, addedLater, attachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EvidenceLinkEntry &&
          other.id == this.id &&
          other.evidenceId == this.evidenceId &&
          other.draftId == this.draftId &&
          other.claimId == this.claimId &&
          other.slotKey == this.slotKey &&
          other.addedLater == this.addedLater &&
          other.attachedAt == this.attachedAt);
}

class EvidenceLinkTableCompanion extends UpdateCompanion<EvidenceLinkEntry> {
  final Value<String> id;
  final Value<String> evidenceId;
  final Value<String?> draftId;
  final Value<String?> claimId;
  final Value<String> slotKey;
  final Value<int> addedLater;
  final Value<int> attachedAt;
  final Value<int> rowid;
  const EvidenceLinkTableCompanion({
    this.id = const Value.absent(),
    this.evidenceId = const Value.absent(),
    this.draftId = const Value.absent(),
    this.claimId = const Value.absent(),
    this.slotKey = const Value.absent(),
    this.addedLater = const Value.absent(),
    this.attachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EvidenceLinkTableCompanion.insert({
    required String id,
    required String evidenceId,
    this.draftId = const Value.absent(),
    this.claimId = const Value.absent(),
    required String slotKey,
    this.addedLater = const Value.absent(),
    required int attachedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        evidenceId = Value(evidenceId),
        slotKey = Value(slotKey),
        attachedAt = Value(attachedAt);
  static Insertable<EvidenceLinkEntry> custom({
    Expression<String>? id,
    Expression<String>? evidenceId,
    Expression<String>? draftId,
    Expression<String>? claimId,
    Expression<String>? slotKey,
    Expression<int>? addedLater,
    Expression<int>? attachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (evidenceId != null) 'evidence_id': evidenceId,
      if (draftId != null) 'draft_id': draftId,
      if (claimId != null) 'claim_id': claimId,
      if (slotKey != null) 'slot_key': slotKey,
      if (addedLater != null) 'added_later': addedLater,
      if (attachedAt != null) 'attached_at': attachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EvidenceLinkTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? evidenceId,
      Value<String?>? draftId,
      Value<String?>? claimId,
      Value<String>? slotKey,
      Value<int>? addedLater,
      Value<int>? attachedAt,
      Value<int>? rowid}) {
    return EvidenceLinkTableCompanion(
      id: id ?? this.id,
      evidenceId: evidenceId ?? this.evidenceId,
      draftId: draftId ?? this.draftId,
      claimId: claimId ?? this.claimId,
      slotKey: slotKey ?? this.slotKey,
      addedLater: addedLater ?? this.addedLater,
      attachedAt: attachedAt ?? this.attachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (evidenceId.present) {
      map['evidence_id'] = Variable<String>(evidenceId.value);
    }
    if (draftId.present) {
      map['draft_id'] = Variable<String>(draftId.value);
    }
    if (claimId.present) {
      map['claim_id'] = Variable<String>(claimId.value);
    }
    if (slotKey.present) {
      map['slot_key'] = Variable<String>(slotKey.value);
    }
    if (addedLater.present) {
      map['added_later'] = Variable<int>(addedLater.value);
    }
    if (attachedAt.present) {
      map['attached_at'] = Variable<int>(attachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EvidenceLinkTableCompanion(')
          ..write('id: $id, ')
          ..write('evidenceId: $evidenceId, ')
          ..write('draftId: $draftId, ')
          ..write('claimId: $claimId, ')
          ..write('slotKey: $slotKey, ')
          ..write('addedLater: $addedLater, ')
          ..write('attachedAt: $attachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTableTable extends OutboxTable
    with TableInfo<$OutboxTableTable, OutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
      'state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL CHECK (state IN (\'pending\',\'running\',\'done\',\'failed\'))');
  static const VerificationMeta _attemptsMeta =
      const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
      'attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _nextAttemptAtMeta =
      const VerificationMeta('nextAttemptAt');
  @override
  late final GeneratedColumn<int> nextAttemptAt = GeneratedColumn<int>(
      'next_attempt_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _idempotencyKeyMeta =
      const VerificationMeta('idempotencyKey');
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
      'idempotency_key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        type,
        payloadJson,
        state,
        attempts,
        nextAttemptAt,
        lastError,
        idempotencyKey,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
          _stateMeta, state.isAcceptableOrUnknown(data['state']!, _stateMeta));
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta,
          attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
          _nextAttemptAtMeta,
          nextAttemptAt.isAcceptableOrUnknown(
              data['next_attempt_at']!, _nextAttemptAtMeta));
    } else if (isInserting) {
      context.missing(_nextAttemptAtMeta);
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
          _idempotencyKeyMeta,
          idempotencyKey.isAcceptableOrUnknown(
              data['idempotency_key']!, _idempotencyKeyMeta));
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      state: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state'])!,
      attempts: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      nextAttemptAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}next_attempt_at'])!,
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      idempotencyKey: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}idempotency_key'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $OutboxTableTable createAlias(String alias) {
    return $OutboxTableTable(attachedDatabase, alias);
  }
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  final String id;
  final String type;
  final String payloadJson;
  final String state;
  final int attempts;
  final int nextAttemptAt;
  final String? lastError;
  final String idempotencyKey;
  final int createdAt;
  const OutboxEntry(
      {required this.id,
      required this.type,
      required this.payloadJson,
      required this.state,
      required this.attempts,
      required this.nextAttemptAt,
      this.lastError,
      required this.idempotencyKey,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['payload_json'] = Variable<String>(payloadJson);
    map['state'] = Variable<String>(state);
    map['attempts'] = Variable<int>(attempts);
    map['next_attempt_at'] = Variable<int>(nextAttemptAt);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  OutboxTableCompanion toCompanion(bool nullToAbsent) {
    return OutboxTableCompanion(
      id: Value(id),
      type: Value(type),
      payloadJson: Value(payloadJson),
      state: Value(state),
      attempts: Value(attempts),
      nextAttemptAt: Value(nextAttemptAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      idempotencyKey: Value(idempotencyKey),
      createdAt: Value(createdAt),
    );
  }

  factory OutboxEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      state: serializer.fromJson<String>(json['state']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<int>(json['nextAttemptAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'state': serializer.toJson<String>(state),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<int>(nextAttemptAt),
      'lastError': serializer.toJson<String?>(lastError),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  OutboxEntry copyWith(
          {String? id,
          String? type,
          String? payloadJson,
          String? state,
          int? attempts,
          int? nextAttemptAt,
          Value<String?> lastError = const Value.absent(),
          String? idempotencyKey,
          int? createdAt}) =>
      OutboxEntry(
        id: id ?? this.id,
        type: type ?? this.type,
        payloadJson: payloadJson ?? this.payloadJson,
        state: state ?? this.state,
        attempts: attempts ?? this.attempts,
        nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
        lastError: lastError.present ? lastError.value : this.lastError,
        idempotencyKey: idempotencyKey ?? this.idempotencyKey,
        createdAt: createdAt ?? this.createdAt,
      );
  OutboxEntry copyWithCompanion(OutboxTableCompanion data) {
    return OutboxEntry(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      state: data.state.present ? data.state.value : this.state,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, type, payloadJson, state, attempts,
      nextAttemptAt, lastError, idempotencyKey, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.id == this.id &&
          other.type == this.type &&
          other.payloadJson == this.payloadJson &&
          other.state == this.state &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastError == this.lastError &&
          other.idempotencyKey == this.idempotencyKey &&
          other.createdAt == this.createdAt);
}

class OutboxTableCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<String> id;
  final Value<String> type;
  final Value<String> payloadJson;
  final Value<String> state;
  final Value<int> attempts;
  final Value<int> nextAttemptAt;
  final Value<String?> lastError;
  final Value<String> idempotencyKey;
  final Value<int> createdAt;
  final Value<int> rowid;
  const OutboxTableCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.state = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxTableCompanion.insert({
    required String id,
    required String type,
    required String payloadJson,
    required String state,
    this.attempts = const Value.absent(),
    required int nextAttemptAt,
    this.lastError = const Value.absent(),
    required String idempotencyKey,
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        type = Value(type),
        payloadJson = Value(payloadJson),
        state = Value(state),
        nextAttemptAt = Value(nextAttemptAt),
        idempotencyKey = Value(idempotencyKey),
        createdAt = Value(createdAt);
  static Insertable<OutboxEntry> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? payloadJson,
    Expression<String>? state,
    Expression<int>? attempts,
    Expression<int>? nextAttemptAt,
    Expression<String>? lastError,
    Expression<String>? idempotencyKey,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (state != null) 'state': state,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (lastError != null) 'last_error': lastError,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? type,
      Value<String>? payloadJson,
      Value<String>? state,
      Value<int>? attempts,
      Value<int>? nextAttemptAt,
      Value<String?>? lastError,
      Value<String>? idempotencyKey,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return OutboxTableCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      payloadJson: payloadJson ?? this.payloadJson,
      state: state ?? this.state,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastError: lastError ?? this.lastError,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<int>(nextAttemptAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxTableCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxDependencyTableTable extends OutboxDependencyTable
    with TableInfo<$OutboxDependencyTableTable, OutboxDependencyEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxDependencyTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _commandIdMeta =
      const VerificationMeta('commandId');
  @override
  late final GeneratedColumn<String> commandId = GeneratedColumn<String>(
      'command_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES outbox (id) ON DELETE CASCADE'));
  static const VerificationMeta _dependsOnIdMeta =
      const VerificationMeta('dependsOnId');
  @override
  late final GeneratedColumn<String> dependsOnId = GeneratedColumn<String>(
      'depends_on_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES outbox (id) ON DELETE CASCADE'));
  @override
  List<GeneratedColumn> get $columns => [commandId, dependsOnId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_dependency';
  @override
  VerificationContext validateIntegrity(
      Insertable<OutboxDependencyEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('command_id')) {
      context.handle(_commandIdMeta,
          commandId.isAcceptableOrUnknown(data['command_id']!, _commandIdMeta));
    } else if (isInserting) {
      context.missing(_commandIdMeta);
    }
    if (data.containsKey('depends_on_id')) {
      context.handle(
          _dependsOnIdMeta,
          dependsOnId.isAcceptableOrUnknown(
              data['depends_on_id']!, _dependsOnIdMeta));
    } else if (isInserting) {
      context.missing(_dependsOnIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {commandId, dependsOnId};
  @override
  OutboxDependencyEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxDependencyEntry(
      commandId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}command_id'])!,
      dependsOnId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}depends_on_id'])!,
    );
  }

  @override
  $OutboxDependencyTableTable createAlias(String alias) {
    return $OutboxDependencyTableTable(attachedDatabase, alias);
  }
}

class OutboxDependencyEntry extends DataClass
    implements Insertable<OutboxDependencyEntry> {
  final String commandId;
  final String dependsOnId;
  const OutboxDependencyEntry(
      {required this.commandId, required this.dependsOnId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['command_id'] = Variable<String>(commandId);
    map['depends_on_id'] = Variable<String>(dependsOnId);
    return map;
  }

  OutboxDependencyTableCompanion toCompanion(bool nullToAbsent) {
    return OutboxDependencyTableCompanion(
      commandId: Value(commandId),
      dependsOnId: Value(dependsOnId),
    );
  }

  factory OutboxDependencyEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxDependencyEntry(
      commandId: serializer.fromJson<String>(json['commandId']),
      dependsOnId: serializer.fromJson<String>(json['dependsOnId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'commandId': serializer.toJson<String>(commandId),
      'dependsOnId': serializer.toJson<String>(dependsOnId),
    };
  }

  OutboxDependencyEntry copyWith({String? commandId, String? dependsOnId}) =>
      OutboxDependencyEntry(
        commandId: commandId ?? this.commandId,
        dependsOnId: dependsOnId ?? this.dependsOnId,
      );
  OutboxDependencyEntry copyWithCompanion(OutboxDependencyTableCompanion data) {
    return OutboxDependencyEntry(
      commandId: data.commandId.present ? data.commandId.value : this.commandId,
      dependsOnId:
          data.dependsOnId.present ? data.dependsOnId.value : this.dependsOnId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxDependencyEntry(')
          ..write('commandId: $commandId, ')
          ..write('dependsOnId: $dependsOnId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(commandId, dependsOnId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxDependencyEntry &&
          other.commandId == this.commandId &&
          other.dependsOnId == this.dependsOnId);
}

class OutboxDependencyTableCompanion
    extends UpdateCompanion<OutboxDependencyEntry> {
  final Value<String> commandId;
  final Value<String> dependsOnId;
  final Value<int> rowid;
  const OutboxDependencyTableCompanion({
    this.commandId = const Value.absent(),
    this.dependsOnId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxDependencyTableCompanion.insert({
    required String commandId,
    required String dependsOnId,
    this.rowid = const Value.absent(),
  })  : commandId = Value(commandId),
        dependsOnId = Value(dependsOnId);
  static Insertable<OutboxDependencyEntry> custom({
    Expression<String>? commandId,
    Expression<String>? dependsOnId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (commandId != null) 'command_id': commandId,
      if (dependsOnId != null) 'depends_on_id': dependsOnId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxDependencyTableCompanion copyWith(
      {Value<String>? commandId,
      Value<String>? dependsOnId,
      Value<int>? rowid}) {
    return OutboxDependencyTableCompanion(
      commandId: commandId ?? this.commandId,
      dependsOnId: dependsOnId ?? this.dependsOnId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (commandId.present) {
      map['command_id'] = Variable<String>(commandId.value);
    }
    if (dependsOnId.present) {
      map['depends_on_id'] = Variable<String>(dependsOnId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxDependencyTableCompanion(')
          ..write('commandId: $commandId, ')
          ..write('dependsOnId: $dependsOnId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KvCacheTableTable extends KvCacheTable
    with TableInfo<$KvCacheTableTable, KvCacheEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KvCacheTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueJsonMeta =
      const VerificationMeta('valueJson');
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
      'value_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fetchedAtMeta =
      const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
      'fetched_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _ttlSecondsMeta =
      const VerificationMeta('ttlSeconds');
  @override
  late final GeneratedColumn<int> ttlSeconds = GeneratedColumn<int>(
      'ttl_seconds', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, valueJson, fetchedAt, ttlSeconds];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kv_cache';
  @override
  VerificationContext validateIntegrity(Insertable<KvCacheEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value_json')) {
      context.handle(_valueJsonMeta,
          valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta));
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta,
          fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    if (data.containsKey('ttl_seconds')) {
      context.handle(
          _ttlSecondsMeta,
          ttlSeconds.isAcceptableOrUnknown(
              data['ttl_seconds']!, _ttlSecondsMeta));
    } else if (isInserting) {
      context.missing(_ttlSecondsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  KvCacheEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KvCacheEntry(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      valueJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value_json'])!,
      fetchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}fetched_at'])!,
      ttlSeconds: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ttl_seconds'])!,
    );
  }

  @override
  $KvCacheTableTable createAlias(String alias) {
    return $KvCacheTableTable(attachedDatabase, alias);
  }
}

class KvCacheEntry extends DataClass implements Insertable<KvCacheEntry> {
  final String key;
  final String valueJson;
  final int fetchedAt;
  final int ttlSeconds;
  const KvCacheEntry(
      {required this.key,
      required this.valueJson,
      required this.fetchedAt,
      required this.ttlSeconds});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value_json'] = Variable<String>(valueJson);
    map['fetched_at'] = Variable<int>(fetchedAt);
    map['ttl_seconds'] = Variable<int>(ttlSeconds);
    return map;
  }

  KvCacheTableCompanion toCompanion(bool nullToAbsent) {
    return KvCacheTableCompanion(
      key: Value(key),
      valueJson: Value(valueJson),
      fetchedAt: Value(fetchedAt),
      ttlSeconds: Value(ttlSeconds),
    );
  }

  factory KvCacheEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KvCacheEntry(
      key: serializer.fromJson<String>(json['key']),
      valueJson: serializer.fromJson<String>(json['valueJson']),
      fetchedAt: serializer.fromJson<int>(json['fetchedAt']),
      ttlSeconds: serializer.fromJson<int>(json['ttlSeconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'valueJson': serializer.toJson<String>(valueJson),
      'fetchedAt': serializer.toJson<int>(fetchedAt),
      'ttlSeconds': serializer.toJson<int>(ttlSeconds),
    };
  }

  KvCacheEntry copyWith(
          {String? key, String? valueJson, int? fetchedAt, int? ttlSeconds}) =>
      KvCacheEntry(
        key: key ?? this.key,
        valueJson: valueJson ?? this.valueJson,
        fetchedAt: fetchedAt ?? this.fetchedAt,
        ttlSeconds: ttlSeconds ?? this.ttlSeconds,
      );
  KvCacheEntry copyWithCompanion(KvCacheTableCompanion data) {
    return KvCacheEntry(
      key: data.key.present ? data.key.value : this.key,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      ttlSeconds:
          data.ttlSeconds.present ? data.ttlSeconds.value : this.ttlSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KvCacheEntry(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('ttlSeconds: $ttlSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, valueJson, fetchedAt, ttlSeconds);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KvCacheEntry &&
          other.key == this.key &&
          other.valueJson == this.valueJson &&
          other.fetchedAt == this.fetchedAt &&
          other.ttlSeconds == this.ttlSeconds);
}

class KvCacheTableCompanion extends UpdateCompanion<KvCacheEntry> {
  final Value<String> key;
  final Value<String> valueJson;
  final Value<int> fetchedAt;
  final Value<int> ttlSeconds;
  final Value<int> rowid;
  const KvCacheTableCompanion({
    this.key = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.ttlSeconds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KvCacheTableCompanion.insert({
    required String key,
    required String valueJson,
    required int fetchedAt,
    required int ttlSeconds,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        valueJson = Value(valueJson),
        fetchedAt = Value(fetchedAt),
        ttlSeconds = Value(ttlSeconds);
  static Insertable<KvCacheEntry> custom({
    Expression<String>? key,
    Expression<String>? valueJson,
    Expression<int>? fetchedAt,
    Expression<int>? ttlSeconds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (valueJson != null) 'value_json': valueJson,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (ttlSeconds != null) 'ttl_seconds': ttlSeconds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KvCacheTableCompanion copyWith(
      {Value<String>? key,
      Value<String>? valueJson,
      Value<int>? fetchedAt,
      Value<int>? ttlSeconds,
      Value<int>? rowid}) {
    return KvCacheTableCompanion(
      key: key ?? this.key,
      valueJson: valueJson ?? this.valueJson,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      ttlSeconds: ttlSeconds ?? this.ttlSeconds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (ttlSeconds.present) {
      map['ttl_seconds'] = Variable<int>(ttlSeconds.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KvCacheTableCompanion(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('ttlSeconds: $ttlSeconds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $InsurerTableTable insurerTable = $InsurerTableTable(this);
  late final $BranchTableTable branchTable = $BranchTableTable(this);
  late final $VehicleTableTable vehicleTable = $VehicleTableTable(this);
  late final $SceneSessionTableTable sceneSessionTable =
      $SceneSessionTableTable(this);
  late final $EvidenceTableTable evidenceTable = $EvidenceTableTable(this);
  late final $ClaimDraftTableTable claimDraftTable =
      $ClaimDraftTableTable(this);
  late final $DraftAnswerTableTable draftAnswerTable =
      $DraftAnswerTableTable(this);
  late final $EvidenceLinkTableTable evidenceLinkTable =
      $EvidenceLinkTableTable(this);
  late final $OutboxTableTable outboxTable = $OutboxTableTable(this);
  late final $OutboxDependencyTableTable outboxDependencyTable =
      $OutboxDependencyTableTable(this);
  late final $KvCacheTableTable kvCacheTable = $KvCacheTableTable(this);
  late final Index idxBranchInsurer = Index('idx_branch_insurer',
      'CREATE INDEX idx_branch_insurer ON branch (insurer_id)');
  late final Index idxVehicleOwner = Index('idx_vehicle_owner',
      'CREATE INDEX idx_vehicle_owner ON vehicle (owner_uid)');
  late final Index idxEvidenceOwnerType = Index('idx_evidence_owner_type',
      'CREATE INDEX idx_evidence_owner_type ON evidence (owner_uid, type, captured_at)');
  late final Index idxEvidenceVehicle = Index('idx_evidence_vehicle',
      'CREATE INDEX idx_evidence_vehicle ON evidence (vehicle_id)');
  late final Index idxEvidenceUpload = Index('idx_evidence_upload',
      'CREATE INDEX idx_evidence_upload ON evidence (upload_state)');
  late final Index idxDraftOwnerStatus = Index('idx_draft_owner_status',
      'CREATE INDEX idx_draft_owner_status ON claim_draft (owner_uid, status, updated_at)');
  late final Index idxLinkDraft = Index('idx_link_draft',
      'CREATE INDEX idx_link_draft ON evidence_link (draft_id)');
  late final Index idxLinkClaim = Index('idx_link_claim',
      'CREATE INDEX idx_link_claim ON evidence_link (claim_id)');
  late final Index idxOutboxReady = Index('idx_outbox_ready',
      'CREATE INDEX idx_outbox_ready ON outbox (state, next_attempt_at)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        insurerTable,
        branchTable,
        vehicleTable,
        sceneSessionTable,
        evidenceTable,
        claimDraftTable,
        draftAnswerTable,
        evidenceLinkTable,
        outboxTable,
        outboxDependencyTable,
        kvCacheTable,
        idxBranchInsurer,
        idxVehicleOwner,
        idxEvidenceOwnerType,
        idxEvidenceVehicle,
        idxEvidenceUpload,
        idxDraftOwnerStatus,
        idxLinkDraft,
        idxLinkClaim,
        idxOutboxReady
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('insurer',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('branch', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('vehicle',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('evidence', kind: UpdateKind.update),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('scene_session',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('evidence', kind: UpdateKind.update),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('vehicle',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('claim_draft', kind: UpdateKind.update),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('claim_draft',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('draft_answer', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('evidence',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('evidence_link', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('claim_draft',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('evidence_link', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('outbox',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('outbox_dependency', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('outbox',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('outbox_dependency', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$InsurerTableTableCreateCompanionBuilder = InsurerTableCompanion
    Function({
  required String id,
  required String name,
  Value<String?> supportPhone,
  Value<int> declarationDeadlineDays,
  required int fetchedAt,
  Value<int> rowid,
});
typedef $$InsurerTableTableUpdateCompanionBuilder = InsurerTableCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<String?> supportPhone,
  Value<int> declarationDeadlineDays,
  Value<int> fetchedAt,
  Value<int> rowid,
});

final class $$InsurerTableTableReferences
    extends BaseReferences<_$AppDatabase, $InsurerTableTable, InsurerEntry> {
  $$InsurerTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BranchTableTable, List<BranchEntry>>
      _branchTableRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.branchTable,
              aliasName: 'insurer__id__branch__insurer_id');

  $$BranchTableTableProcessedTableManager get branchTableRefs {
    final manager = $$BranchTableTableTableManager($_db, $_db.branchTable)
        .filter((f) => f.insurerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_branchTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$VehicleTableTable, List<VehicleEntry>>
      _vehicleTableRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.vehicleTable,
              aliasName: 'insurer__id__vehicle__insurer_id');

  $$VehicleTableTableProcessedTableManager get vehicleTableRefs {
    final manager = $$VehicleTableTableTableManager($_db, $_db.vehicleTable)
        .filter((f) => f.insurerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_vehicleTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$InsurerTableTableFilterComposer
    extends Composer<_$AppDatabase, $InsurerTableTable> {
  $$InsurerTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get supportPhone => $composableBuilder(
      column: $table.supportPhone, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get declarationDeadlineDays => $composableBuilder(
      column: $table.declarationDeadlineDays,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> branchTableRefs(
      Expression<bool> Function($$BranchTableTableFilterComposer f) f) {
    final $$BranchTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.branchTable,
        getReferencedColumn: (t) => t.insurerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BranchTableTableFilterComposer(
              $db: $db,
              $table: $db.branchTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> vehicleTableRefs(
      Expression<bool> Function($$VehicleTableTableFilterComposer f) f) {
    final $$VehicleTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.vehicleTable,
        getReferencedColumn: (t) => t.insurerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$VehicleTableTableFilterComposer(
              $db: $db,
              $table: $db.vehicleTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$InsurerTableTableOrderingComposer
    extends Composer<_$AppDatabase, $InsurerTableTable> {
  $$InsurerTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get supportPhone => $composableBuilder(
      column: $table.supportPhone,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get declarationDeadlineDays => $composableBuilder(
      column: $table.declarationDeadlineDays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$InsurerTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $InsurerTableTable> {
  $$InsurerTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get supportPhone => $composableBuilder(
      column: $table.supportPhone, builder: (column) => column);

  GeneratedColumn<int> get declarationDeadlineDays => $composableBuilder(
      column: $table.declarationDeadlineDays, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  Expression<T> branchTableRefs<T extends Object>(
      Expression<T> Function($$BranchTableTableAnnotationComposer a) f) {
    final $$BranchTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.branchTable,
        getReferencedColumn: (t) => t.insurerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BranchTableTableAnnotationComposer(
              $db: $db,
              $table: $db.branchTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> vehicleTableRefs<T extends Object>(
      Expression<T> Function($$VehicleTableTableAnnotationComposer a) f) {
    final $$VehicleTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.vehicleTable,
        getReferencedColumn: (t) => t.insurerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$VehicleTableTableAnnotationComposer(
              $db: $db,
              $table: $db.vehicleTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$InsurerTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $InsurerTableTable,
    InsurerEntry,
    $$InsurerTableTableFilterComposer,
    $$InsurerTableTableOrderingComposer,
    $$InsurerTableTableAnnotationComposer,
    $$InsurerTableTableCreateCompanionBuilder,
    $$InsurerTableTableUpdateCompanionBuilder,
    (InsurerEntry, $$InsurerTableTableReferences),
    InsurerEntry,
    PrefetchHooks Function({bool branchTableRefs, bool vehicleTableRefs})> {
  $$InsurerTableTableTableManager(_$AppDatabase db, $InsurerTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InsurerTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InsurerTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InsurerTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> supportPhone = const Value.absent(),
            Value<int> declarationDeadlineDays = const Value.absent(),
            Value<int> fetchedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              InsurerTableCompanion(
            id: id,
            name: name,
            supportPhone: supportPhone,
            declarationDeadlineDays: declarationDeadlineDays,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> supportPhone = const Value.absent(),
            Value<int> declarationDeadlineDays = const Value.absent(),
            required int fetchedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              InsurerTableCompanion.insert(
            id: id,
            name: name,
            supportPhone: supportPhone,
            declarationDeadlineDays: declarationDeadlineDays,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$InsurerTableTable, InsurerEntry>(table),
                    $$InsurerTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {branchTableRefs = false, vehicleTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (branchTableRefs) db.branchTable,
                if (vehicleTableRefs) db.vehicleTable
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (branchTableRefs)
                    await $_getPrefetchedDataByColumns<InsurerEntry,
                            $InsurerTableTable, BranchEntry, $BranchTableTable>(
                        currentTable: table,
                        referencedTable: $$InsurerTableTableReferences
                            ._branchTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$InsurerTableTableReferences(db, table, p0)
                                .branchTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'insurer_id',
                        typedResults: items),
                  if (vehicleTableRefs)
                    await $_getPrefetchedDataByColumns<
                            InsurerEntry,
                            $InsurerTableTable,
                            VehicleEntry,
                            $VehicleTableTable>(
                        currentTable: table,
                        referencedTable: $$InsurerTableTableReferences
                            ._vehicleTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$InsurerTableTableReferences(db, table, p0)
                                .vehicleTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'insurer_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$InsurerTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $InsurerTableTable,
    InsurerEntry,
    $$InsurerTableTableFilterComposer,
    $$InsurerTableTableOrderingComposer,
    $$InsurerTableTableAnnotationComposer,
    $$InsurerTableTableCreateCompanionBuilder,
    $$InsurerTableTableUpdateCompanionBuilder,
    (InsurerEntry, $$InsurerTableTableReferences),
    InsurerEntry,
    PrefetchHooks Function({bool branchTableRefs, bool vehicleTableRefs})>;
typedef $$BranchTableTableCreateCompanionBuilder = BranchTableCompanion
    Function({
  required String id,
  required String insurerId,
  required String name,
  Value<String?> address,
  Value<int?> wilayaCode,
  Value<double?> lat,
  Value<double?> lng,
  Value<String?> phone,
  Value<String?> hoursText,
  required int fetchedAt,
  Value<int> rowid,
});
typedef $$BranchTableTableUpdateCompanionBuilder = BranchTableCompanion
    Function({
  Value<String> id,
  Value<String> insurerId,
  Value<String> name,
  Value<String?> address,
  Value<int?> wilayaCode,
  Value<double?> lat,
  Value<double?> lng,
  Value<String?> phone,
  Value<String?> hoursText,
  Value<int> fetchedAt,
  Value<int> rowid,
});

final class $$BranchTableTableReferences
    extends BaseReferences<_$AppDatabase, $BranchTableTable, BranchEntry> {
  $$BranchTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $InsurerTableTable _insurerIdTable(_$AppDatabase db) =>
      db.insurerTable.createAlias('branch__insurer_id__insurer__id');

  $$InsurerTableTableProcessedTableManager get insurerId {
    final $_column = $_itemColumn<String>('insurer_id')!;

    final manager = $$InsurerTableTableTableManager($_db, $_db.insurerTable)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_insurerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$BranchTableTableFilterComposer
    extends Composer<_$AppDatabase, $BranchTableTable> {
  $$BranchTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wilayaCode => $composableBuilder(
      column: $table.wilayaCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lng => $composableBuilder(
      column: $table.lng, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hoursText => $composableBuilder(
      column: $table.hoursText, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnFilters(column));

  $$InsurerTableTableFilterComposer get insurerId {
    final $$InsurerTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.insurerId,
        referencedTable: $db.insurerTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InsurerTableTableFilterComposer(
              $db: $db,
              $table: $db.insurerTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BranchTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BranchTableTable> {
  $$BranchTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wilayaCode => $composableBuilder(
      column: $table.wilayaCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lng => $composableBuilder(
      column: $table.lng, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hoursText => $composableBuilder(
      column: $table.hoursText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));

  $$InsurerTableTableOrderingComposer get insurerId {
    final $$InsurerTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.insurerId,
        referencedTable: $db.insurerTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InsurerTableTableOrderingComposer(
              $db: $db,
              $table: $db.insurerTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BranchTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BranchTableTable> {
  $$BranchTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<int> get wilayaCode => $composableBuilder(
      column: $table.wilayaCode, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get hoursText =>
      $composableBuilder(column: $table.hoursText, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  $$InsurerTableTableAnnotationComposer get insurerId {
    final $$InsurerTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.insurerId,
        referencedTable: $db.insurerTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InsurerTableTableAnnotationComposer(
              $db: $db,
              $table: $db.insurerTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BranchTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BranchTableTable,
    BranchEntry,
    $$BranchTableTableFilterComposer,
    $$BranchTableTableOrderingComposer,
    $$BranchTableTableAnnotationComposer,
    $$BranchTableTableCreateCompanionBuilder,
    $$BranchTableTableUpdateCompanionBuilder,
    (BranchEntry, $$BranchTableTableReferences),
    BranchEntry,
    PrefetchHooks Function({bool insurerId})> {
  $$BranchTableTableTableManager(_$AppDatabase db, $BranchTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BranchTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BranchTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BranchTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> insurerId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> address = const Value.absent(),
            Value<int?> wilayaCode = const Value.absent(),
            Value<double?> lat = const Value.absent(),
            Value<double?> lng = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> hoursText = const Value.absent(),
            Value<int> fetchedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BranchTableCompanion(
            id: id,
            insurerId: insurerId,
            name: name,
            address: address,
            wilayaCode: wilayaCode,
            lat: lat,
            lng: lng,
            phone: phone,
            hoursText: hoursText,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String insurerId,
            required String name,
            Value<String?> address = const Value.absent(),
            Value<int?> wilayaCode = const Value.absent(),
            Value<double?> lat = const Value.absent(),
            Value<double?> lng = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> hoursText = const Value.absent(),
            required int fetchedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              BranchTableCompanion.insert(
            id: id,
            insurerId: insurerId,
            name: name,
            address: address,
            wilayaCode: wilayaCode,
            lat: lat,
            lng: lng,
            phone: phone,
            hoursText: hoursText,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$BranchTableTable, BranchEntry>(table),
                    $$BranchTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({insurerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (insurerId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.insurerId,
                    referencedTable:
                        $$BranchTableTableReferences._insurerIdTable(db),
                    referencedColumn:
                        $$BranchTableTableReferences._insurerIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$BranchTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BranchTableTable,
    BranchEntry,
    $$BranchTableTableFilterComposer,
    $$BranchTableTableOrderingComposer,
    $$BranchTableTableAnnotationComposer,
    $$BranchTableTableCreateCompanionBuilder,
    $$BranchTableTableUpdateCompanionBuilder,
    (BranchEntry, $$BranchTableTableReferences),
    BranchEntry,
    PrefetchHooks Function({bool insurerId})>;
typedef $$VehicleTableTableCreateCompanionBuilder = VehicleTableCompanion
    Function({
  required String id,
  required String ownerUid,
  required String plate,
  required String make,
  required String model,
  required int year,
  required String insurerId,
  required String policyNumber,
  required int policyExpiry,
  required String verificationStatus,
  Value<int> isPrimary,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$VehicleTableTableUpdateCompanionBuilder = VehicleTableCompanion
    Function({
  Value<String> id,
  Value<String> ownerUid,
  Value<String> plate,
  Value<String> make,
  Value<String> model,
  Value<int> year,
  Value<String> insurerId,
  Value<String> policyNumber,
  Value<int> policyExpiry,
  Value<String> verificationStatus,
  Value<int> isPrimary,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$VehicleTableTableReferences
    extends BaseReferences<_$AppDatabase, $VehicleTableTable, VehicleEntry> {
  $$VehicleTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $InsurerTableTable _insurerIdTable(_$AppDatabase db) =>
      db.insurerTable.createAlias('vehicle__insurer_id__insurer__id');

  $$InsurerTableTableProcessedTableManager get insurerId {
    final $_column = $_itemColumn<String>('insurer_id')!;

    final manager = $$InsurerTableTableTableManager($_db, $_db.insurerTable)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_insurerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$EvidenceTableTable, List<EvidenceEntry>>
      _evidenceTableRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.evidenceTable,
              aliasName: 'vehicle__id__evidence__vehicle_id');

  $$EvidenceTableTableProcessedTableManager get evidenceTableRefs {
    final manager = $$EvidenceTableTableTableManager($_db, $_db.evidenceTable)
        .filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_evidenceTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ClaimDraftTableTable, List<ClaimDraftEntry>>
      _claimDraftTableRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.claimDraftTable,
              aliasName: 'vehicle__id__claim_draft__vehicle_id');

  $$ClaimDraftTableTableProcessedTableManager get claimDraftTableRefs {
    final manager = $$ClaimDraftTableTableTableManager(
            $_db, $_db.claimDraftTable)
        .filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_claimDraftTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$VehicleTableTableFilterComposer
    extends Composer<_$AppDatabase, $VehicleTableTable> {
  $$VehicleTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerUid => $composableBuilder(
      column: $table.ownerUid, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get plate => $composableBuilder(
      column: $table.plate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get make => $composableBuilder(
      column: $table.make, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get model => $composableBuilder(
      column: $table.model, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get year => $composableBuilder(
      column: $table.year, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get policyNumber => $composableBuilder(
      column: $table.policyNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get policyExpiry => $composableBuilder(
      column: $table.policyExpiry, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get verificationStatus => $composableBuilder(
      column: $table.verificationStatus,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isPrimary => $composableBuilder(
      column: $table.isPrimary, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$InsurerTableTableFilterComposer get insurerId {
    final $$InsurerTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.insurerId,
        referencedTable: $db.insurerTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InsurerTableTableFilterComposer(
              $db: $db,
              $table: $db.insurerTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> evidenceTableRefs(
      Expression<bool> Function($$EvidenceTableTableFilterComposer f) f) {
    final $$EvidenceTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.evidenceTable,
        getReferencedColumn: (t) => t.vehicleId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EvidenceTableTableFilterComposer(
              $db: $db,
              $table: $db.evidenceTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> claimDraftTableRefs(
      Expression<bool> Function($$ClaimDraftTableTableFilterComposer f) f) {
    final $$ClaimDraftTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.claimDraftTable,
        getReferencedColumn: (t) => t.vehicleId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ClaimDraftTableTableFilterComposer(
              $db: $db,
              $table: $db.claimDraftTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$VehicleTableTableOrderingComposer
    extends Composer<_$AppDatabase, $VehicleTableTable> {
  $$VehicleTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerUid => $composableBuilder(
      column: $table.ownerUid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get plate => $composableBuilder(
      column: $table.plate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get make => $composableBuilder(
      column: $table.make, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get model => $composableBuilder(
      column: $table.model, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get year => $composableBuilder(
      column: $table.year, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get policyNumber => $composableBuilder(
      column: $table.policyNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get policyExpiry => $composableBuilder(
      column: $table.policyExpiry,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get verificationStatus => $composableBuilder(
      column: $table.verificationStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isPrimary => $composableBuilder(
      column: $table.isPrimary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$InsurerTableTableOrderingComposer get insurerId {
    final $$InsurerTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.insurerId,
        referencedTable: $db.insurerTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InsurerTableTableOrderingComposer(
              $db: $db,
              $table: $db.insurerTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$VehicleTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehicleTableTable> {
  $$VehicleTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUid =>
      $composableBuilder(column: $table.ownerUid, builder: (column) => column);

  GeneratedColumn<String> get plate =>
      $composableBuilder(column: $table.plate, builder: (column) => column);

  GeneratedColumn<String> get make =>
      $composableBuilder(column: $table.make, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get policyNumber => $composableBuilder(
      column: $table.policyNumber, builder: (column) => column);

  GeneratedColumn<int> get policyExpiry => $composableBuilder(
      column: $table.policyExpiry, builder: (column) => column);

  GeneratedColumn<String> get verificationStatus => $composableBuilder(
      column: $table.verificationStatus, builder: (column) => column);

  GeneratedColumn<int> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$InsurerTableTableAnnotationComposer get insurerId {
    final $$InsurerTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.insurerId,
        referencedTable: $db.insurerTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InsurerTableTableAnnotationComposer(
              $db: $db,
              $table: $db.insurerTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> evidenceTableRefs<T extends Object>(
      Expression<T> Function($$EvidenceTableTableAnnotationComposer a) f) {
    final $$EvidenceTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.evidenceTable,
        getReferencedColumn: (t) => t.vehicleId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EvidenceTableTableAnnotationComposer(
              $db: $db,
              $table: $db.evidenceTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> claimDraftTableRefs<T extends Object>(
      Expression<T> Function($$ClaimDraftTableTableAnnotationComposer a) f) {
    final $$ClaimDraftTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.claimDraftTable,
        getReferencedColumn: (t) => t.vehicleId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ClaimDraftTableTableAnnotationComposer(
              $db: $db,
              $table: $db.claimDraftTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$VehicleTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $VehicleTableTable,
    VehicleEntry,
    $$VehicleTableTableFilterComposer,
    $$VehicleTableTableOrderingComposer,
    $$VehicleTableTableAnnotationComposer,
    $$VehicleTableTableCreateCompanionBuilder,
    $$VehicleTableTableUpdateCompanionBuilder,
    (VehicleEntry, $$VehicleTableTableReferences),
    VehicleEntry,
    PrefetchHooks Function(
        {bool insurerId, bool evidenceTableRefs, bool claimDraftTableRefs})> {
  $$VehicleTableTableTableManager(_$AppDatabase db, $VehicleTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehicleTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VehicleTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VehicleTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> ownerUid = const Value.absent(),
            Value<String> plate = const Value.absent(),
            Value<String> make = const Value.absent(),
            Value<String> model = const Value.absent(),
            Value<int> year = const Value.absent(),
            Value<String> insurerId = const Value.absent(),
            Value<String> policyNumber = const Value.absent(),
            Value<int> policyExpiry = const Value.absent(),
            Value<String> verificationStatus = const Value.absent(),
            Value<int> isPrimary = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              VehicleTableCompanion(
            id: id,
            ownerUid: ownerUid,
            plate: plate,
            make: make,
            model: model,
            year: year,
            insurerId: insurerId,
            policyNumber: policyNumber,
            policyExpiry: policyExpiry,
            verificationStatus: verificationStatus,
            isPrimary: isPrimary,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String ownerUid,
            required String plate,
            required String make,
            required String model,
            required int year,
            required String insurerId,
            required String policyNumber,
            required int policyExpiry,
            required String verificationStatus,
            Value<int> isPrimary = const Value.absent(),
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              VehicleTableCompanion.insert(
            id: id,
            ownerUid: ownerUid,
            plate: plate,
            make: make,
            model: model,
            year: year,
            insurerId: insurerId,
            policyNumber: policyNumber,
            policyExpiry: policyExpiry,
            verificationStatus: verificationStatus,
            isPrimary: isPrimary,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$VehicleTableTable, VehicleEntry>(table),
                    $$VehicleTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {insurerId = false,
              evidenceTableRefs = false,
              claimDraftTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (evidenceTableRefs) db.evidenceTable,
                if (claimDraftTableRefs) db.claimDraftTable
              ],
              addJoins: <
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
                      dynamic>>(state) {
                if (insurerId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.insurerId,
                    referencedTable:
                        $$VehicleTableTableReferences._insurerIdTable(db),
                    referencedColumn:
                        $$VehicleTableTableReferences._insurerIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (evidenceTableRefs)
                    await $_getPrefetchedDataByColumns<
                            VehicleEntry,
                            $VehicleTableTable,
                            EvidenceEntry,
                            $EvidenceTableTable>(
                        currentTable: table,
                        referencedTable: $$VehicleTableTableReferences
                            ._evidenceTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$VehicleTableTableReferences(db, table, p0)
                                .evidenceTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'vehicle_id',
                        typedResults: items),
                  if (claimDraftTableRefs)
                    await $_getPrefetchedDataByColumns<
                            VehicleEntry,
                            $VehicleTableTable,
                            ClaimDraftEntry,
                            $ClaimDraftTableTable>(
                        currentTable: table,
                        referencedTable: $$VehicleTableTableReferences
                            ._claimDraftTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$VehicleTableTableReferences(db, table, p0)
                                .claimDraftTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'vehicle_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$VehicleTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $VehicleTableTable,
    VehicleEntry,
    $$VehicleTableTableFilterComposer,
    $$VehicleTableTableOrderingComposer,
    $$VehicleTableTableAnnotationComposer,
    $$VehicleTableTableCreateCompanionBuilder,
    $$VehicleTableTableUpdateCompanionBuilder,
    (VehicleEntry, $$VehicleTableTableReferences),
    VehicleEntry,
    PrefetchHooks Function(
        {bool insurerId, bool evidenceTableRefs, bool claimDraftTableRefs})>;
typedef $$SceneSessionTableTableCreateCompanionBuilder
    = SceneSessionTableCompanion Function({
  required String id,
  required String ownerUid,
  required int createdAt,
  Value<double?> lat,
  Value<double?> lng,
  Value<double?> accuracyM,
  Value<String> status,
  Value<int> rowid,
});
typedef $$SceneSessionTableTableUpdateCompanionBuilder
    = SceneSessionTableCompanion Function({
  Value<String> id,
  Value<String> ownerUid,
  Value<int> createdAt,
  Value<double?> lat,
  Value<double?> lng,
  Value<double?> accuracyM,
  Value<String> status,
  Value<int> rowid,
});

final class $$SceneSessionTableTableReferences extends BaseReferences<
    _$AppDatabase, $SceneSessionTableTable, SceneSessionEntry> {
  $$SceneSessionTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$EvidenceTableTable, List<EvidenceEntry>>
      _evidenceTableRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.evidenceTable,
              aliasName: 'scene_session__id__evidence__scene_id');

  $$EvidenceTableTableProcessedTableManager get evidenceTableRefs {
    final manager = $$EvidenceTableTableTableManager($_db, $_db.evidenceTable)
        .filter((f) => f.sceneId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_evidenceTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$SceneSessionTableTableFilterComposer
    extends Composer<_$AppDatabase, $SceneSessionTableTable> {
  $$SceneSessionTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerUid => $composableBuilder(
      column: $table.ownerUid, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lng => $composableBuilder(
      column: $table.lng, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get accuracyM => $composableBuilder(
      column: $table.accuracyM, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  Expression<bool> evidenceTableRefs(
      Expression<bool> Function($$EvidenceTableTableFilterComposer f) f) {
    final $$EvidenceTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.evidenceTable,
        getReferencedColumn: (t) => t.sceneId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EvidenceTableTableFilterComposer(
              $db: $db,
              $table: $db.evidenceTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SceneSessionTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SceneSessionTableTable> {
  $$SceneSessionTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerUid => $composableBuilder(
      column: $table.ownerUid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lng => $composableBuilder(
      column: $table.lng, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get accuracyM => $composableBuilder(
      column: $table.accuracyM, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));
}

class $$SceneSessionTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SceneSessionTableTable> {
  $$SceneSessionTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUid =>
      $composableBuilder(column: $table.ownerUid, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<double> get accuracyM =>
      $composableBuilder(column: $table.accuracyM, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  Expression<T> evidenceTableRefs<T extends Object>(
      Expression<T> Function($$EvidenceTableTableAnnotationComposer a) f) {
    final $$EvidenceTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.evidenceTable,
        getReferencedColumn: (t) => t.sceneId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EvidenceTableTableAnnotationComposer(
              $db: $db,
              $table: $db.evidenceTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SceneSessionTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SceneSessionTableTable,
    SceneSessionEntry,
    $$SceneSessionTableTableFilterComposer,
    $$SceneSessionTableTableOrderingComposer,
    $$SceneSessionTableTableAnnotationComposer,
    $$SceneSessionTableTableCreateCompanionBuilder,
    $$SceneSessionTableTableUpdateCompanionBuilder,
    (SceneSessionEntry, $$SceneSessionTableTableReferences),
    SceneSessionEntry,
    PrefetchHooks Function({bool evidenceTableRefs})> {
  $$SceneSessionTableTableTableManager(
      _$AppDatabase db, $SceneSessionTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SceneSessionTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SceneSessionTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SceneSessionTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> ownerUid = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<double?> lat = const Value.absent(),
            Value<double?> lng = const Value.absent(),
            Value<double?> accuracyM = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SceneSessionTableCompanion(
            id: id,
            ownerUid: ownerUid,
            createdAt: createdAt,
            lat: lat,
            lng: lng,
            accuracyM: accuracyM,
            status: status,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String ownerUid,
            required int createdAt,
            Value<double?> lat = const Value.absent(),
            Value<double?> lng = const Value.absent(),
            Value<double?> accuracyM = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SceneSessionTableCompanion.insert(
            id: id,
            ownerUid: ownerUid,
            createdAt: createdAt,
            lat: lat,
            lng: lng,
            accuracyM: accuracyM,
            status: status,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SceneSessionTableTable, SceneSessionEntry>(
                        table),
                    $$SceneSessionTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({evidenceTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (evidenceTableRefs) db.evidenceTable
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (evidenceTableRefs)
                    await $_getPrefetchedDataByColumns<
                            SceneSessionEntry,
                            $SceneSessionTableTable,
                            EvidenceEntry,
                            $EvidenceTableTable>(
                        currentTable: table,
                        referencedTable: $$SceneSessionTableTableReferences
                            ._evidenceTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SceneSessionTableTableReferences(db, table, p0)
                                .evidenceTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'scene_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$SceneSessionTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SceneSessionTableTable,
    SceneSessionEntry,
    $$SceneSessionTableTableFilterComposer,
    $$SceneSessionTableTableOrderingComposer,
    $$SceneSessionTableTableAnnotationComposer,
    $$SceneSessionTableTableCreateCompanionBuilder,
    $$SceneSessionTableTableUpdateCompanionBuilder,
    (SceneSessionEntry, $$SceneSessionTableTableReferences),
    SceneSessionEntry,
    PrefetchHooks Function({bool evidenceTableRefs})>;
typedef $$EvidenceTableTableCreateCompanionBuilder = EvidenceTableCompanion
    Function({
  required String id,
  required String ownerUid,
  Value<String?> vehicleId,
  Value<String?> sceneId,
  required String type,
  required String webpPath,
  required String thumbPath,
  required String sha256Original,
  required String sha256Webp,
  required int width,
  required int height,
  required int sizeBytes,
  required int capturedAt,
  Value<double?> lat,
  Value<double?> lng,
  Value<double?> accuracyM,
  Value<String> uploadState,
  Value<String?> stagingPath,
  Value<int> attempts,
  required int createdAt,
  Value<int> rowid,
});
typedef $$EvidenceTableTableUpdateCompanionBuilder = EvidenceTableCompanion
    Function({
  Value<String> id,
  Value<String> ownerUid,
  Value<String?> vehicleId,
  Value<String?> sceneId,
  Value<String> type,
  Value<String> webpPath,
  Value<String> thumbPath,
  Value<String> sha256Original,
  Value<String> sha256Webp,
  Value<int> width,
  Value<int> height,
  Value<int> sizeBytes,
  Value<int> capturedAt,
  Value<double?> lat,
  Value<double?> lng,
  Value<double?> accuracyM,
  Value<String> uploadState,
  Value<String?> stagingPath,
  Value<int> attempts,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$EvidenceTableTableReferences
    extends BaseReferences<_$AppDatabase, $EvidenceTableTable, EvidenceEntry> {
  $$EvidenceTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $VehicleTableTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicleTable.createAlias('evidence__vehicle_id__vehicle__id');

  $$VehicleTableTableProcessedTableManager? get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id');
    if ($_column == null) return null;
    final manager = $$VehicleTableTableTableManager($_db, $_db.vehicleTable)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $SceneSessionTableTable _sceneIdTable(_$AppDatabase db) =>
      db.sceneSessionTable.createAlias('evidence__scene_id__scene_session__id');

  $$SceneSessionTableTableProcessedTableManager? get sceneId {
    final $_column = $_itemColumn<String>('scene_id');
    if ($_column == null) return null;
    final manager =
        $$SceneSessionTableTableTableManager($_db, $_db.sceneSessionTable)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sceneIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$EvidenceLinkTableTable, List<EvidenceLinkEntry>>
      _evidenceLinkTableRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.evidenceLinkTable,
              aliasName: 'evidence__id__evidence_link__evidence_id');

  $$EvidenceLinkTableTableProcessedTableManager get evidenceLinkTableRefs {
    final manager = $$EvidenceLinkTableTableTableManager(
            $_db, $_db.evidenceLinkTable)
        .filter((f) => f.evidenceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_evidenceLinkTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$EvidenceTableTableFilterComposer
    extends Composer<_$AppDatabase, $EvidenceTableTable> {
  $$EvidenceTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerUid => $composableBuilder(
      column: $table.ownerUid, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get webpPath => $composableBuilder(
      column: $table.webpPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get thumbPath => $composableBuilder(
      column: $table.thumbPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sha256Original => $composableBuilder(
      column: $table.sha256Original,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sha256Webp => $composableBuilder(
      column: $table.sha256Webp, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get width => $composableBuilder(
      column: $table.width, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get height => $composableBuilder(
      column: $table.height, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sizeBytes => $composableBuilder(
      column: $table.sizeBytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get capturedAt => $composableBuilder(
      column: $table.capturedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lng => $composableBuilder(
      column: $table.lng, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get accuracyM => $composableBuilder(
      column: $table.accuracyM, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get uploadState => $composableBuilder(
      column: $table.uploadState, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stagingPath => $composableBuilder(
      column: $table.stagingPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$VehicleTableTableFilterComposer get vehicleId {
    final $$VehicleTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.vehicleId,
        referencedTable: $db.vehicleTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$VehicleTableTableFilterComposer(
              $db: $db,
              $table: $db.vehicleTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SceneSessionTableTableFilterComposer get sceneId {
    final $$SceneSessionTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sceneId,
        referencedTable: $db.sceneSessionTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SceneSessionTableTableFilterComposer(
              $db: $db,
              $table: $db.sceneSessionTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> evidenceLinkTableRefs(
      Expression<bool> Function($$EvidenceLinkTableTableFilterComposer f) f) {
    final $$EvidenceLinkTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.evidenceLinkTable,
        getReferencedColumn: (t) => t.evidenceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EvidenceLinkTableTableFilterComposer(
              $db: $db,
              $table: $db.evidenceLinkTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$EvidenceTableTableOrderingComposer
    extends Composer<_$AppDatabase, $EvidenceTableTable> {
  $$EvidenceTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerUid => $composableBuilder(
      column: $table.ownerUid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get webpPath => $composableBuilder(
      column: $table.webpPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get thumbPath => $composableBuilder(
      column: $table.thumbPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sha256Original => $composableBuilder(
      column: $table.sha256Original,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sha256Webp => $composableBuilder(
      column: $table.sha256Webp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get width => $composableBuilder(
      column: $table.width, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get height => $composableBuilder(
      column: $table.height, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
      column: $table.sizeBytes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get capturedAt => $composableBuilder(
      column: $table.capturedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lng => $composableBuilder(
      column: $table.lng, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get accuracyM => $composableBuilder(
      column: $table.accuracyM, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get uploadState => $composableBuilder(
      column: $table.uploadState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stagingPath => $composableBuilder(
      column: $table.stagingPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$VehicleTableTableOrderingComposer get vehicleId {
    final $$VehicleTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.vehicleId,
        referencedTable: $db.vehicleTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$VehicleTableTableOrderingComposer(
              $db: $db,
              $table: $db.vehicleTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SceneSessionTableTableOrderingComposer get sceneId {
    final $$SceneSessionTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sceneId,
        referencedTable: $db.sceneSessionTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SceneSessionTableTableOrderingComposer(
              $db: $db,
              $table: $db.sceneSessionTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$EvidenceTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $EvidenceTableTable> {
  $$EvidenceTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUid =>
      $composableBuilder(column: $table.ownerUid, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get webpPath =>
      $composableBuilder(column: $table.webpPath, builder: (column) => column);

  GeneratedColumn<String> get thumbPath =>
      $composableBuilder(column: $table.thumbPath, builder: (column) => column);

  GeneratedColumn<String> get sha256Original => $composableBuilder(
      column: $table.sha256Original, builder: (column) => column);

  GeneratedColumn<String> get sha256Webp => $composableBuilder(
      column: $table.sha256Webp, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<int> get capturedAt => $composableBuilder(
      column: $table.capturedAt, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<double> get accuracyM =>
      $composableBuilder(column: $table.accuracyM, builder: (column) => column);

  GeneratedColumn<String> get uploadState => $composableBuilder(
      column: $table.uploadState, builder: (column) => column);

  GeneratedColumn<String> get stagingPath => $composableBuilder(
      column: $table.stagingPath, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$VehicleTableTableAnnotationComposer get vehicleId {
    final $$VehicleTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.vehicleId,
        referencedTable: $db.vehicleTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$VehicleTableTableAnnotationComposer(
              $db: $db,
              $table: $db.vehicleTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SceneSessionTableTableAnnotationComposer get sceneId {
    final $$SceneSessionTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.sceneId,
            referencedTable: $db.sceneSessionTable,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$SceneSessionTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.sceneSessionTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  Expression<T> evidenceLinkTableRefs<T extends Object>(
      Expression<T> Function($$EvidenceLinkTableTableAnnotationComposer a) f) {
    final $$EvidenceLinkTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.evidenceLinkTable,
            getReferencedColumn: (t) => t.evidenceId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$EvidenceLinkTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.evidenceLinkTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$EvidenceTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $EvidenceTableTable,
    EvidenceEntry,
    $$EvidenceTableTableFilterComposer,
    $$EvidenceTableTableOrderingComposer,
    $$EvidenceTableTableAnnotationComposer,
    $$EvidenceTableTableCreateCompanionBuilder,
    $$EvidenceTableTableUpdateCompanionBuilder,
    (EvidenceEntry, $$EvidenceTableTableReferences),
    EvidenceEntry,
    PrefetchHooks Function(
        {bool vehicleId, bool sceneId, bool evidenceLinkTableRefs})> {
  $$EvidenceTableTableTableManager(_$AppDatabase db, $EvidenceTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EvidenceTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EvidenceTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EvidenceTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> ownerUid = const Value.absent(),
            Value<String?> vehicleId = const Value.absent(),
            Value<String?> sceneId = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> webpPath = const Value.absent(),
            Value<String> thumbPath = const Value.absent(),
            Value<String> sha256Original = const Value.absent(),
            Value<String> sha256Webp = const Value.absent(),
            Value<int> width = const Value.absent(),
            Value<int> height = const Value.absent(),
            Value<int> sizeBytes = const Value.absent(),
            Value<int> capturedAt = const Value.absent(),
            Value<double?> lat = const Value.absent(),
            Value<double?> lng = const Value.absent(),
            Value<double?> accuracyM = const Value.absent(),
            Value<String> uploadState = const Value.absent(),
            Value<String?> stagingPath = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EvidenceTableCompanion(
            id: id,
            ownerUid: ownerUid,
            vehicleId: vehicleId,
            sceneId: sceneId,
            type: type,
            webpPath: webpPath,
            thumbPath: thumbPath,
            sha256Original: sha256Original,
            sha256Webp: sha256Webp,
            width: width,
            height: height,
            sizeBytes: sizeBytes,
            capturedAt: capturedAt,
            lat: lat,
            lng: lng,
            accuracyM: accuracyM,
            uploadState: uploadState,
            stagingPath: stagingPath,
            attempts: attempts,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String ownerUid,
            Value<String?> vehicleId = const Value.absent(),
            Value<String?> sceneId = const Value.absent(),
            required String type,
            required String webpPath,
            required String thumbPath,
            required String sha256Original,
            required String sha256Webp,
            required int width,
            required int height,
            required int sizeBytes,
            required int capturedAt,
            Value<double?> lat = const Value.absent(),
            Value<double?> lng = const Value.absent(),
            Value<double?> accuracyM = const Value.absent(),
            Value<String> uploadState = const Value.absent(),
            Value<String?> stagingPath = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              EvidenceTableCompanion.insert(
            id: id,
            ownerUid: ownerUid,
            vehicleId: vehicleId,
            sceneId: sceneId,
            type: type,
            webpPath: webpPath,
            thumbPath: thumbPath,
            sha256Original: sha256Original,
            sha256Webp: sha256Webp,
            width: width,
            height: height,
            sizeBytes: sizeBytes,
            capturedAt: capturedAt,
            lat: lat,
            lng: lng,
            accuracyM: accuracyM,
            uploadState: uploadState,
            stagingPath: stagingPath,
            attempts: attempts,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$EvidenceTableTable, EvidenceEntry>(table),
                    $$EvidenceTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {vehicleId = false,
              sceneId = false,
              evidenceLinkTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (evidenceLinkTableRefs) db.evidenceLinkTable
              ],
              addJoins: <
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
                      dynamic>>(state) {
                if (vehicleId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.vehicleId,
                    referencedTable:
                        $$EvidenceTableTableReferences._vehicleIdTable(db),
                    referencedColumn:
                        $$EvidenceTableTableReferences._vehicleIdTable(db).id,
                  ) as T;
                }
                if (sceneId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.sceneId,
                    referencedTable:
                        $$EvidenceTableTableReferences._sceneIdTable(db),
                    referencedColumn:
                        $$EvidenceTableTableReferences._sceneIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (evidenceLinkTableRefs)
                    await $_getPrefetchedDataByColumns<
                            EvidenceEntry,
                            $EvidenceTableTable,
                            EvidenceLinkEntry,
                            $EvidenceLinkTableTable>(
                        currentTable: table,
                        referencedTable: $$EvidenceTableTableReferences
                            ._evidenceLinkTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$EvidenceTableTableReferences(db, table, p0)
                                .evidenceLinkTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'evidence_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$EvidenceTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $EvidenceTableTable,
    EvidenceEntry,
    $$EvidenceTableTableFilterComposer,
    $$EvidenceTableTableOrderingComposer,
    $$EvidenceTableTableAnnotationComposer,
    $$EvidenceTableTableCreateCompanionBuilder,
    $$EvidenceTableTableUpdateCompanionBuilder,
    (EvidenceEntry, $$EvidenceTableTableReferences),
    EvidenceEntry,
    PrefetchHooks Function(
        {bool vehicleId, bool sceneId, bool evidenceLinkTableRefs})>;
typedef $$ClaimDraftTableTableCreateCompanionBuilder = ClaimDraftTableCompanion
    Function({
  required String id,
  required String ownerUid,
  required String schemaId,
  required int schemaVersion,
  Value<String?> vehicleId,
  Value<int> currentStep,
  Value<String> status,
  required String clientRequestId,
  Value<String?> serverClaimId,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$ClaimDraftTableTableUpdateCompanionBuilder = ClaimDraftTableCompanion
    Function({
  Value<String> id,
  Value<String> ownerUid,
  Value<String> schemaId,
  Value<int> schemaVersion,
  Value<String?> vehicleId,
  Value<int> currentStep,
  Value<String> status,
  Value<String> clientRequestId,
  Value<String?> serverClaimId,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$ClaimDraftTableTableReferences extends BaseReferences<
    _$AppDatabase, $ClaimDraftTableTable, ClaimDraftEntry> {
  $$ClaimDraftTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $VehicleTableTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicleTable.createAlias('claim_draft__vehicle_id__vehicle__id');

  $$VehicleTableTableProcessedTableManager? get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id');
    if ($_column == null) return null;
    final manager = $$VehicleTableTableTableManager($_db, $_db.vehicleTable)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$DraftAnswerTableTable, List<DraftAnswerEntry>>
      _draftAnswerTableRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.draftAnswerTable,
              aliasName: 'claim_draft__id__draft_answer__draft_id');

  $$DraftAnswerTableTableProcessedTableManager get draftAnswerTableRefs {
    final manager =
        $$DraftAnswerTableTableTableManager($_db, $_db.draftAnswerTable)
            .filter((f) => f.draftId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_draftAnswerTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$EvidenceLinkTableTable, List<EvidenceLinkEntry>>
      _evidenceLinkTableRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.evidenceLinkTable,
              aliasName: 'claim_draft__id__evidence_link__draft_id');

  $$EvidenceLinkTableTableProcessedTableManager get evidenceLinkTableRefs {
    final manager =
        $$EvidenceLinkTableTableTableManager($_db, $_db.evidenceLinkTable)
            .filter((f) => f.draftId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_evidenceLinkTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ClaimDraftTableTableFilterComposer
    extends Composer<_$AppDatabase, $ClaimDraftTableTable> {
  $$ClaimDraftTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerUid => $composableBuilder(
      column: $table.ownerUid, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get schemaId => $composableBuilder(
      column: $table.schemaId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get schemaVersion => $composableBuilder(
      column: $table.schemaVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get currentStep => $composableBuilder(
      column: $table.currentStep, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clientRequestId => $composableBuilder(
      column: $table.clientRequestId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serverClaimId => $composableBuilder(
      column: $table.serverClaimId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$VehicleTableTableFilterComposer get vehicleId {
    final $$VehicleTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.vehicleId,
        referencedTable: $db.vehicleTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$VehicleTableTableFilterComposer(
              $db: $db,
              $table: $db.vehicleTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> draftAnswerTableRefs(
      Expression<bool> Function($$DraftAnswerTableTableFilterComposer f) f) {
    final $$DraftAnswerTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.draftAnswerTable,
        getReferencedColumn: (t) => t.draftId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DraftAnswerTableTableFilterComposer(
              $db: $db,
              $table: $db.draftAnswerTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> evidenceLinkTableRefs(
      Expression<bool> Function($$EvidenceLinkTableTableFilterComposer f) f) {
    final $$EvidenceLinkTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.evidenceLinkTable,
        getReferencedColumn: (t) => t.draftId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EvidenceLinkTableTableFilterComposer(
              $db: $db,
              $table: $db.evidenceLinkTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ClaimDraftTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ClaimDraftTableTable> {
  $$ClaimDraftTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerUid => $composableBuilder(
      column: $table.ownerUid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get schemaId => $composableBuilder(
      column: $table.schemaId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
      column: $table.schemaVersion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get currentStep => $composableBuilder(
      column: $table.currentStep, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clientRequestId => $composableBuilder(
      column: $table.clientRequestId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serverClaimId => $composableBuilder(
      column: $table.serverClaimId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$VehicleTableTableOrderingComposer get vehicleId {
    final $$VehicleTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.vehicleId,
        referencedTable: $db.vehicleTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$VehicleTableTableOrderingComposer(
              $db: $db,
              $table: $db.vehicleTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ClaimDraftTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClaimDraftTableTable> {
  $$ClaimDraftTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUid =>
      $composableBuilder(column: $table.ownerUid, builder: (column) => column);

  GeneratedColumn<String> get schemaId =>
      $composableBuilder(column: $table.schemaId, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
      column: $table.schemaVersion, builder: (column) => column);

  GeneratedColumn<int> get currentStep => $composableBuilder(
      column: $table.currentStep, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get clientRequestId => $composableBuilder(
      column: $table.clientRequestId, builder: (column) => column);

  GeneratedColumn<String> get serverClaimId => $composableBuilder(
      column: $table.serverClaimId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$VehicleTableTableAnnotationComposer get vehicleId {
    final $$VehicleTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.vehicleId,
        referencedTable: $db.vehicleTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$VehicleTableTableAnnotationComposer(
              $db: $db,
              $table: $db.vehicleTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> draftAnswerTableRefs<T extends Object>(
      Expression<T> Function($$DraftAnswerTableTableAnnotationComposer a) f) {
    final $$DraftAnswerTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.draftAnswerTable,
        getReferencedColumn: (t) => t.draftId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DraftAnswerTableTableAnnotationComposer(
              $db: $db,
              $table: $db.draftAnswerTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> evidenceLinkTableRefs<T extends Object>(
      Expression<T> Function($$EvidenceLinkTableTableAnnotationComposer a) f) {
    final $$EvidenceLinkTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.evidenceLinkTable,
            getReferencedColumn: (t) => t.draftId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$EvidenceLinkTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.evidenceLinkTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$ClaimDraftTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ClaimDraftTableTable,
    ClaimDraftEntry,
    $$ClaimDraftTableTableFilterComposer,
    $$ClaimDraftTableTableOrderingComposer,
    $$ClaimDraftTableTableAnnotationComposer,
    $$ClaimDraftTableTableCreateCompanionBuilder,
    $$ClaimDraftTableTableUpdateCompanionBuilder,
    (ClaimDraftEntry, $$ClaimDraftTableTableReferences),
    ClaimDraftEntry,
    PrefetchHooks Function(
        {bool vehicleId,
        bool draftAnswerTableRefs,
        bool evidenceLinkTableRefs})> {
  $$ClaimDraftTableTableTableManager(
      _$AppDatabase db, $ClaimDraftTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClaimDraftTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClaimDraftTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClaimDraftTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> ownerUid = const Value.absent(),
            Value<String> schemaId = const Value.absent(),
            Value<int> schemaVersion = const Value.absent(),
            Value<String?> vehicleId = const Value.absent(),
            Value<int> currentStep = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> clientRequestId = const Value.absent(),
            Value<String?> serverClaimId = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ClaimDraftTableCompanion(
            id: id,
            ownerUid: ownerUid,
            schemaId: schemaId,
            schemaVersion: schemaVersion,
            vehicleId: vehicleId,
            currentStep: currentStep,
            status: status,
            clientRequestId: clientRequestId,
            serverClaimId: serverClaimId,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String ownerUid,
            required String schemaId,
            required int schemaVersion,
            Value<String?> vehicleId = const Value.absent(),
            Value<int> currentStep = const Value.absent(),
            Value<String> status = const Value.absent(),
            required String clientRequestId,
            Value<String?> serverClaimId = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              ClaimDraftTableCompanion.insert(
            id: id,
            ownerUid: ownerUid,
            schemaId: schemaId,
            schemaVersion: schemaVersion,
            vehicleId: vehicleId,
            currentStep: currentStep,
            status: status,
            clientRequestId: clientRequestId,
            serverClaimId: serverClaimId,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ClaimDraftTableTable, ClaimDraftEntry>(table),
                    $$ClaimDraftTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {vehicleId = false,
              draftAnswerTableRefs = false,
              evidenceLinkTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (draftAnswerTableRefs) db.draftAnswerTable,
                if (evidenceLinkTableRefs) db.evidenceLinkTable
              ],
              addJoins: <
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
                      dynamic>>(state) {
                if (vehicleId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.vehicleId,
                    referencedTable:
                        $$ClaimDraftTableTableReferences._vehicleIdTable(db),
                    referencedColumn:
                        $$ClaimDraftTableTableReferences._vehicleIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (draftAnswerTableRefs)
                    await $_getPrefetchedDataByColumns<
                            ClaimDraftEntry,
                            $ClaimDraftTableTable,
                            DraftAnswerEntry,
                            $DraftAnswerTableTable>(
                        currentTable: table,
                        referencedTable: $$ClaimDraftTableTableReferences
                            ._draftAnswerTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ClaimDraftTableTableReferences(db, table, p0)
                                .draftAnswerTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'draft_id',
                        typedResults: items),
                  if (evidenceLinkTableRefs)
                    await $_getPrefetchedDataByColumns<
                            ClaimDraftEntry,
                            $ClaimDraftTableTable,
                            EvidenceLinkEntry,
                            $EvidenceLinkTableTable>(
                        currentTable: table,
                        referencedTable: $$ClaimDraftTableTableReferences
                            ._evidenceLinkTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ClaimDraftTableTableReferences(db, table, p0)
                                .evidenceLinkTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'draft_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ClaimDraftTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ClaimDraftTableTable,
    ClaimDraftEntry,
    $$ClaimDraftTableTableFilterComposer,
    $$ClaimDraftTableTableOrderingComposer,
    $$ClaimDraftTableTableAnnotationComposer,
    $$ClaimDraftTableTableCreateCompanionBuilder,
    $$ClaimDraftTableTableUpdateCompanionBuilder,
    (ClaimDraftEntry, $$ClaimDraftTableTableReferences),
    ClaimDraftEntry,
    PrefetchHooks Function(
        {bool vehicleId,
        bool draftAnswerTableRefs,
        bool evidenceLinkTableRefs})>;
typedef $$DraftAnswerTableTableCreateCompanionBuilder
    = DraftAnswerTableCompanion Function({
  required String draftId,
  Value<String> groupKey,
  Value<int> groupIndex,
  required String fieldKey,
  required String valueJson,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$DraftAnswerTableTableUpdateCompanionBuilder
    = DraftAnswerTableCompanion Function({
  Value<String> draftId,
  Value<String> groupKey,
  Value<int> groupIndex,
  Value<String> fieldKey,
  Value<String> valueJson,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$DraftAnswerTableTableReferences extends BaseReferences<
    _$AppDatabase, $DraftAnswerTableTable, DraftAnswerEntry> {
  $$DraftAnswerTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ClaimDraftTableTable _draftIdTable(_$AppDatabase db) =>
      db.claimDraftTable.createAlias('draft_answer__draft_id__claim_draft__id');

  $$ClaimDraftTableTableProcessedTableManager get draftId {
    final $_column = $_itemColumn<String>('draft_id')!;

    final manager =
        $$ClaimDraftTableTableTableManager($_db, $_db.claimDraftTable)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_draftIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$DraftAnswerTableTableFilterComposer
    extends Composer<_$AppDatabase, $DraftAnswerTableTable> {
  $$DraftAnswerTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get groupKey => $composableBuilder(
      column: $table.groupKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get groupIndex => $composableBuilder(
      column: $table.groupIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fieldKey => $composableBuilder(
      column: $table.fieldKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get valueJson => $composableBuilder(
      column: $table.valueJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$ClaimDraftTableTableFilterComposer get draftId {
    final $$ClaimDraftTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.draftId,
        referencedTable: $db.claimDraftTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ClaimDraftTableTableFilterComposer(
              $db: $db,
              $table: $db.claimDraftTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DraftAnswerTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftAnswerTableTable> {
  $$DraftAnswerTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get groupKey => $composableBuilder(
      column: $table.groupKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get groupIndex => $composableBuilder(
      column: $table.groupIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fieldKey => $composableBuilder(
      column: $table.fieldKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get valueJson => $composableBuilder(
      column: $table.valueJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$ClaimDraftTableTableOrderingComposer get draftId {
    final $$ClaimDraftTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.draftId,
        referencedTable: $db.claimDraftTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ClaimDraftTableTableOrderingComposer(
              $db: $db,
              $table: $db.claimDraftTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DraftAnswerTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftAnswerTableTable> {
  $$DraftAnswerTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get groupKey =>
      $composableBuilder(column: $table.groupKey, builder: (column) => column);

  GeneratedColumn<int> get groupIndex => $composableBuilder(
      column: $table.groupIndex, builder: (column) => column);

  GeneratedColumn<String> get fieldKey =>
      $composableBuilder(column: $table.fieldKey, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ClaimDraftTableTableAnnotationComposer get draftId {
    final $$ClaimDraftTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.draftId,
        referencedTable: $db.claimDraftTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ClaimDraftTableTableAnnotationComposer(
              $db: $db,
              $table: $db.claimDraftTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DraftAnswerTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DraftAnswerTableTable,
    DraftAnswerEntry,
    $$DraftAnswerTableTableFilterComposer,
    $$DraftAnswerTableTableOrderingComposer,
    $$DraftAnswerTableTableAnnotationComposer,
    $$DraftAnswerTableTableCreateCompanionBuilder,
    $$DraftAnswerTableTableUpdateCompanionBuilder,
    (DraftAnswerEntry, $$DraftAnswerTableTableReferences),
    DraftAnswerEntry,
    PrefetchHooks Function({bool draftId})> {
  $$DraftAnswerTableTableTableManager(
      _$AppDatabase db, $DraftAnswerTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftAnswerTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftAnswerTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftAnswerTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> draftId = const Value.absent(),
            Value<String> groupKey = const Value.absent(),
            Value<int> groupIndex = const Value.absent(),
            Value<String> fieldKey = const Value.absent(),
            Value<String> valueJson = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DraftAnswerTableCompanion(
            draftId: draftId,
            groupKey: groupKey,
            groupIndex: groupIndex,
            fieldKey: fieldKey,
            valueJson: valueJson,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String draftId,
            Value<String> groupKey = const Value.absent(),
            Value<int> groupIndex = const Value.absent(),
            required String fieldKey,
            required String valueJson,
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              DraftAnswerTableCompanion.insert(
            draftId: draftId,
            groupKey: groupKey,
            groupIndex: groupIndex,
            fieldKey: fieldKey,
            valueJson: valueJson,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$DraftAnswerTableTable, DraftAnswerEntry>(
                        table),
                    $$DraftAnswerTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({draftId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (draftId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.draftId,
                    referencedTable:
                        $$DraftAnswerTableTableReferences._draftIdTable(db),
                    referencedColumn:
                        $$DraftAnswerTableTableReferences._draftIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$DraftAnswerTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DraftAnswerTableTable,
    DraftAnswerEntry,
    $$DraftAnswerTableTableFilterComposer,
    $$DraftAnswerTableTableOrderingComposer,
    $$DraftAnswerTableTableAnnotationComposer,
    $$DraftAnswerTableTableCreateCompanionBuilder,
    $$DraftAnswerTableTableUpdateCompanionBuilder,
    (DraftAnswerEntry, $$DraftAnswerTableTableReferences),
    DraftAnswerEntry,
    PrefetchHooks Function({bool draftId})>;
typedef $$EvidenceLinkTableTableCreateCompanionBuilder
    = EvidenceLinkTableCompanion Function({
  required String id,
  required String evidenceId,
  Value<String?> draftId,
  Value<String?> claimId,
  required String slotKey,
  Value<int> addedLater,
  required int attachedAt,
  Value<int> rowid,
});
typedef $$EvidenceLinkTableTableUpdateCompanionBuilder
    = EvidenceLinkTableCompanion Function({
  Value<String> id,
  Value<String> evidenceId,
  Value<String?> draftId,
  Value<String?> claimId,
  Value<String> slotKey,
  Value<int> addedLater,
  Value<int> attachedAt,
  Value<int> rowid,
});

final class $$EvidenceLinkTableTableReferences extends BaseReferences<
    _$AppDatabase, $EvidenceLinkTableTable, EvidenceLinkEntry> {
  $$EvidenceLinkTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $EvidenceTableTable _evidenceIdTable(_$AppDatabase db) =>
      db.evidenceTable.createAlias('evidence_link__evidence_id__evidence__id');

  $$EvidenceTableTableProcessedTableManager get evidenceId {
    final $_column = $_itemColumn<String>('evidence_id')!;

    final manager = $$EvidenceTableTableTableManager($_db, $_db.evidenceTable)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_evidenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ClaimDraftTableTable _draftIdTable(_$AppDatabase db) =>
      db.claimDraftTable
          .createAlias('evidence_link__draft_id__claim_draft__id');

  $$ClaimDraftTableTableProcessedTableManager? get draftId {
    final $_column = $_itemColumn<String>('draft_id');
    if ($_column == null) return null;
    final manager =
        $$ClaimDraftTableTableTableManager($_db, $_db.claimDraftTable)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_draftIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$EvidenceLinkTableTableFilterComposer
    extends Composer<_$AppDatabase, $EvidenceLinkTableTable> {
  $$EvidenceLinkTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get claimId => $composableBuilder(
      column: $table.claimId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get slotKey => $composableBuilder(
      column: $table.slotKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get addedLater => $composableBuilder(
      column: $table.addedLater, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attachedAt => $composableBuilder(
      column: $table.attachedAt, builder: (column) => ColumnFilters(column));

  $$EvidenceTableTableFilterComposer get evidenceId {
    final $$EvidenceTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.evidenceId,
        referencedTable: $db.evidenceTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EvidenceTableTableFilterComposer(
              $db: $db,
              $table: $db.evidenceTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ClaimDraftTableTableFilterComposer get draftId {
    final $$ClaimDraftTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.draftId,
        referencedTable: $db.claimDraftTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ClaimDraftTableTableFilterComposer(
              $db: $db,
              $table: $db.claimDraftTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$EvidenceLinkTableTableOrderingComposer
    extends Composer<_$AppDatabase, $EvidenceLinkTableTable> {
  $$EvidenceLinkTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get claimId => $composableBuilder(
      column: $table.claimId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get slotKey => $composableBuilder(
      column: $table.slotKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get addedLater => $composableBuilder(
      column: $table.addedLater, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attachedAt => $composableBuilder(
      column: $table.attachedAt, builder: (column) => ColumnOrderings(column));

  $$EvidenceTableTableOrderingComposer get evidenceId {
    final $$EvidenceTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.evidenceId,
        referencedTable: $db.evidenceTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EvidenceTableTableOrderingComposer(
              $db: $db,
              $table: $db.evidenceTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ClaimDraftTableTableOrderingComposer get draftId {
    final $$ClaimDraftTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.draftId,
        referencedTable: $db.claimDraftTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ClaimDraftTableTableOrderingComposer(
              $db: $db,
              $table: $db.claimDraftTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$EvidenceLinkTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $EvidenceLinkTableTable> {
  $$EvidenceLinkTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get claimId =>
      $composableBuilder(column: $table.claimId, builder: (column) => column);

  GeneratedColumn<String> get slotKey =>
      $composableBuilder(column: $table.slotKey, builder: (column) => column);

  GeneratedColumn<int> get addedLater => $composableBuilder(
      column: $table.addedLater, builder: (column) => column);

  GeneratedColumn<int> get attachedAt => $composableBuilder(
      column: $table.attachedAt, builder: (column) => column);

  $$EvidenceTableTableAnnotationComposer get evidenceId {
    final $$EvidenceTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.evidenceId,
        referencedTable: $db.evidenceTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EvidenceTableTableAnnotationComposer(
              $db: $db,
              $table: $db.evidenceTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ClaimDraftTableTableAnnotationComposer get draftId {
    final $$ClaimDraftTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.draftId,
        referencedTable: $db.claimDraftTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ClaimDraftTableTableAnnotationComposer(
              $db: $db,
              $table: $db.claimDraftTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$EvidenceLinkTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $EvidenceLinkTableTable,
    EvidenceLinkEntry,
    $$EvidenceLinkTableTableFilterComposer,
    $$EvidenceLinkTableTableOrderingComposer,
    $$EvidenceLinkTableTableAnnotationComposer,
    $$EvidenceLinkTableTableCreateCompanionBuilder,
    $$EvidenceLinkTableTableUpdateCompanionBuilder,
    (EvidenceLinkEntry, $$EvidenceLinkTableTableReferences),
    EvidenceLinkEntry,
    PrefetchHooks Function({bool evidenceId, bool draftId})> {
  $$EvidenceLinkTableTableTableManager(
      _$AppDatabase db, $EvidenceLinkTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EvidenceLinkTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EvidenceLinkTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EvidenceLinkTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> evidenceId = const Value.absent(),
            Value<String?> draftId = const Value.absent(),
            Value<String?> claimId = const Value.absent(),
            Value<String> slotKey = const Value.absent(),
            Value<int> addedLater = const Value.absent(),
            Value<int> attachedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EvidenceLinkTableCompanion(
            id: id,
            evidenceId: evidenceId,
            draftId: draftId,
            claimId: claimId,
            slotKey: slotKey,
            addedLater: addedLater,
            attachedAt: attachedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String evidenceId,
            Value<String?> draftId = const Value.absent(),
            Value<String?> claimId = const Value.absent(),
            required String slotKey,
            Value<int> addedLater = const Value.absent(),
            required int attachedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              EvidenceLinkTableCompanion.insert(
            id: id,
            evidenceId: evidenceId,
            draftId: draftId,
            claimId: claimId,
            slotKey: slotKey,
            addedLater: addedLater,
            attachedAt: attachedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$EvidenceLinkTableTable, EvidenceLinkEntry>(
                        table),
                    $$EvidenceLinkTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({evidenceId = false, draftId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (evidenceId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.evidenceId,
                    referencedTable:
                        $$EvidenceLinkTableTableReferences._evidenceIdTable(db),
                    referencedColumn: $$EvidenceLinkTableTableReferences
                        ._evidenceIdTable(db)
                        .id,
                  ) as T;
                }
                if (draftId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.draftId,
                    referencedTable:
                        $$EvidenceLinkTableTableReferences._draftIdTable(db),
                    referencedColumn:
                        $$EvidenceLinkTableTableReferences._draftIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$EvidenceLinkTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $EvidenceLinkTableTable,
    EvidenceLinkEntry,
    $$EvidenceLinkTableTableFilterComposer,
    $$EvidenceLinkTableTableOrderingComposer,
    $$EvidenceLinkTableTableAnnotationComposer,
    $$EvidenceLinkTableTableCreateCompanionBuilder,
    $$EvidenceLinkTableTableUpdateCompanionBuilder,
    (EvidenceLinkEntry, $$EvidenceLinkTableTableReferences),
    EvidenceLinkEntry,
    PrefetchHooks Function({bool evidenceId, bool draftId})>;
typedef $$OutboxTableTableCreateCompanionBuilder = OutboxTableCompanion
    Function({
  required String id,
  required String type,
  required String payloadJson,
  required String state,
  Value<int> attempts,
  required int nextAttemptAt,
  Value<String?> lastError,
  required String idempotencyKey,
  required int createdAt,
  Value<int> rowid,
});
typedef $$OutboxTableTableUpdateCompanionBuilder = OutboxTableCompanion
    Function({
  Value<String> id,
  Value<String> type,
  Value<String> payloadJson,
  Value<String> state,
  Value<int> attempts,
  Value<int> nextAttemptAt,
  Value<String?> lastError,
  Value<String> idempotencyKey,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$OutboxTableTableReferences
    extends BaseReferences<_$AppDatabase, $OutboxTableTable, OutboxEntry> {
  $$OutboxTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$OutboxDependencyTableTable,
      List<OutboxDependencyEntry>> _dependencyCommandsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.outboxDependencyTable,
          aliasName: 'outbox__id__outbox_dependency__command_id');

  $$OutboxDependencyTableTableProcessedTableManager get dependencyCommands {
    final manager = $$OutboxDependencyTableTableTableManager(
            $_db, $_db.outboxDependencyTable)
        .filter((f) => f.commandId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dependencyCommandsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$OutboxDependencyTableTable,
      List<OutboxDependencyEntry>> _dependsOnCommandsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.outboxDependencyTable,
          aliasName: 'outbox__id__outbox_dependency__depends_on_id');

  $$OutboxDependencyTableTableProcessedTableManager get dependsOnCommands {
    final manager = $$OutboxDependencyTableTableTableManager(
            $_db, $_db.outboxDependencyTable)
        .filter((f) => f.dependsOnId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dependsOnCommandsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$OutboxTableTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxTableTable> {
  $$OutboxTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get state => $composableBuilder(
      column: $table.state, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get nextAttemptAt => $composableBuilder(
      column: $table.nextAttemptAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
      column: $table.idempotencyKey,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  Expression<bool> dependencyCommands(
      Expression<bool> Function($$OutboxDependencyTableTableFilterComposer f)
          f) {
    final $$OutboxDependencyTableTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.outboxDependencyTable,
            getReferencedColumn: (t) => t.commandId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$OutboxDependencyTableTableFilterComposer(
                  $db: $db,
                  $table: $db.outboxDependencyTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<bool> dependsOnCommands(
      Expression<bool> Function($$OutboxDependencyTableTableFilterComposer f)
          f) {
    final $$OutboxDependencyTableTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.outboxDependencyTable,
            getReferencedColumn: (t) => t.dependsOnId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$OutboxDependencyTableTableFilterComposer(
                  $db: $db,
                  $table: $db.outboxDependencyTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$OutboxTableTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxTableTable> {
  $$OutboxTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get state => $composableBuilder(
      column: $table.state, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get nextAttemptAt => $composableBuilder(
      column: $table.nextAttemptAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
      column: $table.idempotencyKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$OutboxTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxTableTable> {
  $$OutboxTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get nextAttemptAt => $composableBuilder(
      column: $table.nextAttemptAt, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
      column: $table.idempotencyKey, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> dependencyCommands<T extends Object>(
      Expression<T> Function($$OutboxDependencyTableTableAnnotationComposer a)
          f) {
    final $$OutboxDependencyTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.outboxDependencyTable,
            getReferencedColumn: (t) => t.commandId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$OutboxDependencyTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.outboxDependencyTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> dependsOnCommands<T extends Object>(
      Expression<T> Function($$OutboxDependencyTableTableAnnotationComposer a)
          f) {
    final $$OutboxDependencyTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.outboxDependencyTable,
            getReferencedColumn: (t) => t.dependsOnId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$OutboxDependencyTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.outboxDependencyTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$OutboxTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $OutboxTableTable,
    OutboxEntry,
    $$OutboxTableTableFilterComposer,
    $$OutboxTableTableOrderingComposer,
    $$OutboxTableTableAnnotationComposer,
    $$OutboxTableTableCreateCompanionBuilder,
    $$OutboxTableTableUpdateCompanionBuilder,
    (OutboxEntry, $$OutboxTableTableReferences),
    OutboxEntry,
    PrefetchHooks Function({bool dependencyCommands, bool dependsOnCommands})> {
  $$OutboxTableTableTableManager(_$AppDatabase db, $OutboxTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<String> state = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<int> nextAttemptAt = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<String> idempotencyKey = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              OutboxTableCompanion(
            id: id,
            type: type,
            payloadJson: payloadJson,
            state: state,
            attempts: attempts,
            nextAttemptAt: nextAttemptAt,
            lastError: lastError,
            idempotencyKey: idempotencyKey,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String type,
            required String payloadJson,
            required String state,
            Value<int> attempts = const Value.absent(),
            required int nextAttemptAt,
            Value<String?> lastError = const Value.absent(),
            required String idempotencyKey,
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              OutboxTableCompanion.insert(
            id: id,
            type: type,
            payloadJson: payloadJson,
            state: state,
            attempts: attempts,
            nextAttemptAt: nextAttemptAt,
            lastError: lastError,
            idempotencyKey: idempotencyKey,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$OutboxTableTable, OutboxEntry>(table),
                    $$OutboxTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {dependencyCommands = false, dependsOnCommands = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (dependencyCommands) db.outboxDependencyTable,
                if (dependsOnCommands) db.outboxDependencyTable
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (dependencyCommands)
                    await $_getPrefetchedDataByColumns<
                            OutboxEntry,
                            $OutboxTableTable,
                            OutboxDependencyEntry,
                            $OutboxDependencyTableTable>(
                        currentTable: table,
                        referencedTable: $$OutboxTableTableReferences
                            ._dependencyCommandsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$OutboxTableTableReferences(db, table, p0)
                                .dependencyCommands,
                        currentColumn: 'id',
                        referencedColumn: 'command_id',
                        typedResults: items),
                  if (dependsOnCommands)
                    await $_getPrefetchedDataByColumns<
                            OutboxEntry,
                            $OutboxTableTable,
                            OutboxDependencyEntry,
                            $OutboxDependencyTableTable>(
                        currentTable: table,
                        referencedTable: $$OutboxTableTableReferences
                            ._dependsOnCommandsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$OutboxTableTableReferences(db, table, p0)
                                .dependsOnCommands,
                        currentColumn: 'id',
                        referencedColumn: 'depends_on_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$OutboxTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $OutboxTableTable,
    OutboxEntry,
    $$OutboxTableTableFilterComposer,
    $$OutboxTableTableOrderingComposer,
    $$OutboxTableTableAnnotationComposer,
    $$OutboxTableTableCreateCompanionBuilder,
    $$OutboxTableTableUpdateCompanionBuilder,
    (OutboxEntry, $$OutboxTableTableReferences),
    OutboxEntry,
    PrefetchHooks Function({bool dependencyCommands, bool dependsOnCommands})>;
typedef $$OutboxDependencyTableTableCreateCompanionBuilder
    = OutboxDependencyTableCompanion Function({
  required String commandId,
  required String dependsOnId,
  Value<int> rowid,
});
typedef $$OutboxDependencyTableTableUpdateCompanionBuilder
    = OutboxDependencyTableCompanion Function({
  Value<String> commandId,
  Value<String> dependsOnId,
  Value<int> rowid,
});

final class $$OutboxDependencyTableTableReferences extends BaseReferences<
    _$AppDatabase, $OutboxDependencyTableTable, OutboxDependencyEntry> {
  $$OutboxDependencyTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $OutboxTableTable _commandIdTable(_$AppDatabase db) =>
      db.outboxTable.createAlias('outbox_dependency__command_id__outbox__id');

  $$OutboxTableTableProcessedTableManager get commandId {
    final $_column = $_itemColumn<String>('command_id')!;

    final manager = $$OutboxTableTableTableManager($_db, $_db.outboxTable)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_commandIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $OutboxTableTable _dependsOnIdTable(_$AppDatabase db) => db.outboxTable
      .createAlias('outbox_dependency__depends_on_id__outbox__id');

  $$OutboxTableTableProcessedTableManager get dependsOnId {
    final $_column = $_itemColumn<String>('depends_on_id')!;

    final manager = $$OutboxTableTableTableManager($_db, $_db.outboxTable)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dependsOnIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$OutboxDependencyTableTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxDependencyTableTable> {
  $$OutboxDependencyTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$OutboxTableTableFilterComposer get commandId {
    final $$OutboxTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.commandId,
        referencedTable: $db.outboxTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$OutboxTableTableFilterComposer(
              $db: $db,
              $table: $db.outboxTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$OutboxTableTableFilterComposer get dependsOnId {
    final $$OutboxTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.dependsOnId,
        referencedTable: $db.outboxTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$OutboxTableTableFilterComposer(
              $db: $db,
              $table: $db.outboxTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$OutboxDependencyTableTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxDependencyTableTable> {
  $$OutboxDependencyTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$OutboxTableTableOrderingComposer get commandId {
    final $$OutboxTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.commandId,
        referencedTable: $db.outboxTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$OutboxTableTableOrderingComposer(
              $db: $db,
              $table: $db.outboxTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$OutboxTableTableOrderingComposer get dependsOnId {
    final $$OutboxTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.dependsOnId,
        referencedTable: $db.outboxTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$OutboxTableTableOrderingComposer(
              $db: $db,
              $table: $db.outboxTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$OutboxDependencyTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxDependencyTableTable> {
  $$OutboxDependencyTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$OutboxTableTableAnnotationComposer get commandId {
    final $$OutboxTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.commandId,
        referencedTable: $db.outboxTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$OutboxTableTableAnnotationComposer(
              $db: $db,
              $table: $db.outboxTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$OutboxTableTableAnnotationComposer get dependsOnId {
    final $$OutboxTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.dependsOnId,
        referencedTable: $db.outboxTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$OutboxTableTableAnnotationComposer(
              $db: $db,
              $table: $db.outboxTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$OutboxDependencyTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $OutboxDependencyTableTable,
    OutboxDependencyEntry,
    $$OutboxDependencyTableTableFilterComposer,
    $$OutboxDependencyTableTableOrderingComposer,
    $$OutboxDependencyTableTableAnnotationComposer,
    $$OutboxDependencyTableTableCreateCompanionBuilder,
    $$OutboxDependencyTableTableUpdateCompanionBuilder,
    (OutboxDependencyEntry, $$OutboxDependencyTableTableReferences),
    OutboxDependencyEntry,
    PrefetchHooks Function({bool commandId, bool dependsOnId})> {
  $$OutboxDependencyTableTableTableManager(
      _$AppDatabase db, $OutboxDependencyTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxDependencyTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxDependencyTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxDependencyTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> commandId = const Value.absent(),
            Value<String> dependsOnId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              OutboxDependencyTableCompanion(
            commandId: commandId,
            dependsOnId: dependsOnId,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String commandId,
            required String dependsOnId,
            Value<int> rowid = const Value.absent(),
          }) =>
              OutboxDependencyTableCompanion.insert(
            commandId: commandId,
            dependsOnId: dependsOnId,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$OutboxDependencyTableTable,
                        OutboxDependencyEntry>(table),
                    $$OutboxDependencyTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({commandId = false, dependsOnId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (commandId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.commandId,
                    referencedTable: $$OutboxDependencyTableTableReferences
                        ._commandIdTable(db),
                    referencedColumn: $$OutboxDependencyTableTableReferences
                        ._commandIdTable(db)
                        .id,
                  ) as T;
                }
                if (dependsOnId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.dependsOnId,
                    referencedTable: $$OutboxDependencyTableTableReferences
                        ._dependsOnIdTable(db),
                    referencedColumn: $$OutboxDependencyTableTableReferences
                        ._dependsOnIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$OutboxDependencyTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $OutboxDependencyTableTable,
        OutboxDependencyEntry,
        $$OutboxDependencyTableTableFilterComposer,
        $$OutboxDependencyTableTableOrderingComposer,
        $$OutboxDependencyTableTableAnnotationComposer,
        $$OutboxDependencyTableTableCreateCompanionBuilder,
        $$OutboxDependencyTableTableUpdateCompanionBuilder,
        (OutboxDependencyEntry, $$OutboxDependencyTableTableReferences),
        OutboxDependencyEntry,
        PrefetchHooks Function({bool commandId, bool dependsOnId})>;
typedef $$KvCacheTableTableCreateCompanionBuilder = KvCacheTableCompanion
    Function({
  required String key,
  required String valueJson,
  required int fetchedAt,
  required int ttlSeconds,
  Value<int> rowid,
});
typedef $$KvCacheTableTableUpdateCompanionBuilder = KvCacheTableCompanion
    Function({
  Value<String> key,
  Value<String> valueJson,
  Value<int> fetchedAt,
  Value<int> ttlSeconds,
  Value<int> rowid,
});

class $$KvCacheTableTableFilterComposer
    extends Composer<_$AppDatabase, $KvCacheTableTable> {
  $$KvCacheTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get valueJson => $composableBuilder(
      column: $table.valueJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ttlSeconds => $composableBuilder(
      column: $table.ttlSeconds, builder: (column) => ColumnFilters(column));
}

class $$KvCacheTableTableOrderingComposer
    extends Composer<_$AppDatabase, $KvCacheTableTable> {
  $$KvCacheTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get valueJson => $composableBuilder(
      column: $table.valueJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ttlSeconds => $composableBuilder(
      column: $table.ttlSeconds, builder: (column) => ColumnOrderings(column));
}

class $$KvCacheTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $KvCacheTableTable> {
  $$KvCacheTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumn<int> get ttlSeconds => $composableBuilder(
      column: $table.ttlSeconds, builder: (column) => column);
}

class $$KvCacheTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $KvCacheTableTable,
    KvCacheEntry,
    $$KvCacheTableTableFilterComposer,
    $$KvCacheTableTableOrderingComposer,
    $$KvCacheTableTableAnnotationComposer,
    $$KvCacheTableTableCreateCompanionBuilder,
    $$KvCacheTableTableUpdateCompanionBuilder,
    (
      KvCacheEntry,
      BaseReferences<_$AppDatabase, $KvCacheTableTable, KvCacheEntry>
    ),
    KvCacheEntry,
    PrefetchHooks Function()> {
  $$KvCacheTableTableTableManager(_$AppDatabase db, $KvCacheTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KvCacheTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KvCacheTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KvCacheTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> valueJson = const Value.absent(),
            Value<int> fetchedAt = const Value.absent(),
            Value<int> ttlSeconds = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              KvCacheTableCompanion(
            key: key,
            valueJson: valueJson,
            fetchedAt: fetchedAt,
            ttlSeconds: ttlSeconds,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String valueJson,
            required int fetchedAt,
            required int ttlSeconds,
            Value<int> rowid = const Value.absent(),
          }) =>
              KvCacheTableCompanion.insert(
            key: key,
            valueJson: valueJson,
            fetchedAt: fetchedAt,
            ttlSeconds: ttlSeconds,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$KvCacheTableTable, KvCacheEntry>(table),
                    BaseReferences<_$AppDatabase, $KvCacheTableTable,
                        KvCacheEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$KvCacheTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $KvCacheTableTable,
    KvCacheEntry,
    $$KvCacheTableTableFilterComposer,
    $$KvCacheTableTableOrderingComposer,
    $$KvCacheTableTableAnnotationComposer,
    $$KvCacheTableTableCreateCompanionBuilder,
    $$KvCacheTableTableUpdateCompanionBuilder,
    (
      KvCacheEntry,
      BaseReferences<_$AppDatabase, $KvCacheTableTable, KvCacheEntry>
    ),
    KvCacheEntry,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$InsurerTableTableTableManager get insurerTable =>
      $$InsurerTableTableTableManager(_db, _db.insurerTable);
  $$BranchTableTableTableManager get branchTable =>
      $$BranchTableTableTableManager(_db, _db.branchTable);
  $$VehicleTableTableTableManager get vehicleTable =>
      $$VehicleTableTableTableManager(_db, _db.vehicleTable);
  $$SceneSessionTableTableTableManager get sceneSessionTable =>
      $$SceneSessionTableTableTableManager(_db, _db.sceneSessionTable);
  $$EvidenceTableTableTableManager get evidenceTable =>
      $$EvidenceTableTableTableManager(_db, _db.evidenceTable);
  $$ClaimDraftTableTableTableManager get claimDraftTable =>
      $$ClaimDraftTableTableTableManager(_db, _db.claimDraftTable);
  $$DraftAnswerTableTableTableManager get draftAnswerTable =>
      $$DraftAnswerTableTableTableManager(_db, _db.draftAnswerTable);
  $$EvidenceLinkTableTableTableManager get evidenceLinkTable =>
      $$EvidenceLinkTableTableTableManager(_db, _db.evidenceLinkTable);
  $$OutboxTableTableTableManager get outboxTable =>
      $$OutboxTableTableTableManager(_db, _db.outboxTable);
  $$OutboxDependencyTableTableTableManager get outboxDependencyTable =>
      $$OutboxDependencyTableTableTableManager(_db, _db.outboxDependencyTable);
  $$KvCacheTableTableTableManager get kvCacheTable =>
      $$KvCacheTableTableTableManager(_db, _db.kvCacheTable);
}
