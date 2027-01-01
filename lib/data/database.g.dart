// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles with TableInfo<$ProfilesTable, Profile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sellerNameMeta = const VerificationMeta(
    'sellerName',
  );
  @override
  late final GeneratedColumn<String> sellerName = GeneratedColumn<String>(
    'seller_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _stallNameMeta = const VerificationMeta(
    'stallName',
  );
  @override
  late final GeneratedColumn<String> stallName = GeneratedColumn<String>(
    'stall_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _productMeta = const VerificationMeta(
    'product',
  );
  @override
  late final GeneratedColumn<String> product = GeneratedColumn<String>(
    'product',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _stallSetUpMeta = const VerificationMeta(
    'stallSetUp',
  );
  @override
  late final GeneratedColumn<bool> stallSetUp = GeneratedColumn<bool>(
    'stall_set_up',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("stall_set_up" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sampleMeta = const VerificationMeta('sample');
  @override
  late final GeneratedColumn<bool> sample = GeneratedColumn<bool>(
    'sample',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sample" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ownDailyLimitSenMeta = const VerificationMeta(
    'ownDailyLimitSen',
  );
  @override
  late final GeneratedColumn<int> ownDailyLimitSen = GeneratedColumn<int>(
    'own_daily_limit_sen',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _salaryThresholdSenMeta =
      const VerificationMeta('salaryThresholdSen');
  @override
  late final GeneratedColumn<int> salaryThresholdSen = GeneratedColumn<int>(
    'salary_threshold_sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(50000),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sellerName,
    stallName,
    product,
    stallSetUp,
    sample,
    ownDailyLimitSen,
    salaryThresholdSen,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Profile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('seller_name')) {
      context.handle(
        _sellerNameMeta,
        sellerName.isAcceptableOrUnknown(data['seller_name']!, _sellerNameMeta),
      );
    }
    if (data.containsKey('stall_name')) {
      context.handle(
        _stallNameMeta,
        stallName.isAcceptableOrUnknown(data['stall_name']!, _stallNameMeta),
      );
    }
    if (data.containsKey('product')) {
      context.handle(
        _productMeta,
        product.isAcceptableOrUnknown(data['product']!, _productMeta),
      );
    }
    if (data.containsKey('stall_set_up')) {
      context.handle(
        _stallSetUpMeta,
        stallSetUp.isAcceptableOrUnknown(
          data['stall_set_up']!,
          _stallSetUpMeta,
        ),
      );
    }
    if (data.containsKey('sample')) {
      context.handle(
        _sampleMeta,
        sample.isAcceptableOrUnknown(data['sample']!, _sampleMeta),
      );
    }
    if (data.containsKey('own_daily_limit_sen')) {
      context.handle(
        _ownDailyLimitSenMeta,
        ownDailyLimitSen.isAcceptableOrUnknown(
          data['own_daily_limit_sen']!,
          _ownDailyLimitSenMeta,
        ),
      );
    }
    if (data.containsKey('salary_threshold_sen')) {
      context.handle(
        _salaryThresholdSenMeta,
        salaryThresholdSen.isAcceptableOrUnknown(
          data['salary_threshold_sen']!,
          _salaryThresholdSenMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Profile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Profile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sellerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seller_name'],
      )!,
      stallName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stall_name'],
      )!,
      product: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product'],
      )!,
      stallSetUp: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stall_set_up'],
      )!,
      sample: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sample'],
      )!,
      ownDailyLimitSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}own_daily_limit_sen'],
      ),
      salaryThresholdSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}salary_threshold_sen'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class Profile extends DataClass implements Insertable<Profile> {
  final int id;
  final String sellerName;
  final String stallName;
  final String product;
  final bool stallSetUp;

  /// Set up by "Try a sample stall"; clearing the sample resets it.
  final bool sample;

  /// Your own daily spending limit; null = worked out from income (v4).
  final int? ownDailyLimitSen;

  /// Income of at least this on a day makes it a green salary day (v4).
  final int salaryThresholdSen;
  const Profile({
    required this.id,
    required this.sellerName,
    required this.stallName,
    required this.product,
    required this.stallSetUp,
    required this.sample,
    this.ownDailyLimitSen,
    required this.salaryThresholdSen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['seller_name'] = Variable<String>(sellerName);
    map['stall_name'] = Variable<String>(stallName);
    map['product'] = Variable<String>(product);
    map['stall_set_up'] = Variable<bool>(stallSetUp);
    map['sample'] = Variable<bool>(sample);
    if (!nullToAbsent || ownDailyLimitSen != null) {
      map['own_daily_limit_sen'] = Variable<int>(ownDailyLimitSen);
    }
    map['salary_threshold_sen'] = Variable<int>(salaryThresholdSen);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      sellerName: Value(sellerName),
      stallName: Value(stallName),
      product: Value(product),
      stallSetUp: Value(stallSetUp),
      sample: Value(sample),
      ownDailyLimitSen: ownDailyLimitSen == null && nullToAbsent
          ? const Value.absent()
          : Value(ownDailyLimitSen),
      salaryThresholdSen: Value(salaryThresholdSen),
    );
  }

  factory Profile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profile(
      id: serializer.fromJson<int>(json['id']),
      sellerName: serializer.fromJson<String>(json['sellerName']),
      stallName: serializer.fromJson<String>(json['stallName']),
      product: serializer.fromJson<String>(json['product']),
      stallSetUp: serializer.fromJson<bool>(json['stallSetUp']),
      sample: serializer.fromJson<bool>(json['sample']),
      ownDailyLimitSen: serializer.fromJson<int?>(json['ownDailyLimitSen']),
      salaryThresholdSen: serializer.fromJson<int>(json['salaryThresholdSen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sellerName': serializer.toJson<String>(sellerName),
      'stallName': serializer.toJson<String>(stallName),
      'product': serializer.toJson<String>(product),
      'stallSetUp': serializer.toJson<bool>(stallSetUp),
      'sample': serializer.toJson<bool>(sample),
      'ownDailyLimitSen': serializer.toJson<int?>(ownDailyLimitSen),
      'salaryThresholdSen': serializer.toJson<int>(salaryThresholdSen),
    };
  }

  Profile copyWith({
    int? id,
    String? sellerName,
    String? stallName,
    String? product,
    bool? stallSetUp,
    bool? sample,
    Value<int?> ownDailyLimitSen = const Value.absent(),
    int? salaryThresholdSen,
  }) => Profile(
    id: id ?? this.id,
    sellerName: sellerName ?? this.sellerName,
    stallName: stallName ?? this.stallName,
    product: product ?? this.product,
    stallSetUp: stallSetUp ?? this.stallSetUp,
    sample: sample ?? this.sample,
    ownDailyLimitSen: ownDailyLimitSen.present
        ? ownDailyLimitSen.value
        : this.ownDailyLimitSen,
    salaryThresholdSen: salaryThresholdSen ?? this.salaryThresholdSen,
  );
  Profile copyWithCompanion(ProfilesCompanion data) {
    return Profile(
      id: data.id.present ? data.id.value : this.id,
      sellerName: data.sellerName.present
          ? data.sellerName.value
          : this.sellerName,
      stallName: data.stallName.present ? data.stallName.value : this.stallName,
      product: data.product.present ? data.product.value : this.product,
      stallSetUp: data.stallSetUp.present
          ? data.stallSetUp.value
          : this.stallSetUp,
      sample: data.sample.present ? data.sample.value : this.sample,
      ownDailyLimitSen: data.ownDailyLimitSen.present
          ? data.ownDailyLimitSen.value
          : this.ownDailyLimitSen,
      salaryThresholdSen: data.salaryThresholdSen.present
          ? data.salaryThresholdSen.value
          : this.salaryThresholdSen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profile(')
          ..write('id: $id, ')
          ..write('sellerName: $sellerName, ')
          ..write('stallName: $stallName, ')
          ..write('product: $product, ')
          ..write('stallSetUp: $stallSetUp, ')
          ..write('sample: $sample, ')
          ..write('ownDailyLimitSen: $ownDailyLimitSen, ')
          ..write('salaryThresholdSen: $salaryThresholdSen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sellerName,
    stallName,
    product,
    stallSetUp,
    sample,
    ownDailyLimitSen,
    salaryThresholdSen,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profile &&
          other.id == this.id &&
          other.sellerName == this.sellerName &&
          other.stallName == this.stallName &&
          other.product == this.product &&
          other.stallSetUp == this.stallSetUp &&
          other.sample == this.sample &&
          other.ownDailyLimitSen == this.ownDailyLimitSen &&
          other.salaryThresholdSen == this.salaryThresholdSen);
}

class ProfilesCompanion extends UpdateCompanion<Profile> {
  final Value<int> id;
  final Value<String> sellerName;
  final Value<String> stallName;
  final Value<String> product;
  final Value<bool> stallSetUp;
  final Value<bool> sample;
  final Value<int?> ownDailyLimitSen;
  final Value<int> salaryThresholdSen;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.sellerName = const Value.absent(),
    this.stallName = const Value.absent(),
    this.product = const Value.absent(),
    this.stallSetUp = const Value.absent(),
    this.sample = const Value.absent(),
    this.ownDailyLimitSen = const Value.absent(),
    this.salaryThresholdSen = const Value.absent(),
  });
  ProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.sellerName = const Value.absent(),
    this.stallName = const Value.absent(),
    this.product = const Value.absent(),
    this.stallSetUp = const Value.absent(),
    this.sample = const Value.absent(),
    this.ownDailyLimitSen = const Value.absent(),
    this.salaryThresholdSen = const Value.absent(),
  });
  static Insertable<Profile> custom({
    Expression<int>? id,
    Expression<String>? sellerName,
    Expression<String>? stallName,
    Expression<String>? product,
    Expression<bool>? stallSetUp,
    Expression<bool>? sample,
    Expression<int>? ownDailyLimitSen,
    Expression<int>? salaryThresholdSen,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sellerName != null) 'seller_name': sellerName,
      if (stallName != null) 'stall_name': stallName,
      if (product != null) 'product': product,
      if (stallSetUp != null) 'stall_set_up': stallSetUp,
      if (sample != null) 'sample': sample,
      if (ownDailyLimitSen != null) 'own_daily_limit_sen': ownDailyLimitSen,
      if (salaryThresholdSen != null)
        'salary_threshold_sen': salaryThresholdSen,
    });
  }

  ProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? sellerName,
    Value<String>? stallName,
    Value<String>? product,
    Value<bool>? stallSetUp,
    Value<bool>? sample,
    Value<int?>? ownDailyLimitSen,
    Value<int>? salaryThresholdSen,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      sellerName: sellerName ?? this.sellerName,
      stallName: stallName ?? this.stallName,
      product: product ?? this.product,
      stallSetUp: stallSetUp ?? this.stallSetUp,
      sample: sample ?? this.sample,
      ownDailyLimitSen: ownDailyLimitSen ?? this.ownDailyLimitSen,
      salaryThresholdSen: salaryThresholdSen ?? this.salaryThresholdSen,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sellerName.present) {
      map['seller_name'] = Variable<String>(sellerName.value);
    }
    if (stallName.present) {
      map['stall_name'] = Variable<String>(stallName.value);
    }
    if (product.present) {
      map['product'] = Variable<String>(product.value);
    }
    if (stallSetUp.present) {
      map['stall_set_up'] = Variable<bool>(stallSetUp.value);
    }
    if (sample.present) {
      map['sample'] = Variable<bool>(sample.value);
    }
    if (ownDailyLimitSen.present) {
      map['own_daily_limit_sen'] = Variable<int>(ownDailyLimitSen.value);
    }
    if (salaryThresholdSen.present) {
      map['salary_threshold_sen'] = Variable<int>(salaryThresholdSen.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('sellerName: $sellerName, ')
          ..write('stallName: $stallName, ')
          ..write('product: $product, ')
          ..write('stallSetUp: $stallSetUp, ')
          ..write('sample: $sample, ')
          ..write('ownDailyLimitSen: $ownDailyLimitSen, ')
          ..write('salaryThresholdSen: $salaryThresholdSen')
          ..write(')'))
        .toString();
  }
}

class $PlacesTable extends Places with TableInfo<$PlacesTable, Place> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlacesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _feeSenMeta = const VerificationMeta('feeSen');
  @override
  late final GeneratedColumn<int> feeSen = GeneratedColumn<int>(
    'fee_sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _daysMeta = const VerificationMeta('days');
  @override
  late final GeneratedColumn<int> days = GeneratedColumn<int>(
    'days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _closesAtMeta = const VerificationMeta(
    'closesAt',
  );
  @override
  late final GeneratedColumn<int> closesAt = GeneratedColumn<int>(
    'closes_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _sampleMeta = const VerificationMeta('sample');
  @override
  late final GeneratedColumn<bool> sample = GeneratedColumn<bool>(
    'sample',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sample" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    feeSen,
    days,
    closesAt,
    archived,
    sample,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'places';
  @override
  VerificationContext validateIntegrity(
    Insertable<Place> instance, {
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
    if (data.containsKey('fee_sen')) {
      context.handle(
        _feeSenMeta,
        feeSen.isAcceptableOrUnknown(data['fee_sen']!, _feeSenMeta),
      );
    }
    if (data.containsKey('days')) {
      context.handle(
        _daysMeta,
        days.isAcceptableOrUnknown(data['days']!, _daysMeta),
      );
    }
    if (data.containsKey('closes_at')) {
      context.handle(
        _closesAtMeta,
        closesAt.isAcceptableOrUnknown(data['closes_at']!, _closesAtMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('sample')) {
      context.handle(
        _sampleMeta,
        sample.isAcceptableOrUnknown(data['sample']!, _sampleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Place map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Place(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      feeSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fee_sen'],
      )!,
      days: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}days'],
      )!,
      closesAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}closes_at'],
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      sample: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sample'],
      )!,
    );
  }

  @override
  $PlacesTable createAlias(String alias) {
    return $PlacesTable(attachedDatabase, alias);
  }
}

class Place extends DataClass implements Insertable<Place> {
  final int id;
  final String name;
  final int feeSen;

  /// The jadual: which weekdays you sell here, as bits. Monday is 1,
  /// Tuesday 2, Wednesday 4 ... Sunday 64. 0 = not on a fixed day (v10).
  final int days;

  /// When the pasar closes, in minutes after midnight (23:00 = 1380).
  /// Before 4am means after midnight, e.g. 30 = 12:30am. Null = not set
  /// (v10).
  final int? closesAt;

  /// Hidden from pickers but kept, so old nights keep their place name.
  final bool archived;
  final bool sample;
  const Place({
    required this.id,
    required this.name,
    required this.feeSen,
    required this.days,
    this.closesAt,
    required this.archived,
    required this.sample,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['fee_sen'] = Variable<int>(feeSen);
    map['days'] = Variable<int>(days);
    if (!nullToAbsent || closesAt != null) {
      map['closes_at'] = Variable<int>(closesAt);
    }
    map['archived'] = Variable<bool>(archived);
    map['sample'] = Variable<bool>(sample);
    return map;
  }

  PlacesCompanion toCompanion(bool nullToAbsent) {
    return PlacesCompanion(
      id: Value(id),
      name: Value(name),
      feeSen: Value(feeSen),
      days: Value(days),
      closesAt: closesAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closesAt),
      archived: Value(archived),
      sample: Value(sample),
    );
  }

  factory Place.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Place(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      feeSen: serializer.fromJson<int>(json['feeSen']),
      days: serializer.fromJson<int>(json['days']),
      closesAt: serializer.fromJson<int?>(json['closesAt']),
      archived: serializer.fromJson<bool>(json['archived']),
      sample: serializer.fromJson<bool>(json['sample']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'feeSen': serializer.toJson<int>(feeSen),
      'days': serializer.toJson<int>(days),
      'closesAt': serializer.toJson<int?>(closesAt),
      'archived': serializer.toJson<bool>(archived),
      'sample': serializer.toJson<bool>(sample),
    };
  }

  Place copyWith({
    int? id,
    String? name,
    int? feeSen,
    int? days,
    Value<int?> closesAt = const Value.absent(),
    bool? archived,
    bool? sample,
  }) => Place(
    id: id ?? this.id,
    name: name ?? this.name,
    feeSen: feeSen ?? this.feeSen,
    days: days ?? this.days,
    closesAt: closesAt.present ? closesAt.value : this.closesAt,
    archived: archived ?? this.archived,
    sample: sample ?? this.sample,
  );
  Place copyWithCompanion(PlacesCompanion data) {
    return Place(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      feeSen: data.feeSen.present ? data.feeSen.value : this.feeSen,
      days: data.days.present ? data.days.value : this.days,
      closesAt: data.closesAt.present ? data.closesAt.value : this.closesAt,
      archived: data.archived.present ? data.archived.value : this.archived,
      sample: data.sample.present ? data.sample.value : this.sample,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Place(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('feeSen: $feeSen, ')
          ..write('days: $days, ')
          ..write('closesAt: $closesAt, ')
          ..write('archived: $archived, ')
          ..write('sample: $sample')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, feeSen, days, closesAt, archived, sample);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Place &&
          other.id == this.id &&
          other.name == this.name &&
          other.feeSen == this.feeSen &&
          other.days == this.days &&
          other.closesAt == this.closesAt &&
          other.archived == this.archived &&
          other.sample == this.sample);
}

class PlacesCompanion extends UpdateCompanion<Place> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> feeSen;
  final Value<int> days;
  final Value<int?> closesAt;
  final Value<bool> archived;
  final Value<bool> sample;
  const PlacesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.feeSen = const Value.absent(),
    this.days = const Value.absent(),
    this.closesAt = const Value.absent(),
    this.archived = const Value.absent(),
    this.sample = const Value.absent(),
  });
  PlacesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.feeSen = const Value.absent(),
    this.days = const Value.absent(),
    this.closesAt = const Value.absent(),
    this.archived = const Value.absent(),
    this.sample = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Place> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? feeSen,
    Expression<int>? days,
    Expression<int>? closesAt,
    Expression<bool>? archived,
    Expression<bool>? sample,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (feeSen != null) 'fee_sen': feeSen,
      if (days != null) 'days': days,
      if (closesAt != null) 'closes_at': closesAt,
      if (archived != null) 'archived': archived,
      if (sample != null) 'sample': sample,
    });
  }

  PlacesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? feeSen,
    Value<int>? days,
    Value<int?>? closesAt,
    Value<bool>? archived,
    Value<bool>? sample,
  }) {
    return PlacesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      feeSen: feeSen ?? this.feeSen,
      days: days ?? this.days,
      closesAt: closesAt ?? this.closesAt,
      archived: archived ?? this.archived,
      sample: sample ?? this.sample,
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
    if (feeSen.present) {
      map['fee_sen'] = Variable<int>(feeSen.value);
    }
    if (days.present) {
      map['days'] = Variable<int>(days.value);
    }
    if (closesAt.present) {
      map['closes_at'] = Variable<int>(closesAt.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (sample.present) {
      map['sample'] = Variable<bool>(sample.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlacesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('feeSen: $feeSen, ')
          ..write('days: $days, ')
          ..write('closesAt: $closesAt, ')
          ..write('archived: $archived, ')
          ..write('sample: $sample')
          ..write(')'))
        .toString();
  }
}

class $StallNightsTable extends StallNights
    with TableInfo<$StallNightsTable, StallNight> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StallNightsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nightMeta = const VerificationMeta('night');
  @override
  late final GeneratedColumn<String> night = GeneratedColumn<String>(
    'night',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _restingMeta = const VerificationMeta(
    'resting',
  );
  @override
  late final GeneratedColumn<bool> resting = GeneratedColumn<bool>(
    'resting',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("resting" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sampleMeta = const VerificationMeta('sample');
  @override
  late final GeneratedColumn<bool> sample = GeneratedColumn<bool>(
    'sample',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sample" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _restReasonMeta = const VerificationMeta(
    'restReason',
  );
  @override
  late final GeneratedColumn<String> restReason = GeneratedColumn<String>(
    'rest_reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tngPartMeta = const VerificationMeta(
    'tngPart',
  );
  @override
  late final GeneratedColumn<String> tngPart = GeneratedColumn<String>(
    'tng_part',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tngSenMeta = const VerificationMeta('tngSen');
  @override
  late final GeneratedColumn<int> tngSen = GeneratedColumn<int>(
    'tng_sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    night,
    resting,
    sample,
    restReason,
    tngPart,
    tngSen,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stall_nights';
  @override
  VerificationContext validateIntegrity(
    Insertable<StallNight> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('night')) {
      context.handle(
        _nightMeta,
        night.isAcceptableOrUnknown(data['night']!, _nightMeta),
      );
    } else if (isInserting) {
      context.missing(_nightMeta);
    }
    if (data.containsKey('resting')) {
      context.handle(
        _restingMeta,
        resting.isAcceptableOrUnknown(data['resting']!, _restingMeta),
      );
    }
    if (data.containsKey('sample')) {
      context.handle(
        _sampleMeta,
        sample.isAcceptableOrUnknown(data['sample']!, _sampleMeta),
      );
    }
    if (data.containsKey('rest_reason')) {
      context.handle(
        _restReasonMeta,
        restReason.isAcceptableOrUnknown(data['rest_reason']!, _restReasonMeta),
      );
    }
    if (data.containsKey('tng_part')) {
      context.handle(
        _tngPartMeta,
        tngPart.isAcceptableOrUnknown(data['tng_part']!, _tngPartMeta),
      );
    }
    if (data.containsKey('tng_sen')) {
      context.handle(
        _tngSenMeta,
        tngSen.isAcceptableOrUnknown(data['tng_sen']!, _tngSenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {night};
  @override
  StallNight map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StallNight(
      night: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}night'],
      )!,
      resting: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}resting'],
      )!,
      sample: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sample'],
      )!,
      restReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rest_reason'],
      )!,
      tngPart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tng_part'],
      )!,
      tngSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tng_sen'],
      )!,
    );
  }

  @override
  $StallNightsTable createAlias(String alias) {
    return $StallNightsTable(attachedDatabase, alias);
  }
}

class StallNight extends DataClass implements Insertable<StallNight> {
  final String night;
  final bool resting;

  /// A rest night made by "Try a sample stall", so clearing it can remove
  /// it (v5). Marking the night yourself makes it yours.
  final bool sample;

  /// Why you rested: 'hujan', 'takBuka', or '' (no reason given) (v10).
  final String restReason;

  /// How much of the night's QR money came through a TNG merchant QR: 'none',
  /// 'all', 'part' ([tngSen] of it), or '' (not answered) (v13).
  final String tngPart;
  final int tngSen;
  const StallNight({
    required this.night,
    required this.resting,
    required this.sample,
    required this.restReason,
    required this.tngPart,
    required this.tngSen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['night'] = Variable<String>(night);
    map['resting'] = Variable<bool>(resting);
    map['sample'] = Variable<bool>(sample);
    map['rest_reason'] = Variable<String>(restReason);
    map['tng_part'] = Variable<String>(tngPart);
    map['tng_sen'] = Variable<int>(tngSen);
    return map;
  }

  StallNightsCompanion toCompanion(bool nullToAbsent) {
    return StallNightsCompanion(
      night: Value(night),
      resting: Value(resting),
      sample: Value(sample),
      restReason: Value(restReason),
      tngPart: Value(tngPart),
      tngSen: Value(tngSen),
    );
  }

  factory StallNight.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StallNight(
      night: serializer.fromJson<String>(json['night']),
      resting: serializer.fromJson<bool>(json['resting']),
      sample: serializer.fromJson<bool>(json['sample']),
      restReason: serializer.fromJson<String>(json['restReason']),
      tngPart: serializer.fromJson<String>(json['tngPart']),
      tngSen: serializer.fromJson<int>(json['tngSen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'night': serializer.toJson<String>(night),
      'resting': serializer.toJson<bool>(resting),
      'sample': serializer.toJson<bool>(sample),
      'restReason': serializer.toJson<String>(restReason),
      'tngPart': serializer.toJson<String>(tngPart),
      'tngSen': serializer.toJson<int>(tngSen),
    };
  }

  StallNight copyWith({
    String? night,
    bool? resting,
    bool? sample,
    String? restReason,
    String? tngPart,
    int? tngSen,
  }) => StallNight(
    night: night ?? this.night,
    resting: resting ?? this.resting,
    sample: sample ?? this.sample,
    restReason: restReason ?? this.restReason,
    tngPart: tngPart ?? this.tngPart,
    tngSen: tngSen ?? this.tngSen,
  );
  StallNight copyWithCompanion(StallNightsCompanion data) {
    return StallNight(
      night: data.night.present ? data.night.value : this.night,
      resting: data.resting.present ? data.resting.value : this.resting,
      sample: data.sample.present ? data.sample.value : this.sample,
      restReason: data.restReason.present
          ? data.restReason.value
          : this.restReason,
      tngPart: data.tngPart.present ? data.tngPart.value : this.tngPart,
      tngSen: data.tngSen.present ? data.tngSen.value : this.tngSen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StallNight(')
          ..write('night: $night, ')
          ..write('resting: $resting, ')
          ..write('sample: $sample, ')
          ..write('restReason: $restReason, ')
          ..write('tngPart: $tngPart, ')
          ..write('tngSen: $tngSen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(night, resting, sample, restReason, tngPart, tngSen);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StallNight &&
          other.night == this.night &&
          other.resting == this.resting &&
          other.sample == this.sample &&
          other.restReason == this.restReason &&
          other.tngPart == this.tngPart &&
          other.tngSen == this.tngSen);
}

class StallNightsCompanion extends UpdateCompanion<StallNight> {
  final Value<String> night;
  final Value<bool> resting;
  final Value<bool> sample;
  final Value<String> restReason;
  final Value<String> tngPart;
  final Value<int> tngSen;
  final Value<int> rowid;
  const StallNightsCompanion({
    this.night = const Value.absent(),
    this.resting = const Value.absent(),
    this.sample = const Value.absent(),
    this.restReason = const Value.absent(),
    this.tngPart = const Value.absent(),
    this.tngSen = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StallNightsCompanion.insert({
    required String night,
    this.resting = const Value.absent(),
    this.sample = const Value.absent(),
    this.restReason = const Value.absent(),
    this.tngPart = const Value.absent(),
    this.tngSen = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : night = Value(night);
  static Insertable<StallNight> custom({
    Expression<String>? night,
    Expression<bool>? resting,
    Expression<bool>? sample,
    Expression<String>? restReason,
    Expression<String>? tngPart,
    Expression<int>? tngSen,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (night != null) 'night': night,
      if (resting != null) 'resting': resting,
      if (sample != null) 'sample': sample,
      if (restReason != null) 'rest_reason': restReason,
      if (tngPart != null) 'tng_part': tngPart,
      if (tngSen != null) 'tng_sen': tngSen,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StallNightsCompanion copyWith({
    Value<String>? night,
    Value<bool>? resting,
    Value<bool>? sample,
    Value<String>? restReason,
    Value<String>? tngPart,
    Value<int>? tngSen,
    Value<int>? rowid,
  }) {
    return StallNightsCompanion(
      night: night ?? this.night,
      resting: resting ?? this.resting,
      sample: sample ?? this.sample,
      restReason: restReason ?? this.restReason,
      tngPart: tngPart ?? this.tngPart,
      tngSen: tngSen ?? this.tngSen,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (night.present) {
      map['night'] = Variable<String>(night.value);
    }
    if (resting.present) {
      map['resting'] = Variable<bool>(resting.value);
    }
    if (sample.present) {
      map['sample'] = Variable<bool>(sample.value);
    }
    if (restReason.present) {
      map['rest_reason'] = Variable<String>(restReason.value);
    }
    if (tngPart.present) {
      map['tng_part'] = Variable<String>(tngPart.value);
    }
    if (tngSen.present) {
      map['tng_sen'] = Variable<int>(tngSen.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StallNightsCompanion(')
          ..write('night: $night, ')
          ..write('resting: $resting, ')
          ..write('sample: $sample, ')
          ..write('restReason: $restReason, ')
          ..write('tngPart: $tngPart, ')
          ..write('tngSen: $tngSen, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StallsTable extends Stalls with TableInfo<$StallsTable, Stall> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StallsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nightMeta = const VerificationMeta('night');
  @override
  late final GeneratedColumn<String> night = GeneratedColumn<String>(
    'night',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placeIdMeta = const VerificationMeta(
    'placeId',
  );
  @override
  late final GeneratedColumn<int> placeId = GeneratedColumn<int>(
    'place_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES places (id)',
    ),
  );
  static const VerificationMeta _runByMeta = const VerificationMeta('runBy');
  @override
  late final GeneratedColumn<String> runBy = GeneratedColumn<String>(
    'run_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _floatStartSenMeta = const VerificationMeta(
    'floatStartSen',
  );
  @override
  late final GeneratedColumn<int> floatStartSen = GeneratedColumn<int>(
    'float_start_sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _floatEndSenMeta = const VerificationMeta(
    'floatEndSen',
  );
  @override
  late final GeneratedColumn<int> floatEndSen = GeneratedColumn<int>(
    'float_end_sen',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _soldMeta = const VerificationMeta('sold');
  @override
  late final GeneratedColumn<int> sold = GeneratedColumn<int>(
    'sold',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _feeSenMeta = const VerificationMeta('feeSen');
  @override
  late final GeneratedColumn<int> feeSen = GeneratedColumn<int>(
    'fee_sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cashForSuppliesSenMeta =
      const VerificationMeta('cashForSuppliesSen');
  @override
  late final GeneratedColumn<int> cashForSuppliesSen = GeneratedColumn<int>(
    'cash_for_supplies_sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cashTakenSenMeta = const VerificationMeta(
    'cashTakenSen',
  );
  @override
  late final GeneratedColumn<int> cashTakenSen = GeneratedColumn<int>(
    'cash_taken_sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _goodsCostSenMeta = const VerificationMeta(
    'goodsCostSen',
  );
  @override
  late final GeneratedColumn<int> goodsCostSen = GeneratedColumn<int>(
    'goods_cost_sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _feeFromBoxMeta = const VerificationMeta(
    'feeFromBox',
  );
  @override
  late final GeneratedColumn<bool> feeFromBox = GeneratedColumn<bool>(
    'fee_from_box',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fee_from_box" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packedAtMeta = const VerificationMeta(
    'packedAt',
  );
  @override
  late final GeneratedColumn<DateTime> packedAt = GeneratedColumn<DateTime>(
    'packed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sampleMeta = const VerificationMeta('sample');
  @override
  late final GeneratedColumn<bool> sample = GeneratedColumn<bool>(
    'sample',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sample" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    night,
    placeId,
    runBy,
    floatStartSen,
    floatEndSen,
    sold,
    feeSen,
    cashForSuppliesSen,
    cashTakenSen,
    goodsCostSen,
    feeFromBox,
    startedAt,
    packedAt,
    sample,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stalls';
  @override
  VerificationContext validateIntegrity(
    Insertable<Stall> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('night')) {
      context.handle(
        _nightMeta,
        night.isAcceptableOrUnknown(data['night']!, _nightMeta),
      );
    } else if (isInserting) {
      context.missing(_nightMeta);
    }
    if (data.containsKey('place_id')) {
      context.handle(
        _placeIdMeta,
        placeId.isAcceptableOrUnknown(data['place_id']!, _placeIdMeta),
      );
    }
    if (data.containsKey('run_by')) {
      context.handle(
        _runByMeta,
        runBy.isAcceptableOrUnknown(data['run_by']!, _runByMeta),
      );
    }
    if (data.containsKey('float_start_sen')) {
      context.handle(
        _floatStartSenMeta,
        floatStartSen.isAcceptableOrUnknown(
          data['float_start_sen']!,
          _floatStartSenMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_floatStartSenMeta);
    }
    if (data.containsKey('float_end_sen')) {
      context.handle(
        _floatEndSenMeta,
        floatEndSen.isAcceptableOrUnknown(
          data['float_end_sen']!,
          _floatEndSenMeta,
        ),
      );
    }
    if (data.containsKey('sold')) {
      context.handle(
        _soldMeta,
        sold.isAcceptableOrUnknown(data['sold']!, _soldMeta),
      );
    }
    if (data.containsKey('fee_sen')) {
      context.handle(
        _feeSenMeta,
        feeSen.isAcceptableOrUnknown(data['fee_sen']!, _feeSenMeta),
      );
    }
    if (data.containsKey('cash_for_supplies_sen')) {
      context.handle(
        _cashForSuppliesSenMeta,
        cashForSuppliesSen.isAcceptableOrUnknown(
          data['cash_for_supplies_sen']!,
          _cashForSuppliesSenMeta,
        ),
      );
    }
    if (data.containsKey('cash_taken_sen')) {
      context.handle(
        _cashTakenSenMeta,
        cashTakenSen.isAcceptableOrUnknown(
          data['cash_taken_sen']!,
          _cashTakenSenMeta,
        ),
      );
    }
    if (data.containsKey('goods_cost_sen')) {
      context.handle(
        _goodsCostSenMeta,
        goodsCostSen.isAcceptableOrUnknown(
          data['goods_cost_sen']!,
          _goodsCostSenMeta,
        ),
      );
    }
    if (data.containsKey('fee_from_box')) {
      context.handle(
        _feeFromBoxMeta,
        feeFromBox.isAcceptableOrUnknown(
          data['fee_from_box']!,
          _feeFromBoxMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('packed_at')) {
      context.handle(
        _packedAtMeta,
        packedAt.isAcceptableOrUnknown(data['packed_at']!, _packedAtMeta),
      );
    }
    if (data.containsKey('sample')) {
      context.handle(
        _sampleMeta,
        sample.isAcceptableOrUnknown(data['sample']!, _sampleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Stall map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Stall(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      night: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}night'],
      )!,
      placeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}place_id'],
      ),
      runBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}run_by'],
      )!,
      floatStartSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}float_start_sen'],
      )!,
      floatEndSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}float_end_sen'],
      ),
      sold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sold'],
      )!,
      feeSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fee_sen'],
      )!,
      cashForSuppliesSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cash_for_supplies_sen'],
      )!,
      cashTakenSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cash_taken_sen'],
      )!,
      goodsCostSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goods_cost_sen'],
      )!,
      feeFromBox: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fee_from_box'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      packedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}packed_at'],
      ),
      sample: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sample'],
      )!,
    );
  }

  @override
  $StallsTable createAlias(String alias) {
    return $StallsTable(attachedDatabase, alias);
  }
}

class Stall extends DataClass implements Insertable<Stall> {
  final int id;
  final String night;
  final int? placeId;
  final String runBy;
  final int floatStartSen;

  /// Null until packed up. A stall stays on Tonight until this is set,
  /// even past midnight.
  final int? floatEndSen;
  final int sold;
  final int feeSen;
  final int cashForSuppliesSen;
  final int cashTakenSen;

  /// What tonight's goods cost, paid from outside the box: chicken, rice,
  /// the goods sold (v12).
  final int goodsCostSen;

  /// The stall fee was paid out of the cash box, so that cash is missing from
  /// the box at the end (v12). Older nights stay as they were: false.
  final bool feeFromBox;
  final DateTime startedAt;
  final DateTime? packedAt;
  final bool sample;
  const Stall({
    required this.id,
    required this.night,
    this.placeId,
    required this.runBy,
    required this.floatStartSen,
    this.floatEndSen,
    required this.sold,
    required this.feeSen,
    required this.cashForSuppliesSen,
    required this.cashTakenSen,
    required this.goodsCostSen,
    required this.feeFromBox,
    required this.startedAt,
    this.packedAt,
    required this.sample,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['night'] = Variable<String>(night);
    if (!nullToAbsent || placeId != null) {
      map['place_id'] = Variable<int>(placeId);
    }
    map['run_by'] = Variable<String>(runBy);
    map['float_start_sen'] = Variable<int>(floatStartSen);
    if (!nullToAbsent || floatEndSen != null) {
      map['float_end_sen'] = Variable<int>(floatEndSen);
    }
    map['sold'] = Variable<int>(sold);
    map['fee_sen'] = Variable<int>(feeSen);
    map['cash_for_supplies_sen'] = Variable<int>(cashForSuppliesSen);
    map['cash_taken_sen'] = Variable<int>(cashTakenSen);
    map['goods_cost_sen'] = Variable<int>(goodsCostSen);
    map['fee_from_box'] = Variable<bool>(feeFromBox);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || packedAt != null) {
      map['packed_at'] = Variable<DateTime>(packedAt);
    }
    map['sample'] = Variable<bool>(sample);
    return map;
  }

  StallsCompanion toCompanion(bool nullToAbsent) {
    return StallsCompanion(
      id: Value(id),
      night: Value(night),
      placeId: placeId == null && nullToAbsent
          ? const Value.absent()
          : Value(placeId),
      runBy: Value(runBy),
      floatStartSen: Value(floatStartSen),
      floatEndSen: floatEndSen == null && nullToAbsent
          ? const Value.absent()
          : Value(floatEndSen),
      sold: Value(sold),
      feeSen: Value(feeSen),
      cashForSuppliesSen: Value(cashForSuppliesSen),
      cashTakenSen: Value(cashTakenSen),
      goodsCostSen: Value(goodsCostSen),
      feeFromBox: Value(feeFromBox),
      startedAt: Value(startedAt),
      packedAt: packedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(packedAt),
      sample: Value(sample),
    );
  }

  factory Stall.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Stall(
      id: serializer.fromJson<int>(json['id']),
      night: serializer.fromJson<String>(json['night']),
      placeId: serializer.fromJson<int?>(json['placeId']),
      runBy: serializer.fromJson<String>(json['runBy']),
      floatStartSen: serializer.fromJson<int>(json['floatStartSen']),
      floatEndSen: serializer.fromJson<int?>(json['floatEndSen']),
      sold: serializer.fromJson<int>(json['sold']),
      feeSen: serializer.fromJson<int>(json['feeSen']),
      cashForSuppliesSen: serializer.fromJson<int>(json['cashForSuppliesSen']),
      cashTakenSen: serializer.fromJson<int>(json['cashTakenSen']),
      goodsCostSen: serializer.fromJson<int>(json['goodsCostSen']),
      feeFromBox: serializer.fromJson<bool>(json['feeFromBox']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      packedAt: serializer.fromJson<DateTime?>(json['packedAt']),
      sample: serializer.fromJson<bool>(json['sample']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'night': serializer.toJson<String>(night),
      'placeId': serializer.toJson<int?>(placeId),
      'runBy': serializer.toJson<String>(runBy),
      'floatStartSen': serializer.toJson<int>(floatStartSen),
      'floatEndSen': serializer.toJson<int?>(floatEndSen),
      'sold': serializer.toJson<int>(sold),
      'feeSen': serializer.toJson<int>(feeSen),
      'cashForSuppliesSen': serializer.toJson<int>(cashForSuppliesSen),
      'cashTakenSen': serializer.toJson<int>(cashTakenSen),
      'goodsCostSen': serializer.toJson<int>(goodsCostSen),
      'feeFromBox': serializer.toJson<bool>(feeFromBox),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'packedAt': serializer.toJson<DateTime?>(packedAt),
      'sample': serializer.toJson<bool>(sample),
    };
  }

  Stall copyWith({
    int? id,
    String? night,
    Value<int?> placeId = const Value.absent(),
    String? runBy,
    int? floatStartSen,
    Value<int?> floatEndSen = const Value.absent(),
    int? sold,
    int? feeSen,
    int? cashForSuppliesSen,
    int? cashTakenSen,
    int? goodsCostSen,
    bool? feeFromBox,
    DateTime? startedAt,
    Value<DateTime?> packedAt = const Value.absent(),
    bool? sample,
  }) => Stall(
    id: id ?? this.id,
    night: night ?? this.night,
    placeId: placeId.present ? placeId.value : this.placeId,
    runBy: runBy ?? this.runBy,
    floatStartSen: floatStartSen ?? this.floatStartSen,
    floatEndSen: floatEndSen.present ? floatEndSen.value : this.floatEndSen,
    sold: sold ?? this.sold,
    feeSen: feeSen ?? this.feeSen,
    cashForSuppliesSen: cashForSuppliesSen ?? this.cashForSuppliesSen,
    cashTakenSen: cashTakenSen ?? this.cashTakenSen,
    goodsCostSen: goodsCostSen ?? this.goodsCostSen,
    feeFromBox: feeFromBox ?? this.feeFromBox,
    startedAt: startedAt ?? this.startedAt,
    packedAt: packedAt.present ? packedAt.value : this.packedAt,
    sample: sample ?? this.sample,
  );
  Stall copyWithCompanion(StallsCompanion data) {
    return Stall(
      id: data.id.present ? data.id.value : this.id,
      night: data.night.present ? data.night.value : this.night,
      placeId: data.placeId.present ? data.placeId.value : this.placeId,
      runBy: data.runBy.present ? data.runBy.value : this.runBy,
      floatStartSen: data.floatStartSen.present
          ? data.floatStartSen.value
          : this.floatStartSen,
      floatEndSen: data.floatEndSen.present
          ? data.floatEndSen.value
          : this.floatEndSen,
      sold: data.sold.present ? data.sold.value : this.sold,
      feeSen: data.feeSen.present ? data.feeSen.value : this.feeSen,
      cashForSuppliesSen: data.cashForSuppliesSen.present
          ? data.cashForSuppliesSen.value
          : this.cashForSuppliesSen,
      cashTakenSen: data.cashTakenSen.present
          ? data.cashTakenSen.value
          : this.cashTakenSen,
      goodsCostSen: data.goodsCostSen.present
          ? data.goodsCostSen.value
          : this.goodsCostSen,
      feeFromBox: data.feeFromBox.present
          ? data.feeFromBox.value
          : this.feeFromBox,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      packedAt: data.packedAt.present ? data.packedAt.value : this.packedAt,
      sample: data.sample.present ? data.sample.value : this.sample,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Stall(')
          ..write('id: $id, ')
          ..write('night: $night, ')
          ..write('placeId: $placeId, ')
          ..write('runBy: $runBy, ')
          ..write('floatStartSen: $floatStartSen, ')
          ..write('floatEndSen: $floatEndSen, ')
          ..write('sold: $sold, ')
          ..write('feeSen: $feeSen, ')
          ..write('cashForSuppliesSen: $cashForSuppliesSen, ')
          ..write('cashTakenSen: $cashTakenSen, ')
          ..write('goodsCostSen: $goodsCostSen, ')
          ..write('feeFromBox: $feeFromBox, ')
          ..write('startedAt: $startedAt, ')
          ..write('packedAt: $packedAt, ')
          ..write('sample: $sample')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    night,
    placeId,
    runBy,
    floatStartSen,
    floatEndSen,
    sold,
    feeSen,
    cashForSuppliesSen,
    cashTakenSen,
    goodsCostSen,
    feeFromBox,
    startedAt,
    packedAt,
    sample,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Stall &&
          other.id == this.id &&
          other.night == this.night &&
          other.placeId == this.placeId &&
          other.runBy == this.runBy &&
          other.floatStartSen == this.floatStartSen &&
          other.floatEndSen == this.floatEndSen &&
          other.sold == this.sold &&
          other.feeSen == this.feeSen &&
          other.cashForSuppliesSen == this.cashForSuppliesSen &&
          other.cashTakenSen == this.cashTakenSen &&
          other.goodsCostSen == this.goodsCostSen &&
          other.feeFromBox == this.feeFromBox &&
          other.startedAt == this.startedAt &&
          other.packedAt == this.packedAt &&
          other.sample == this.sample);
}

class StallsCompanion extends UpdateCompanion<Stall> {
  final Value<int> id;
  final Value<String> night;
  final Value<int?> placeId;
  final Value<String> runBy;
  final Value<int> floatStartSen;
  final Value<int?> floatEndSen;
  final Value<int> sold;
  final Value<int> feeSen;
  final Value<int> cashForSuppliesSen;
  final Value<int> cashTakenSen;
  final Value<int> goodsCostSen;
  final Value<bool> feeFromBox;
  final Value<DateTime> startedAt;
  final Value<DateTime?> packedAt;
  final Value<bool> sample;
  const StallsCompanion({
    this.id = const Value.absent(),
    this.night = const Value.absent(),
    this.placeId = const Value.absent(),
    this.runBy = const Value.absent(),
    this.floatStartSen = const Value.absent(),
    this.floatEndSen = const Value.absent(),
    this.sold = const Value.absent(),
    this.feeSen = const Value.absent(),
    this.cashForSuppliesSen = const Value.absent(),
    this.cashTakenSen = const Value.absent(),
    this.goodsCostSen = const Value.absent(),
    this.feeFromBox = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.packedAt = const Value.absent(),
    this.sample = const Value.absent(),
  });
  StallsCompanion.insert({
    this.id = const Value.absent(),
    required String night,
    this.placeId = const Value.absent(),
    this.runBy = const Value.absent(),
    required int floatStartSen,
    this.floatEndSen = const Value.absent(),
    this.sold = const Value.absent(),
    this.feeSen = const Value.absent(),
    this.cashForSuppliesSen = const Value.absent(),
    this.cashTakenSen = const Value.absent(),
    this.goodsCostSen = const Value.absent(),
    this.feeFromBox = const Value.absent(),
    required DateTime startedAt,
    this.packedAt = const Value.absent(),
    this.sample = const Value.absent(),
  }) : night = Value(night),
       floatStartSen = Value(floatStartSen),
       startedAt = Value(startedAt);
  static Insertable<Stall> custom({
    Expression<int>? id,
    Expression<String>? night,
    Expression<int>? placeId,
    Expression<String>? runBy,
    Expression<int>? floatStartSen,
    Expression<int>? floatEndSen,
    Expression<int>? sold,
    Expression<int>? feeSen,
    Expression<int>? cashForSuppliesSen,
    Expression<int>? cashTakenSen,
    Expression<int>? goodsCostSen,
    Expression<bool>? feeFromBox,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? packedAt,
    Expression<bool>? sample,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (night != null) 'night': night,
      if (placeId != null) 'place_id': placeId,
      if (runBy != null) 'run_by': runBy,
      if (floatStartSen != null) 'float_start_sen': floatStartSen,
      if (floatEndSen != null) 'float_end_sen': floatEndSen,
      if (sold != null) 'sold': sold,
      if (feeSen != null) 'fee_sen': feeSen,
      if (cashForSuppliesSen != null)
        'cash_for_supplies_sen': cashForSuppliesSen,
      if (cashTakenSen != null) 'cash_taken_sen': cashTakenSen,
      if (goodsCostSen != null) 'goods_cost_sen': goodsCostSen,
      if (feeFromBox != null) 'fee_from_box': feeFromBox,
      if (startedAt != null) 'started_at': startedAt,
      if (packedAt != null) 'packed_at': packedAt,
      if (sample != null) 'sample': sample,
    });
  }

  StallsCompanion copyWith({
    Value<int>? id,
    Value<String>? night,
    Value<int?>? placeId,
    Value<String>? runBy,
    Value<int>? floatStartSen,
    Value<int?>? floatEndSen,
    Value<int>? sold,
    Value<int>? feeSen,
    Value<int>? cashForSuppliesSen,
    Value<int>? cashTakenSen,
    Value<int>? goodsCostSen,
    Value<bool>? feeFromBox,
    Value<DateTime>? startedAt,
    Value<DateTime?>? packedAt,
    Value<bool>? sample,
  }) {
    return StallsCompanion(
      id: id ?? this.id,
      night: night ?? this.night,
      placeId: placeId ?? this.placeId,
      runBy: runBy ?? this.runBy,
      floatStartSen: floatStartSen ?? this.floatStartSen,
      floatEndSen: floatEndSen ?? this.floatEndSen,
      sold: sold ?? this.sold,
      feeSen: feeSen ?? this.feeSen,
      cashForSuppliesSen: cashForSuppliesSen ?? this.cashForSuppliesSen,
      cashTakenSen: cashTakenSen ?? this.cashTakenSen,
      goodsCostSen: goodsCostSen ?? this.goodsCostSen,
      feeFromBox: feeFromBox ?? this.feeFromBox,
      startedAt: startedAt ?? this.startedAt,
      packedAt: packedAt ?? this.packedAt,
      sample: sample ?? this.sample,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (night.present) {
      map['night'] = Variable<String>(night.value);
    }
    if (placeId.present) {
      map['place_id'] = Variable<int>(placeId.value);
    }
    if (runBy.present) {
      map['run_by'] = Variable<String>(runBy.value);
    }
    if (floatStartSen.present) {
      map['float_start_sen'] = Variable<int>(floatStartSen.value);
    }
    if (floatEndSen.present) {
      map['float_end_sen'] = Variable<int>(floatEndSen.value);
    }
    if (sold.present) {
      map['sold'] = Variable<int>(sold.value);
    }
    if (feeSen.present) {
      map['fee_sen'] = Variable<int>(feeSen.value);
    }
    if (cashForSuppliesSen.present) {
      map['cash_for_supplies_sen'] = Variable<int>(cashForSuppliesSen.value);
    }
    if (cashTakenSen.present) {
      map['cash_taken_sen'] = Variable<int>(cashTakenSen.value);
    }
    if (goodsCostSen.present) {
      map['goods_cost_sen'] = Variable<int>(goodsCostSen.value);
    }
    if (feeFromBox.present) {
      map['fee_from_box'] = Variable<bool>(feeFromBox.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (packedAt.present) {
      map['packed_at'] = Variable<DateTime>(packedAt.value);
    }
    if (sample.present) {
      map['sample'] = Variable<bool>(sample.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StallsCompanion(')
          ..write('id: $id, ')
          ..write('night: $night, ')
          ..write('placeId: $placeId, ')
          ..write('runBy: $runBy, ')
          ..write('floatStartSen: $floatStartSen, ')
          ..write('floatEndSen: $floatEndSen, ')
          ..write('sold: $sold, ')
          ..write('feeSen: $feeSen, ')
          ..write('cashForSuppliesSen: $cashForSuppliesSen, ')
          ..write('cashTakenSen: $cashTakenSen, ')
          ..write('goodsCostSen: $goodsCostSen, ')
          ..write('feeFromBox: $feeFromBox, ')
          ..write('startedAt: $startedAt, ')
          ..write('packedAt: $packedAt, ')
          ..write('sample: $sample')
          ..write(')'))
        .toString();
  }
}

class $QrPaymentsTable extends QrPayments
    with TableInfo<$QrPaymentsTable, QrPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QrPaymentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nightMeta = const VerificationMeta('night');
  @override
  late final GeneratedColumn<String> night = GeneratedColumn<String>(
    'night',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _senMeta = const VerificationMeta('sen');
  @override
  late final GeneratedColumn<int> sen = GeneratedColumn<int>(
    'sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moneyInMeta = const VerificationMeta(
    'moneyIn',
  );
  @override
  late final GeneratedColumn<bool> moneyIn = GeneratedColumn<bool>(
    'money_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("money_in" IN (0, 1))',
    ),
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
  static const VerificationMeta _guessMeta = const VerificationMeta('guess');
  @override
  late final GeneratedColumn<String> guess = GeneratedColumn<String>(
    'guess',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unsure'),
  );
  static const VerificationMeta _guessReasonMeta = const VerificationMeta(
    'guessReason',
  );
  @override
  late final GeneratedColumn<String> guessReason = GeneratedColumn<String>(
    'guess_reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _decisionMeta = const VerificationMeta(
    'decision',
  );
  @override
  late final GeneratedColumn<String> decision = GeneratedColumn<String>(
    'decision',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sampleMeta = const VerificationMeta('sample');
  @override
  late final GeneratedColumn<bool> sample = GeneratedColumn<bool>(
    'sample',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sample" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _txIdMeta = const VerificationMeta('txId');
  @override
  late final GeneratedColumn<int> txId = GeneratedColumn<int>(
    'tx_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasTimeMeta = const VerificationMeta(
    'hasTime',
  );
  @override
  late final GeneratedColumn<bool> hasTime = GeneratedColumn<bool>(
    'has_time',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_time" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    night,
    description,
    sen,
    moneyIn,
    source,
    guess,
    guessReason,
    decision,
    sample,
    txId,
    hasTime,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'qr_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<QrPayment> instance, {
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
    if (data.containsKey('night')) {
      context.handle(
        _nightMeta,
        night.isAcceptableOrUnknown(data['night']!, _nightMeta),
      );
    } else if (isInserting) {
      context.missing(_nightMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('sen')) {
      context.handle(
        _senMeta,
        sen.isAcceptableOrUnknown(data['sen']!, _senMeta),
      );
    } else if (isInserting) {
      context.missing(_senMeta);
    }
    if (data.containsKey('money_in')) {
      context.handle(
        _moneyInMeta,
        moneyIn.isAcceptableOrUnknown(data['money_in']!, _moneyInMeta),
      );
    } else if (isInserting) {
      context.missing(_moneyInMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('guess')) {
      context.handle(
        _guessMeta,
        guess.isAcceptableOrUnknown(data['guess']!, _guessMeta),
      );
    }
    if (data.containsKey('guess_reason')) {
      context.handle(
        _guessReasonMeta,
        guessReason.isAcceptableOrUnknown(
          data['guess_reason']!,
          _guessReasonMeta,
        ),
      );
    }
    if (data.containsKey('decision')) {
      context.handle(
        _decisionMeta,
        decision.isAcceptableOrUnknown(data['decision']!, _decisionMeta),
      );
    }
    if (data.containsKey('sample')) {
      context.handle(
        _sampleMeta,
        sample.isAcceptableOrUnknown(data['sample']!, _sampleMeta),
      );
    }
    if (data.containsKey('tx_id')) {
      context.handle(
        _txIdMeta,
        txId.isAcceptableOrUnknown(data['tx_id']!, _txIdMeta),
      );
    }
    if (data.containsKey('has_time')) {
      context.handle(
        _hasTimeMeta,
        hasTime.isAcceptableOrUnknown(data['has_time']!, _hasTimeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QrPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QrPayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      night: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}night'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      sen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sen'],
      )!,
      moneyIn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}money_in'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      guess: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guess'],
      )!,
      guessReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guess_reason'],
      )!,
      decision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decision'],
      ),
      sample: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sample'],
      )!,
      txId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tx_id'],
      ),
      hasTime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_time'],
      )!,
    );
  }

  @override
  $QrPaymentsTable createAlias(String alias) {
    return $QrPaymentsTable(attachedDatabase, alias);
  }
}

class QrPayment extends DataClass implements Insertable<QrPayment> {
  final int id;
  final DateTime at;

  /// The night it belongs to: before 4am counts toward the night before.
  final String night;
  final String description;
  final int sen;
  final bool moneyIn;

  /// screenshot, statement, hand, sample, or total: the one QR total typed
  /// at pack up (see NightQr)
  final String source;

  /// business, personal, unsure
  final String guess;
  final String guessReason;

  /// The seller's own call: business, personal, or null = not decided.
  final String? decision;
  final bool sample;

  /// The statement row this payment also appears as, if any (v6). Business
  /// payments are left out of Money's totals through this link.
  final int? txId;

  /// False when only the date is known, as in most statements (v6).
  final bool hasTime;
  const QrPayment({
    required this.id,
    required this.at,
    required this.night,
    required this.description,
    required this.sen,
    required this.moneyIn,
    required this.source,
    required this.guess,
    required this.guessReason,
    this.decision,
    required this.sample,
    this.txId,
    required this.hasTime,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<DateTime>(at);
    map['night'] = Variable<String>(night);
    map['description'] = Variable<String>(description);
    map['sen'] = Variable<int>(sen);
    map['money_in'] = Variable<bool>(moneyIn);
    map['source'] = Variable<String>(source);
    map['guess'] = Variable<String>(guess);
    map['guess_reason'] = Variable<String>(guessReason);
    if (!nullToAbsent || decision != null) {
      map['decision'] = Variable<String>(decision);
    }
    map['sample'] = Variable<bool>(sample);
    if (!nullToAbsent || txId != null) {
      map['tx_id'] = Variable<int>(txId);
    }
    map['has_time'] = Variable<bool>(hasTime);
    return map;
  }

  QrPaymentsCompanion toCompanion(bool nullToAbsent) {
    return QrPaymentsCompanion(
      id: Value(id),
      at: Value(at),
      night: Value(night),
      description: Value(description),
      sen: Value(sen),
      moneyIn: Value(moneyIn),
      source: Value(source),
      guess: Value(guess),
      guessReason: Value(guessReason),
      decision: decision == null && nullToAbsent
          ? const Value.absent()
          : Value(decision),
      sample: Value(sample),
      txId: txId == null && nullToAbsent ? const Value.absent() : Value(txId),
      hasTime: Value(hasTime),
    );
  }

  factory QrPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QrPayment(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      night: serializer.fromJson<String>(json['night']),
      description: serializer.fromJson<String>(json['description']),
      sen: serializer.fromJson<int>(json['sen']),
      moneyIn: serializer.fromJson<bool>(json['moneyIn']),
      source: serializer.fromJson<String>(json['source']),
      guess: serializer.fromJson<String>(json['guess']),
      guessReason: serializer.fromJson<String>(json['guessReason']),
      decision: serializer.fromJson<String?>(json['decision']),
      sample: serializer.fromJson<bool>(json['sample']),
      txId: serializer.fromJson<int?>(json['txId']),
      hasTime: serializer.fromJson<bool>(json['hasTime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<DateTime>(at),
      'night': serializer.toJson<String>(night),
      'description': serializer.toJson<String>(description),
      'sen': serializer.toJson<int>(sen),
      'moneyIn': serializer.toJson<bool>(moneyIn),
      'source': serializer.toJson<String>(source),
      'guess': serializer.toJson<String>(guess),
      'guessReason': serializer.toJson<String>(guessReason),
      'decision': serializer.toJson<String?>(decision),
      'sample': serializer.toJson<bool>(sample),
      'txId': serializer.toJson<int?>(txId),
      'hasTime': serializer.toJson<bool>(hasTime),
    };
  }

  QrPayment copyWith({
    int? id,
    DateTime? at,
    String? night,
    String? description,
    int? sen,
    bool? moneyIn,
    String? source,
    String? guess,
    String? guessReason,
    Value<String?> decision = const Value.absent(),
    bool? sample,
    Value<int?> txId = const Value.absent(),
    bool? hasTime,
  }) => QrPayment(
    id: id ?? this.id,
    at: at ?? this.at,
    night: night ?? this.night,
    description: description ?? this.description,
    sen: sen ?? this.sen,
    moneyIn: moneyIn ?? this.moneyIn,
    source: source ?? this.source,
    guess: guess ?? this.guess,
    guessReason: guessReason ?? this.guessReason,
    decision: decision.present ? decision.value : this.decision,
    sample: sample ?? this.sample,
    txId: txId.present ? txId.value : this.txId,
    hasTime: hasTime ?? this.hasTime,
  );
  QrPayment copyWithCompanion(QrPaymentsCompanion data) {
    return QrPayment(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      night: data.night.present ? data.night.value : this.night,
      description: data.description.present
          ? data.description.value
          : this.description,
      sen: data.sen.present ? data.sen.value : this.sen,
      moneyIn: data.moneyIn.present ? data.moneyIn.value : this.moneyIn,
      source: data.source.present ? data.source.value : this.source,
      guess: data.guess.present ? data.guess.value : this.guess,
      guessReason: data.guessReason.present
          ? data.guessReason.value
          : this.guessReason,
      decision: data.decision.present ? data.decision.value : this.decision,
      sample: data.sample.present ? data.sample.value : this.sample,
      txId: data.txId.present ? data.txId.value : this.txId,
      hasTime: data.hasTime.present ? data.hasTime.value : this.hasTime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QrPayment(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('night: $night, ')
          ..write('description: $description, ')
          ..write('sen: $sen, ')
          ..write('moneyIn: $moneyIn, ')
          ..write('source: $source, ')
          ..write('guess: $guess, ')
          ..write('guessReason: $guessReason, ')
          ..write('decision: $decision, ')
          ..write('sample: $sample, ')
          ..write('txId: $txId, ')
          ..write('hasTime: $hasTime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    at,
    night,
    description,
    sen,
    moneyIn,
    source,
    guess,
    guessReason,
    decision,
    sample,
    txId,
    hasTime,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QrPayment &&
          other.id == this.id &&
          other.at == this.at &&
          other.night == this.night &&
          other.description == this.description &&
          other.sen == this.sen &&
          other.moneyIn == this.moneyIn &&
          other.source == this.source &&
          other.guess == this.guess &&
          other.guessReason == this.guessReason &&
          other.decision == this.decision &&
          other.sample == this.sample &&
          other.txId == this.txId &&
          other.hasTime == this.hasTime);
}

class QrPaymentsCompanion extends UpdateCompanion<QrPayment> {
  final Value<int> id;
  final Value<DateTime> at;
  final Value<String> night;
  final Value<String> description;
  final Value<int> sen;
  final Value<bool> moneyIn;
  final Value<String> source;
  final Value<String> guess;
  final Value<String> guessReason;
  final Value<String?> decision;
  final Value<bool> sample;
  final Value<int?> txId;
  final Value<bool> hasTime;
  const QrPaymentsCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.night = const Value.absent(),
    this.description = const Value.absent(),
    this.sen = const Value.absent(),
    this.moneyIn = const Value.absent(),
    this.source = const Value.absent(),
    this.guess = const Value.absent(),
    this.guessReason = const Value.absent(),
    this.decision = const Value.absent(),
    this.sample = const Value.absent(),
    this.txId = const Value.absent(),
    this.hasTime = const Value.absent(),
  });
  QrPaymentsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime at,
    required String night,
    this.description = const Value.absent(),
    required int sen,
    required bool moneyIn,
    required String source,
    this.guess = const Value.absent(),
    this.guessReason = const Value.absent(),
    this.decision = const Value.absent(),
    this.sample = const Value.absent(),
    this.txId = const Value.absent(),
    this.hasTime = const Value.absent(),
  }) : at = Value(at),
       night = Value(night),
       sen = Value(sen),
       moneyIn = Value(moneyIn),
       source = Value(source);
  static Insertable<QrPayment> custom({
    Expression<int>? id,
    Expression<DateTime>? at,
    Expression<String>? night,
    Expression<String>? description,
    Expression<int>? sen,
    Expression<bool>? moneyIn,
    Expression<String>? source,
    Expression<String>? guess,
    Expression<String>? guessReason,
    Expression<String>? decision,
    Expression<bool>? sample,
    Expression<int>? txId,
    Expression<bool>? hasTime,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (night != null) 'night': night,
      if (description != null) 'description': description,
      if (sen != null) 'sen': sen,
      if (moneyIn != null) 'money_in': moneyIn,
      if (source != null) 'source': source,
      if (guess != null) 'guess': guess,
      if (guessReason != null) 'guess_reason': guessReason,
      if (decision != null) 'decision': decision,
      if (sample != null) 'sample': sample,
      if (txId != null) 'tx_id': txId,
      if (hasTime != null) 'has_time': hasTime,
    });
  }

  QrPaymentsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? at,
    Value<String>? night,
    Value<String>? description,
    Value<int>? sen,
    Value<bool>? moneyIn,
    Value<String>? source,
    Value<String>? guess,
    Value<String>? guessReason,
    Value<String?>? decision,
    Value<bool>? sample,
    Value<int?>? txId,
    Value<bool>? hasTime,
  }) {
    return QrPaymentsCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      night: night ?? this.night,
      description: description ?? this.description,
      sen: sen ?? this.sen,
      moneyIn: moneyIn ?? this.moneyIn,
      source: source ?? this.source,
      guess: guess ?? this.guess,
      guessReason: guessReason ?? this.guessReason,
      decision: decision ?? this.decision,
      sample: sample ?? this.sample,
      txId: txId ?? this.txId,
      hasTime: hasTime ?? this.hasTime,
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
    if (night.present) {
      map['night'] = Variable<String>(night.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (sen.present) {
      map['sen'] = Variable<int>(sen.value);
    }
    if (moneyIn.present) {
      map['money_in'] = Variable<bool>(moneyIn.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (guess.present) {
      map['guess'] = Variable<String>(guess.value);
    }
    if (guessReason.present) {
      map['guess_reason'] = Variable<String>(guessReason.value);
    }
    if (decision.present) {
      map['decision'] = Variable<String>(decision.value);
    }
    if (sample.present) {
      map['sample'] = Variable<bool>(sample.value);
    }
    if (txId.present) {
      map['tx_id'] = Variable<int>(txId.value);
    }
    if (hasTime.present) {
      map['has_time'] = Variable<bool>(hasTime.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QrPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('night: $night, ')
          ..write('description: $description, ')
          ..write('sen: $sen, ')
          ..write('moneyIn: $moneyIn, ')
          ..write('source: $source, ')
          ..write('guess: $guess, ')
          ..write('guessReason: $guessReason, ')
          ..write('decision: $decision, ')
          ..write('sample: $sample, ')
          ..write('txId: $txId, ')
          ..write('hasTime: $hasTime')
          ..write(')'))
        .toString();
  }
}

class $StockBuysTable extends StockBuys
    with TableInfo<$StockBuysTable, StockRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockBuysTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _boughtMeta = const VerificationMeta('bought');
  @override
  late final GeneratedColumn<String> bought = GeneratedColumn<String>(
    'bought',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costSenMeta = const VerificationMeta(
    'costSen',
  );
  @override
  late final GeneratedColumn<int> costSen = GeneratedColumn<int>(
    'cost_sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nightsMeta = const VerificationMeta('nights');
  @override
  late final GeneratedColumn<int> nights = GeneratedColumn<int>(
    'nights',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sampleMeta = const VerificationMeta('sample');
  @override
  late final GeneratedColumn<bool> sample = GeneratedColumn<bool>(
    'sample',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sample" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    bought,
    costSen,
    nights,
    sample,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_buys';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockRow> instance, {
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
    if (data.containsKey('bought')) {
      context.handle(
        _boughtMeta,
        bought.isAcceptableOrUnknown(data['bought']!, _boughtMeta),
      );
    } else if (isInserting) {
      context.missing(_boughtMeta);
    }
    if (data.containsKey('cost_sen')) {
      context.handle(
        _costSenMeta,
        costSen.isAcceptableOrUnknown(data['cost_sen']!, _costSenMeta),
      );
    } else if (isInserting) {
      context.missing(_costSenMeta);
    }
    if (data.containsKey('nights')) {
      context.handle(
        _nightsMeta,
        nights.isAcceptableOrUnknown(data['nights']!, _nightsMeta),
      );
    } else if (isInserting) {
      context.missing(_nightsMeta);
    }
    if (data.containsKey('sample')) {
      context.handle(
        _sampleMeta,
        sample.isAcceptableOrUnknown(data['sample']!, _sampleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      bought: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bought'],
      )!,
      costSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_sen'],
      )!,
      nights: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nights'],
      )!,
      sample: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sample'],
      )!,
    );
  }

  @override
  $StockBuysTable createAlias(String alias) {
    return $StockBuysTable(attachedDatabase, alias);
  }
}

class StockRow extends DataClass implements Insertable<StockRow> {
  final int id;
  final String name;

  /// The day bought; charged from the first selling night on or after it.
  final String bought;
  final int costSen;
  final int nights;
  final bool sample;
  const StockRow({
    required this.id,
    required this.name,
    required this.bought,
    required this.costSen,
    required this.nights,
    required this.sample,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['bought'] = Variable<String>(bought);
    map['cost_sen'] = Variable<int>(costSen);
    map['nights'] = Variable<int>(nights);
    map['sample'] = Variable<bool>(sample);
    return map;
  }

  StockBuysCompanion toCompanion(bool nullToAbsent) {
    return StockBuysCompanion(
      id: Value(id),
      name: Value(name),
      bought: Value(bought),
      costSen: Value(costSen),
      nights: Value(nights),
      sample: Value(sample),
    );
  }

  factory StockRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      bought: serializer.fromJson<String>(json['bought']),
      costSen: serializer.fromJson<int>(json['costSen']),
      nights: serializer.fromJson<int>(json['nights']),
      sample: serializer.fromJson<bool>(json['sample']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'bought': serializer.toJson<String>(bought),
      'costSen': serializer.toJson<int>(costSen),
      'nights': serializer.toJson<int>(nights),
      'sample': serializer.toJson<bool>(sample),
    };
  }

  StockRow copyWith({
    int? id,
    String? name,
    String? bought,
    int? costSen,
    int? nights,
    bool? sample,
  }) => StockRow(
    id: id ?? this.id,
    name: name ?? this.name,
    bought: bought ?? this.bought,
    costSen: costSen ?? this.costSen,
    nights: nights ?? this.nights,
    sample: sample ?? this.sample,
  );
  StockRow copyWithCompanion(StockBuysCompanion data) {
    return StockRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      bought: data.bought.present ? data.bought.value : this.bought,
      costSen: data.costSen.present ? data.costSen.value : this.costSen,
      nights: data.nights.present ? data.nights.value : this.nights,
      sample: data.sample.present ? data.sample.value : this.sample,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bought: $bought, ')
          ..write('costSen: $costSen, ')
          ..write('nights: $nights, ')
          ..write('sample: $sample')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, bought, costSen, nights, sample);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.bought == this.bought &&
          other.costSen == this.costSen &&
          other.nights == this.nights &&
          other.sample == this.sample);
}

class StockBuysCompanion extends UpdateCompanion<StockRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> bought;
  final Value<int> costSen;
  final Value<int> nights;
  final Value<bool> sample;
  const StockBuysCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.bought = const Value.absent(),
    this.costSen = const Value.absent(),
    this.nights = const Value.absent(),
    this.sample = const Value.absent(),
  });
  StockBuysCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String bought,
    required int costSen,
    required int nights,
    this.sample = const Value.absent(),
  }) : name = Value(name),
       bought = Value(bought),
       costSen = Value(costSen),
       nights = Value(nights);
  static Insertable<StockRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? bought,
    Expression<int>? costSen,
    Expression<int>? nights,
    Expression<bool>? sample,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (bought != null) 'bought': bought,
      if (costSen != null) 'cost_sen': costSen,
      if (nights != null) 'nights': nights,
      if (sample != null) 'sample': sample,
    });
  }

  StockBuysCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? bought,
    Value<int>? costSen,
    Value<int>? nights,
    Value<bool>? sample,
  }) {
    return StockBuysCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      bought: bought ?? this.bought,
      costSen: costSen ?? this.costSen,
      nights: nights ?? this.nights,
      sample: sample ?? this.sample,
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
    if (bought.present) {
      map['bought'] = Variable<String>(bought.value);
    }
    if (costSen.present) {
      map['cost_sen'] = Variable<int>(costSen.value);
    }
    if (nights.present) {
      map['nights'] = Variable<int>(nights.value);
    }
    if (sample.present) {
      map['sample'] = Variable<bool>(sample.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockBuysCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bought: $bought, ')
          ..write('costSen: $costSen, ')
          ..write('nights: $nights, ')
          ..write('sample: $sample')
          ..write(')'))
        .toString();
  }
}

class $BillsTable extends Bills with TableInfo<$BillsTable, BillRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foodSenMeta = const VerificationMeta(
    'foodSen',
  );
  @override
  late final GeneratedColumn<int> foodSen = GeneratedColumn<int>(
    'food_sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serviceSenMeta = const VerificationMeta(
    'serviceSen',
  );
  @override
  late final GeneratedColumn<int> serviceSen = GeneratedColumn<int>(
    'service_sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sstSenMeta = const VerificationMeta('sstSen');
  @override
  late final GeneratedColumn<int> sstSen = GeneratedColumn<int>(
    'sst_sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _receiptTotalSenMeta = const VerificationMeta(
    'receiptTotalSen',
  );
  @override
  late final GeneratedColumn<int> receiptTotalSen = GeneratedColumn<int>(
    'receipt_total_sen',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    date,
    foodSen,
    serviceSen,
    sstSen,
    receiptTotalSen,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bills';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillRow> instance, {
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
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('food_sen')) {
      context.handle(
        _foodSenMeta,
        foodSen.isAcceptableOrUnknown(data['food_sen']!, _foodSenMeta),
      );
    } else if (isInserting) {
      context.missing(_foodSenMeta);
    }
    if (data.containsKey('service_sen')) {
      context.handle(
        _serviceSenMeta,
        serviceSen.isAcceptableOrUnknown(data['service_sen']!, _serviceSenMeta),
      );
    }
    if (data.containsKey('sst_sen')) {
      context.handle(
        _sstSenMeta,
        sstSen.isAcceptableOrUnknown(data['sst_sen']!, _sstSenMeta),
      );
    }
    if (data.containsKey('receipt_total_sen')) {
      context.handle(
        _receiptTotalSenMeta,
        receiptTotalSen.isAcceptableOrUnknown(
          data['receipt_total_sen']!,
          _receiptTotalSenMeta,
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BillRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      foodSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_sen'],
      )!,
      serviceSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}service_sen'],
      )!,
      sstSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sst_sen'],
      )!,
      receiptTotalSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receipt_total_sen'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BillsTable createAlias(String alias) {
    return $BillsTable(attachedDatabase, alias);
  }
}

class BillRow extends DataClass implements Insertable<BillRow> {
  final int id;
  final String title;

  /// 'YYYY-MM-DD'
  final String date;
  final int foodSen;
  final int serviceSen;
  final int sstSen;

  /// The total printed on the receipt, if known.
  final int? receiptTotalSen;
  final DateTime createdAt;
  const BillRow({
    required this.id,
    required this.title,
    required this.date,
    required this.foodSen,
    required this.serviceSen,
    required this.sstSen,
    this.receiptTotalSen,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['date'] = Variable<String>(date);
    map['food_sen'] = Variable<int>(foodSen);
    map['service_sen'] = Variable<int>(serviceSen);
    map['sst_sen'] = Variable<int>(sstSen);
    if (!nullToAbsent || receiptTotalSen != null) {
      map['receipt_total_sen'] = Variable<int>(receiptTotalSen);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BillsCompanion toCompanion(bool nullToAbsent) {
    return BillsCompanion(
      id: Value(id),
      title: Value(title),
      date: Value(date),
      foodSen: Value(foodSen),
      serviceSen: Value(serviceSen),
      sstSen: Value(sstSen),
      receiptTotalSen: receiptTotalSen == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptTotalSen),
      createdAt: Value(createdAt),
    );
  }

  factory BillRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      date: serializer.fromJson<String>(json['date']),
      foodSen: serializer.fromJson<int>(json['foodSen']),
      serviceSen: serializer.fromJson<int>(json['serviceSen']),
      sstSen: serializer.fromJson<int>(json['sstSen']),
      receiptTotalSen: serializer.fromJson<int?>(json['receiptTotalSen']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'date': serializer.toJson<String>(date),
      'foodSen': serializer.toJson<int>(foodSen),
      'serviceSen': serializer.toJson<int>(serviceSen),
      'sstSen': serializer.toJson<int>(sstSen),
      'receiptTotalSen': serializer.toJson<int?>(receiptTotalSen),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BillRow copyWith({
    int? id,
    String? title,
    String? date,
    int? foodSen,
    int? serviceSen,
    int? sstSen,
    Value<int?> receiptTotalSen = const Value.absent(),
    DateTime? createdAt,
  }) => BillRow(
    id: id ?? this.id,
    title: title ?? this.title,
    date: date ?? this.date,
    foodSen: foodSen ?? this.foodSen,
    serviceSen: serviceSen ?? this.serviceSen,
    sstSen: sstSen ?? this.sstSen,
    receiptTotalSen: receiptTotalSen.present
        ? receiptTotalSen.value
        : this.receiptTotalSen,
    createdAt: createdAt ?? this.createdAt,
  );
  BillRow copyWithCompanion(BillsCompanion data) {
    return BillRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      date: data.date.present ? data.date.value : this.date,
      foodSen: data.foodSen.present ? data.foodSen.value : this.foodSen,
      serviceSen: data.serviceSen.present
          ? data.serviceSen.value
          : this.serviceSen,
      sstSen: data.sstSen.present ? data.sstSen.value : this.sstSen,
      receiptTotalSen: data.receiptTotalSen.present
          ? data.receiptTotalSen.value
          : this.receiptTotalSen,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('foodSen: $foodSen, ')
          ..write('serviceSen: $serviceSen, ')
          ..write('sstSen: $sstSen, ')
          ..write('receiptTotalSen: $receiptTotalSen, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    date,
    foodSen,
    serviceSen,
    sstSen,
    receiptTotalSen,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.date == this.date &&
          other.foodSen == this.foodSen &&
          other.serviceSen == this.serviceSen &&
          other.sstSen == this.sstSen &&
          other.receiptTotalSen == this.receiptTotalSen &&
          other.createdAt == this.createdAt);
}

class BillsCompanion extends UpdateCompanion<BillRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> date;
  final Value<int> foodSen;
  final Value<int> serviceSen;
  final Value<int> sstSen;
  final Value<int?> receiptTotalSen;
  final Value<DateTime> createdAt;
  const BillsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.date = const Value.absent(),
    this.foodSen = const Value.absent(),
    this.serviceSen = const Value.absent(),
    this.sstSen = const Value.absent(),
    this.receiptTotalSen = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BillsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String date,
    required int foodSen,
    this.serviceSen = const Value.absent(),
    this.sstSen = const Value.absent(),
    this.receiptTotalSen = const Value.absent(),
    required DateTime createdAt,
  }) : title = Value(title),
       date = Value(date),
       foodSen = Value(foodSen),
       createdAt = Value(createdAt);
  static Insertable<BillRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? date,
    Expression<int>? foodSen,
    Expression<int>? serviceSen,
    Expression<int>? sstSen,
    Expression<int>? receiptTotalSen,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (date != null) 'date': date,
      if (foodSen != null) 'food_sen': foodSen,
      if (serviceSen != null) 'service_sen': serviceSen,
      if (sstSen != null) 'sst_sen': sstSen,
      if (receiptTotalSen != null) 'receipt_total_sen': receiptTotalSen,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BillsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? date,
    Value<int>? foodSen,
    Value<int>? serviceSen,
    Value<int>? sstSen,
    Value<int?>? receiptTotalSen,
    Value<DateTime>? createdAt,
  }) {
    return BillsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      foodSen: foodSen ?? this.foodSen,
      serviceSen: serviceSen ?? this.serviceSen,
      sstSen: sstSen ?? this.sstSen,
      receiptTotalSen: receiptTotalSen ?? this.receiptTotalSen,
      createdAt: createdAt ?? this.createdAt,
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
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (foodSen.present) {
      map['food_sen'] = Variable<int>(foodSen.value);
    }
    if (serviceSen.present) {
      map['service_sen'] = Variable<int>(serviceSen.value);
    }
    if (sstSen.present) {
      map['sst_sen'] = Variable<int>(sstSen.value);
    }
    if (receiptTotalSen.present) {
      map['receipt_total_sen'] = Variable<int>(receiptTotalSen.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('foodSen: $foodSen, ')
          ..write('serviceSen: $serviceSen, ')
          ..write('sstSen: $sstSen, ')
          ..write('receiptTotalSen: $receiptTotalSen, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $BillPeopleTable extends BillPeople
    with TableInfo<$BillPeopleTable, BillPersonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillPeopleTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _billIdMeta = const VerificationMeta('billId');
  @override
  late final GeneratedColumn<int> billId = GeneratedColumn<int>(
    'bill_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bills (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _isMeMeta = const VerificationMeta('isMe');
  @override
  late final GeneratedColumn<bool> isMe = GeneratedColumn<bool>(
    'is_me',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_me" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isPayerMeta = const VerificationMeta(
    'isPayer',
  );
  @override
  late final GeneratedColumn<bool> isPayer = GeneratedColumn<bool>(
    'is_payer',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_payer" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _shareSenMeta = const VerificationMeta(
    'shareSen',
  );
  @override
  late final GeneratedColumn<int> shareSen = GeneratedColumn<int>(
    'share_sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workingMeta = const VerificationMeta(
    'working',
  );
  @override
  late final GeneratedColumn<String> working = GeneratedColumn<String>(
    'working',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _paidMeta = const VerificationMeta('paid');
  @override
  late final GeneratedColumn<bool> paid = GeneratedColumn<bool>(
    'paid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("paid" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    billId,
    position,
    name,
    isMe,
    isPayer,
    shareSen,
    working,
    paid,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bill_people';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillPersonRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bill_id')) {
      context.handle(
        _billIdMeta,
        billId.isAcceptableOrUnknown(data['bill_id']!, _billIdMeta),
      );
    } else if (isInserting) {
      context.missing(_billIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_me')) {
      context.handle(
        _isMeMeta,
        isMe.isAcceptableOrUnknown(data['is_me']!, _isMeMeta),
      );
    }
    if (data.containsKey('is_payer')) {
      context.handle(
        _isPayerMeta,
        isPayer.isAcceptableOrUnknown(data['is_payer']!, _isPayerMeta),
      );
    }
    if (data.containsKey('share_sen')) {
      context.handle(
        _shareSenMeta,
        shareSen.isAcceptableOrUnknown(data['share_sen']!, _shareSenMeta),
      );
    } else if (isInserting) {
      context.missing(_shareSenMeta);
    }
    if (data.containsKey('working')) {
      context.handle(
        _workingMeta,
        working.isAcceptableOrUnknown(data['working']!, _workingMeta),
      );
    }
    if (data.containsKey('paid')) {
      context.handle(
        _paidMeta,
        paid.isAcceptableOrUnknown(data['paid']!, _paidMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BillPersonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillPersonRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      billId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bill_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isMe: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_me'],
      )!,
      isPayer: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_payer'],
      )!,
      shareSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}share_sen'],
      )!,
      working: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}working'],
      )!,
      paid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}paid'],
      )!,
    );
  }

  @override
  $BillPeopleTable createAlias(String alias) {
    return $BillPeopleTable(attachedDatabase, alias);
  }
}

class BillPersonRow extends DataClass implements Insertable<BillPersonRow> {
  final int id;
  final int billId;
  final int position;
  final String name;

  /// The phone's owner. Decides "friends owe you" or "you owe".
  final bool isMe;
  final bool isPayer;
  final int shareSen;

  /// JSON list of [label, sen]: the working shown to this person.
  final String working;
  final bool paid;
  const BillPersonRow({
    required this.id,
    required this.billId,
    required this.position,
    required this.name,
    required this.isMe,
    required this.isPayer,
    required this.shareSen,
    required this.working,
    required this.paid,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bill_id'] = Variable<int>(billId);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    map['is_me'] = Variable<bool>(isMe);
    map['is_payer'] = Variable<bool>(isPayer);
    map['share_sen'] = Variable<int>(shareSen);
    map['working'] = Variable<String>(working);
    map['paid'] = Variable<bool>(paid);
    return map;
  }

  BillPeopleCompanion toCompanion(bool nullToAbsent) {
    return BillPeopleCompanion(
      id: Value(id),
      billId: Value(billId),
      position: Value(position),
      name: Value(name),
      isMe: Value(isMe),
      isPayer: Value(isPayer),
      shareSen: Value(shareSen),
      working: Value(working),
      paid: Value(paid),
    );
  }

  factory BillPersonRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillPersonRow(
      id: serializer.fromJson<int>(json['id']),
      billId: serializer.fromJson<int>(json['billId']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      isMe: serializer.fromJson<bool>(json['isMe']),
      isPayer: serializer.fromJson<bool>(json['isPayer']),
      shareSen: serializer.fromJson<int>(json['shareSen']),
      working: serializer.fromJson<String>(json['working']),
      paid: serializer.fromJson<bool>(json['paid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'billId': serializer.toJson<int>(billId),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'isMe': serializer.toJson<bool>(isMe),
      'isPayer': serializer.toJson<bool>(isPayer),
      'shareSen': serializer.toJson<int>(shareSen),
      'working': serializer.toJson<String>(working),
      'paid': serializer.toJson<bool>(paid),
    };
  }

  BillPersonRow copyWith({
    int? id,
    int? billId,
    int? position,
    String? name,
    bool? isMe,
    bool? isPayer,
    int? shareSen,
    String? working,
    bool? paid,
  }) => BillPersonRow(
    id: id ?? this.id,
    billId: billId ?? this.billId,
    position: position ?? this.position,
    name: name ?? this.name,
    isMe: isMe ?? this.isMe,
    isPayer: isPayer ?? this.isPayer,
    shareSen: shareSen ?? this.shareSen,
    working: working ?? this.working,
    paid: paid ?? this.paid,
  );
  BillPersonRow copyWithCompanion(BillPeopleCompanion data) {
    return BillPersonRow(
      id: data.id.present ? data.id.value : this.id,
      billId: data.billId.present ? data.billId.value : this.billId,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      isMe: data.isMe.present ? data.isMe.value : this.isMe,
      isPayer: data.isPayer.present ? data.isPayer.value : this.isPayer,
      shareSen: data.shareSen.present ? data.shareSen.value : this.shareSen,
      working: data.working.present ? data.working.value : this.working,
      paid: data.paid.present ? data.paid.value : this.paid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillPersonRow(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('isMe: $isMe, ')
          ..write('isPayer: $isPayer, ')
          ..write('shareSen: $shareSen, ')
          ..write('working: $working, ')
          ..write('paid: $paid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    billId,
    position,
    name,
    isMe,
    isPayer,
    shareSen,
    working,
    paid,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillPersonRow &&
          other.id == this.id &&
          other.billId == this.billId &&
          other.position == this.position &&
          other.name == this.name &&
          other.isMe == this.isMe &&
          other.isPayer == this.isPayer &&
          other.shareSen == this.shareSen &&
          other.working == this.working &&
          other.paid == this.paid);
}

class BillPeopleCompanion extends UpdateCompanion<BillPersonRow> {
  final Value<int> id;
  final Value<int> billId;
  final Value<int> position;
  final Value<String> name;
  final Value<bool> isMe;
  final Value<bool> isPayer;
  final Value<int> shareSen;
  final Value<String> working;
  final Value<bool> paid;
  const BillPeopleCompanion({
    this.id = const Value.absent(),
    this.billId = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.isMe = const Value.absent(),
    this.isPayer = const Value.absent(),
    this.shareSen = const Value.absent(),
    this.working = const Value.absent(),
    this.paid = const Value.absent(),
  });
  BillPeopleCompanion.insert({
    this.id = const Value.absent(),
    required int billId,
    required int position,
    required String name,
    this.isMe = const Value.absent(),
    this.isPayer = const Value.absent(),
    required int shareSen,
    this.working = const Value.absent(),
    this.paid = const Value.absent(),
  }) : billId = Value(billId),
       position = Value(position),
       name = Value(name),
       shareSen = Value(shareSen);
  static Insertable<BillPersonRow> custom({
    Expression<int>? id,
    Expression<int>? billId,
    Expression<int>? position,
    Expression<String>? name,
    Expression<bool>? isMe,
    Expression<bool>? isPayer,
    Expression<int>? shareSen,
    Expression<String>? working,
    Expression<bool>? paid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (billId != null) 'bill_id': billId,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (isMe != null) 'is_me': isMe,
      if (isPayer != null) 'is_payer': isPayer,
      if (shareSen != null) 'share_sen': shareSen,
      if (working != null) 'working': working,
      if (paid != null) 'paid': paid,
    });
  }

  BillPeopleCompanion copyWith({
    Value<int>? id,
    Value<int>? billId,
    Value<int>? position,
    Value<String>? name,
    Value<bool>? isMe,
    Value<bool>? isPayer,
    Value<int>? shareSen,
    Value<String>? working,
    Value<bool>? paid,
  }) {
    return BillPeopleCompanion(
      id: id ?? this.id,
      billId: billId ?? this.billId,
      position: position ?? this.position,
      name: name ?? this.name,
      isMe: isMe ?? this.isMe,
      isPayer: isPayer ?? this.isPayer,
      shareSen: shareSen ?? this.shareSen,
      working: working ?? this.working,
      paid: paid ?? this.paid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (billId.present) {
      map['bill_id'] = Variable<int>(billId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isMe.present) {
      map['is_me'] = Variable<bool>(isMe.value);
    }
    if (isPayer.present) {
      map['is_payer'] = Variable<bool>(isPayer.value);
    }
    if (shareSen.present) {
      map['share_sen'] = Variable<int>(shareSen.value);
    }
    if (working.present) {
      map['working'] = Variable<String>(working.value);
    }
    if (paid.present) {
      map['paid'] = Variable<bool>(paid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillPeopleCompanion(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('isMe: $isMe, ')
          ..write('isPayer: $isPayer, ')
          ..write('shareSen: $shareSen, ')
          ..write('working: $working, ')
          ..write('paid: $paid')
          ..write(')'))
        .toString();
  }
}

class $BillItemsTable extends BillItems
    with TableInfo<$BillItemsTable, BillItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _billIdMeta = const VerificationMeta('billId');
  @override
  late final GeneratedColumn<int> billId = GeneratedColumn<int>(
    'bill_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bills (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _priceSenMeta = const VerificationMeta(
    'priceSen',
  );
  @override
  late final GeneratedColumn<int> priceSen = GeneratedColumn<int>(
    'price_sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<int> qty = GeneratedColumn<int>(
    'qty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sharedMeta = const VerificationMeta('shared');
  @override
  late final GeneratedColumn<bool> shared = GeneratedColumn<bool>(
    'shared',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("shared" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tapsMeta = const VerificationMeta('taps');
  @override
  late final GeneratedColumn<String> taps = GeneratedColumn<String>(
    'taps',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    billId,
    position,
    name,
    priceSen,
    qty,
    shared,
    taps,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bill_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bill_id')) {
      context.handle(
        _billIdMeta,
        billId.isAcceptableOrUnknown(data['bill_id']!, _billIdMeta),
      );
    } else if (isInserting) {
      context.missing(_billIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('price_sen')) {
      context.handle(
        _priceSenMeta,
        priceSen.isAcceptableOrUnknown(data['price_sen']!, _priceSenMeta),
      );
    } else if (isInserting) {
      context.missing(_priceSenMeta);
    }
    if (data.containsKey('qty')) {
      context.handle(
        _qtyMeta,
        qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta),
      );
    } else if (isInserting) {
      context.missing(_qtyMeta);
    }
    if (data.containsKey('shared')) {
      context.handle(
        _sharedMeta,
        shared.isAcceptableOrUnknown(data['shared']!, _sharedMeta),
      );
    }
    if (data.containsKey('taps')) {
      context.handle(
        _tapsMeta,
        taps.isAcceptableOrUnknown(data['taps']!, _tapsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BillItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      billId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bill_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      priceSen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_sen'],
      )!,
      qty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qty'],
      )!,
      shared: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}shared'],
      )!,
      taps: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}taps'],
      )!,
    );
  }

  @override
  $BillItemsTable createAlias(String alias) {
    return $BillItemsTable(attachedDatabase, alias);
  }
}

class BillItemRow extends DataClass implements Insertable<BillItemRow> {
  final int id;
  final int billId;
  final int position;
  final String name;
  final int priceSen;
  final int qty;
  final bool shared;

  /// Positions of the people who tapped, in tap order, comma-separated.
  final String taps;
  const BillItemRow({
    required this.id,
    required this.billId,
    required this.position,
    required this.name,
    required this.priceSen,
    required this.qty,
    required this.shared,
    required this.taps,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bill_id'] = Variable<int>(billId);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    map['price_sen'] = Variable<int>(priceSen);
    map['qty'] = Variable<int>(qty);
    map['shared'] = Variable<bool>(shared);
    map['taps'] = Variable<String>(taps);
    return map;
  }

  BillItemsCompanion toCompanion(bool nullToAbsent) {
    return BillItemsCompanion(
      id: Value(id),
      billId: Value(billId),
      position: Value(position),
      name: Value(name),
      priceSen: Value(priceSen),
      qty: Value(qty),
      shared: Value(shared),
      taps: Value(taps),
    );
  }

  factory BillItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillItemRow(
      id: serializer.fromJson<int>(json['id']),
      billId: serializer.fromJson<int>(json['billId']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      priceSen: serializer.fromJson<int>(json['priceSen']),
      qty: serializer.fromJson<int>(json['qty']),
      shared: serializer.fromJson<bool>(json['shared']),
      taps: serializer.fromJson<String>(json['taps']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'billId': serializer.toJson<int>(billId),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'priceSen': serializer.toJson<int>(priceSen),
      'qty': serializer.toJson<int>(qty),
      'shared': serializer.toJson<bool>(shared),
      'taps': serializer.toJson<String>(taps),
    };
  }

  BillItemRow copyWith({
    int? id,
    int? billId,
    int? position,
    String? name,
    int? priceSen,
    int? qty,
    bool? shared,
    String? taps,
  }) => BillItemRow(
    id: id ?? this.id,
    billId: billId ?? this.billId,
    position: position ?? this.position,
    name: name ?? this.name,
    priceSen: priceSen ?? this.priceSen,
    qty: qty ?? this.qty,
    shared: shared ?? this.shared,
    taps: taps ?? this.taps,
  );
  BillItemRow copyWithCompanion(BillItemsCompanion data) {
    return BillItemRow(
      id: data.id.present ? data.id.value : this.id,
      billId: data.billId.present ? data.billId.value : this.billId,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      priceSen: data.priceSen.present ? data.priceSen.value : this.priceSen,
      qty: data.qty.present ? data.qty.value : this.qty,
      shared: data.shared.present ? data.shared.value : this.shared,
      taps: data.taps.present ? data.taps.value : this.taps,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillItemRow(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('priceSen: $priceSen, ')
          ..write('qty: $qty, ')
          ..write('shared: $shared, ')
          ..write('taps: $taps')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, billId, position, name, priceSen, qty, shared, taps);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillItemRow &&
          other.id == this.id &&
          other.billId == this.billId &&
          other.position == this.position &&
          other.name == this.name &&
          other.priceSen == this.priceSen &&
          other.qty == this.qty &&
          other.shared == this.shared &&
          other.taps == this.taps);
}

class BillItemsCompanion extends UpdateCompanion<BillItemRow> {
  final Value<int> id;
  final Value<int> billId;
  final Value<int> position;
  final Value<String> name;
  final Value<int> priceSen;
  final Value<int> qty;
  final Value<bool> shared;
  final Value<String> taps;
  const BillItemsCompanion({
    this.id = const Value.absent(),
    this.billId = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.priceSen = const Value.absent(),
    this.qty = const Value.absent(),
    this.shared = const Value.absent(),
    this.taps = const Value.absent(),
  });
  BillItemsCompanion.insert({
    this.id = const Value.absent(),
    required int billId,
    required int position,
    required String name,
    required int priceSen,
    required int qty,
    this.shared = const Value.absent(),
    this.taps = const Value.absent(),
  }) : billId = Value(billId),
       position = Value(position),
       name = Value(name),
       priceSen = Value(priceSen),
       qty = Value(qty);
  static Insertable<BillItemRow> custom({
    Expression<int>? id,
    Expression<int>? billId,
    Expression<int>? position,
    Expression<String>? name,
    Expression<int>? priceSen,
    Expression<int>? qty,
    Expression<bool>? shared,
    Expression<String>? taps,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (billId != null) 'bill_id': billId,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (priceSen != null) 'price_sen': priceSen,
      if (qty != null) 'qty': qty,
      if (shared != null) 'shared': shared,
      if (taps != null) 'taps': taps,
    });
  }

  BillItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? billId,
    Value<int>? position,
    Value<String>? name,
    Value<int>? priceSen,
    Value<int>? qty,
    Value<bool>? shared,
    Value<String>? taps,
  }) {
    return BillItemsCompanion(
      id: id ?? this.id,
      billId: billId ?? this.billId,
      position: position ?? this.position,
      name: name ?? this.name,
      priceSen: priceSen ?? this.priceSen,
      qty: qty ?? this.qty,
      shared: shared ?? this.shared,
      taps: taps ?? this.taps,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (billId.present) {
      map['bill_id'] = Variable<int>(billId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (priceSen.present) {
      map['price_sen'] = Variable<int>(priceSen.value);
    }
    if (qty.present) {
      map['qty'] = Variable<int>(qty.value);
    }
    if (shared.present) {
      map['shared'] = Variable<bool>(shared.value);
    }
    if (taps.present) {
      map['taps'] = Variable<String>(taps.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillItemsCompanion(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('priceSen: $priceSen, ')
          ..write('qty: $qty, ')
          ..write('shared: $shared, ')
          ..write('taps: $taps')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, TxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senMeta = const VerificationMeta('sen');
  @override
  late final GeneratedColumn<int> sen = GeneratedColumn<int>(
    'sen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moneyInMeta = const VerificationMeta(
    'moneyIn',
  );
  @override
  late final GeneratedColumn<bool> moneyIn = GeneratedColumn<bool>(
    'money_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("money_in" IN (0, 1))',
    ),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
    'bank',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _leftOutMeta = const VerificationMeta(
    'leftOut',
  );
  @override
  late final GeneratedColumn<bool> leftOut = GeneratedColumn<bool>(
    'left_out',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("left_out" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sampleMeta = const VerificationMeta('sample');
  @override
  late final GeneratedColumn<bool> sample = GeneratedColumn<bool>(
    'sample',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sample" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    description,
    sen,
    moneyIn,
    category,
    bank,
    source,
    leftOut,
    sample,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TxRow> instance, {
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
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('sen')) {
      context.handle(
        _senMeta,
        sen.isAcceptableOrUnknown(data['sen']!, _senMeta),
      );
    } else if (isInserting) {
      context.missing(_senMeta);
    }
    if (data.containsKey('money_in')) {
      context.handle(
        _moneyInMeta,
        moneyIn.isAcceptableOrUnknown(data['money_in']!, _moneyInMeta),
      );
    } else if (isInserting) {
      context.missing(_moneyInMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('bank')) {
      context.handle(
        _bankMeta,
        bank.isAcceptableOrUnknown(data['bank']!, _bankMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('left_out')) {
      context.handle(
        _leftOutMeta,
        leftOut.isAcceptableOrUnknown(data['left_out']!, _leftOutMeta),
      );
    }
    if (data.containsKey('sample')) {
      context.handle(
        _sampleMeta,
        sample.isAcceptableOrUnknown(data['sample']!, _sampleMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TxRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      sen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sen'],
      )!,
      moneyIn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}money_in'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      bank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      leftOut: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}left_out'],
      )!,
      sample: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sample'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class TxRow extends DataClass implements Insertable<TxRow> {
  final int id;

  /// 'YYYY-MM-DD'
  final String date;
  final String description;

  /// Always positive; [moneyIn] says which way.
  final int sen;
  final bool moneyIn;

  /// A Category name, e.g. food, topUp.
  final String category;

  /// Bank or e-wallet, e.g. Maybank. Empty when added by hand.
  final String bank;

  /// hand, csv, pdf, sample
  final String source;

  /// Left out of totals by the seller.
  final bool leftOut;
  final bool sample;
  final DateTime createdAt;
  const TxRow({
    required this.id,
    required this.date,
    required this.description,
    required this.sen,
    required this.moneyIn,
    required this.category,
    required this.bank,
    required this.source,
    required this.leftOut,
    required this.sample,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['description'] = Variable<String>(description);
    map['sen'] = Variable<int>(sen);
    map['money_in'] = Variable<bool>(moneyIn);
    map['category'] = Variable<String>(category);
    map['bank'] = Variable<String>(bank);
    map['source'] = Variable<String>(source);
    map['left_out'] = Variable<bool>(leftOut);
    map['sample'] = Variable<bool>(sample);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      date: Value(date),
      description: Value(description),
      sen: Value(sen),
      moneyIn: Value(moneyIn),
      category: Value(category),
      bank: Value(bank),
      source: Value(source),
      leftOut: Value(leftOut),
      sample: Value(sample),
      createdAt: Value(createdAt),
    );
  }

  factory TxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TxRow(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      description: serializer.fromJson<String>(json['description']),
      sen: serializer.fromJson<int>(json['sen']),
      moneyIn: serializer.fromJson<bool>(json['moneyIn']),
      category: serializer.fromJson<String>(json['category']),
      bank: serializer.fromJson<String>(json['bank']),
      source: serializer.fromJson<String>(json['source']),
      leftOut: serializer.fromJson<bool>(json['leftOut']),
      sample: serializer.fromJson<bool>(json['sample']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'description': serializer.toJson<String>(description),
      'sen': serializer.toJson<int>(sen),
      'moneyIn': serializer.toJson<bool>(moneyIn),
      'category': serializer.toJson<String>(category),
      'bank': serializer.toJson<String>(bank),
      'source': serializer.toJson<String>(source),
      'leftOut': serializer.toJson<bool>(leftOut),
      'sample': serializer.toJson<bool>(sample),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TxRow copyWith({
    int? id,
    String? date,
    String? description,
    int? sen,
    bool? moneyIn,
    String? category,
    String? bank,
    String? source,
    bool? leftOut,
    bool? sample,
    DateTime? createdAt,
  }) => TxRow(
    id: id ?? this.id,
    date: date ?? this.date,
    description: description ?? this.description,
    sen: sen ?? this.sen,
    moneyIn: moneyIn ?? this.moneyIn,
    category: category ?? this.category,
    bank: bank ?? this.bank,
    source: source ?? this.source,
    leftOut: leftOut ?? this.leftOut,
    sample: sample ?? this.sample,
    createdAt: createdAt ?? this.createdAt,
  );
  TxRow copyWithCompanion(TransactionsCompanion data) {
    return TxRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      description: data.description.present
          ? data.description.value
          : this.description,
      sen: data.sen.present ? data.sen.value : this.sen,
      moneyIn: data.moneyIn.present ? data.moneyIn.value : this.moneyIn,
      category: data.category.present ? data.category.value : this.category,
      bank: data.bank.present ? data.bank.value : this.bank,
      source: data.source.present ? data.source.value : this.source,
      leftOut: data.leftOut.present ? data.leftOut.value : this.leftOut,
      sample: data.sample.present ? data.sample.value : this.sample,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TxRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('description: $description, ')
          ..write('sen: $sen, ')
          ..write('moneyIn: $moneyIn, ')
          ..write('category: $category, ')
          ..write('bank: $bank, ')
          ..write('source: $source, ')
          ..write('leftOut: $leftOut, ')
          ..write('sample: $sample, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    description,
    sen,
    moneyIn,
    category,
    bank,
    source,
    leftOut,
    sample,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TxRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.description == this.description &&
          other.sen == this.sen &&
          other.moneyIn == this.moneyIn &&
          other.category == this.category &&
          other.bank == this.bank &&
          other.source == this.source &&
          other.leftOut == this.leftOut &&
          other.sample == this.sample &&
          other.createdAt == this.createdAt);
}

class TransactionsCompanion extends UpdateCompanion<TxRow> {
  final Value<int> id;
  final Value<String> date;
  final Value<String> description;
  final Value<int> sen;
  final Value<bool> moneyIn;
  final Value<String> category;
  final Value<String> bank;
  final Value<String> source;
  final Value<bool> leftOut;
  final Value<bool> sample;
  final Value<DateTime> createdAt;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.description = const Value.absent(),
    this.sen = const Value.absent(),
    this.moneyIn = const Value.absent(),
    this.category = const Value.absent(),
    this.bank = const Value.absent(),
    this.source = const Value.absent(),
    this.leftOut = const Value.absent(),
    this.sample = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TransactionsCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required String description,
    required int sen,
    required bool moneyIn,
    required String category,
    this.bank = const Value.absent(),
    required String source,
    this.leftOut = const Value.absent(),
    this.sample = const Value.absent(),
    required DateTime createdAt,
  }) : date = Value(date),
       description = Value(description),
       sen = Value(sen),
       moneyIn = Value(moneyIn),
       category = Value(category),
       source = Value(source),
       createdAt = Value(createdAt);
  static Insertable<TxRow> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<String>? description,
    Expression<int>? sen,
    Expression<bool>? moneyIn,
    Expression<String>? category,
    Expression<String>? bank,
    Expression<String>? source,
    Expression<bool>? leftOut,
    Expression<bool>? sample,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (description != null) 'description': description,
      if (sen != null) 'sen': sen,
      if (moneyIn != null) 'money_in': moneyIn,
      if (category != null) 'category': category,
      if (bank != null) 'bank': bank,
      if (source != null) 'source': source,
      if (leftOut != null) 'left_out': leftOut,
      if (sample != null) 'sample': sample,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TransactionsCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<String>? description,
    Value<int>? sen,
    Value<bool>? moneyIn,
    Value<String>? category,
    Value<String>? bank,
    Value<String>? source,
    Value<bool>? leftOut,
    Value<bool>? sample,
    Value<DateTime>? createdAt,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      description: description ?? this.description,
      sen: sen ?? this.sen,
      moneyIn: moneyIn ?? this.moneyIn,
      category: category ?? this.category,
      bank: bank ?? this.bank,
      source: source ?? this.source,
      leftOut: leftOut ?? this.leftOut,
      sample: sample ?? this.sample,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (sen.present) {
      map['sen'] = Variable<int>(sen.value);
    }
    if (moneyIn.present) {
      map['money_in'] = Variable<bool>(moneyIn.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (leftOut.present) {
      map['left_out'] = Variable<bool>(leftOut.value);
    }
    if (sample.present) {
      map['sample'] = Variable<bool>(sample.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('description: $description, ')
          ..write('sen: $sen, ')
          ..write('moneyIn: $moneyIn, ')
          ..write('category: $category, ')
          ..write('bank: $bank, ')
          ..write('source: $source, ')
          ..write('leftOut: $leftOut, ')
          ..write('sample: $sample, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $DeviceSettingsTable extends DeviceSettings
    with TableInfo<$DeviceSettingsTable, DeviceSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeviceSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pinHashMeta = const VerificationMeta(
    'pinHash',
  );
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
    'pin_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _pinSaltMeta = const VerificationMeta(
    'pinSalt',
  );
  @override
  late final GeneratedColumn<String> pinSalt = GeneratedColumn<String>(
    'pin_salt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<bool> fingerprint = GeneratedColumn<bool>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fingerprint" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _wrongTriesMeta = const VerificationMeta(
    'wrongTries',
  );
  @override
  late final GeneratedColumn<int> wrongTries = GeneratedColumn<int>(
    'wrong_tries',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _waitUntilMeta = const VerificationMeta(
    'waitUntil',
  );
  @override
  late final GeneratedColumn<DateTime> waitUntil = GeneratedColumn<DateTime>(
    'wait_until',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastBackupAtMeta = const VerificationMeta(
    'lastBackupAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastBackupAt = GeneratedColumn<DateTime>(
    'last_backup_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _themeMeta = const VerificationMeta('theme');
  @override
  late final GeneratedColumn<String> theme = GeneratedColumn<String>(
    'theme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en'),
  );
  static const VerificationMeta _closingReminderMeta = const VerificationMeta(
    'closingReminder',
  );
  @override
  late final GeneratedColumn<bool> closingReminder = GeneratedColumn<bool>(
    'closing_reminder',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("closing_reminder" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _usageChoiceMeta = const VerificationMeta(
    'usageChoice',
  );
  @override
  late final GeneratedColumn<String> usageChoice = GeneratedColumn<String>(
    'usage_choice',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('notAsked'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pinHash,
    pinSalt,
    fingerprint,
    wrongTries,
    waitUntil,
    lastBackupAt,
    theme,
    language,
    closingReminder,
    usageChoice,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'device_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeviceSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pin_hash')) {
      context.handle(
        _pinHashMeta,
        pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta),
      );
    }
    if (data.containsKey('pin_salt')) {
      context.handle(
        _pinSaltMeta,
        pinSalt.isAcceptableOrUnknown(data['pin_salt']!, _pinSaltMeta),
      );
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    }
    if (data.containsKey('wrong_tries')) {
      context.handle(
        _wrongTriesMeta,
        wrongTries.isAcceptableOrUnknown(data['wrong_tries']!, _wrongTriesMeta),
      );
    }
    if (data.containsKey('wait_until')) {
      context.handle(
        _waitUntilMeta,
        waitUntil.isAcceptableOrUnknown(data['wait_until']!, _waitUntilMeta),
      );
    }
    if (data.containsKey('last_backup_at')) {
      context.handle(
        _lastBackupAtMeta,
        lastBackupAt.isAcceptableOrUnknown(
          data['last_backup_at']!,
          _lastBackupAtMeta,
        ),
      );
    }
    if (data.containsKey('theme')) {
      context.handle(
        _themeMeta,
        theme.isAcceptableOrUnknown(data['theme']!, _themeMeta),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('closing_reminder')) {
      context.handle(
        _closingReminderMeta,
        closingReminder.isAcceptableOrUnknown(
          data['closing_reminder']!,
          _closingReminderMeta,
        ),
      );
    }
    if (data.containsKey('usage_choice')) {
      context.handle(
        _usageChoiceMeta,
        usageChoice.isAcceptableOrUnknown(
          data['usage_choice']!,
          _usageChoiceMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeviceSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      pinHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_hash'],
      )!,
      pinSalt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_salt'],
      )!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fingerprint'],
      )!,
      wrongTries: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wrong_tries'],
      )!,
      waitUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}wait_until'],
      ),
      lastBackupAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_backup_at'],
      ),
      theme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      closingReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}closing_reminder'],
      )!,
      usageChoice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usage_choice'],
      )!,
    );
  }

  @override
  $DeviceSettingsTable createAlias(String alias) {
    return $DeviceSettingsTable(attachedDatabase, alias);
  }
}

class DeviceSettingsRow extends DataClass
    implements Insertable<DeviceSettingsRow> {
  final int id;

  /// PBKDF2-HMAC-SHA256 of the PIN, base64. Empty = no lock.
  final String pinHash;
  final String pinSalt;

  /// Fingerprint (or face) can unlock too. The PIN always works.
  final bool fingerprint;

  /// Wrong PINs in a row, and when the next try is allowed.
  final int wrongTries;
  final DateTime? waitUntil;
  final DateTime? lastBackupAt;

  /// system, light or dark (v8).
  final String theme;

  /// en, ms or zh (v9).
  final String language;

  /// Remind me to pack up and count before each jadual closing time (v10).
  final bool closingReminder;

  /// May the app count how it is used: notAsked, yes or no (v11).
  final String usageChoice;
  const DeviceSettingsRow({
    required this.id,
    required this.pinHash,
    required this.pinSalt,
    required this.fingerprint,
    required this.wrongTries,
    this.waitUntil,
    this.lastBackupAt,
    required this.theme,
    required this.language,
    required this.closingReminder,
    required this.usageChoice,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pin_hash'] = Variable<String>(pinHash);
    map['pin_salt'] = Variable<String>(pinSalt);
    map['fingerprint'] = Variable<bool>(fingerprint);
    map['wrong_tries'] = Variable<int>(wrongTries);
    if (!nullToAbsent || waitUntil != null) {
      map['wait_until'] = Variable<DateTime>(waitUntil);
    }
    if (!nullToAbsent || lastBackupAt != null) {
      map['last_backup_at'] = Variable<DateTime>(lastBackupAt);
    }
    map['theme'] = Variable<String>(theme);
    map['language'] = Variable<String>(language);
    map['closing_reminder'] = Variable<bool>(closingReminder);
    map['usage_choice'] = Variable<String>(usageChoice);
    return map;
  }

  DeviceSettingsCompanion toCompanion(bool nullToAbsent) {
    return DeviceSettingsCompanion(
      id: Value(id),
      pinHash: Value(pinHash),
      pinSalt: Value(pinSalt),
      fingerprint: Value(fingerprint),
      wrongTries: Value(wrongTries),
      waitUntil: waitUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(waitUntil),
      lastBackupAt: lastBackupAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastBackupAt),
      theme: Value(theme),
      language: Value(language),
      closingReminder: Value(closingReminder),
      usageChoice: Value(usageChoice),
    );
  }

  factory DeviceSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      pinHash: serializer.fromJson<String>(json['pinHash']),
      pinSalt: serializer.fromJson<String>(json['pinSalt']),
      fingerprint: serializer.fromJson<bool>(json['fingerprint']),
      wrongTries: serializer.fromJson<int>(json['wrongTries']),
      waitUntil: serializer.fromJson<DateTime?>(json['waitUntil']),
      lastBackupAt: serializer.fromJson<DateTime?>(json['lastBackupAt']),
      theme: serializer.fromJson<String>(json['theme']),
      language: serializer.fromJson<String>(json['language']),
      closingReminder: serializer.fromJson<bool>(json['closingReminder']),
      usageChoice: serializer.fromJson<String>(json['usageChoice']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'pinHash': serializer.toJson<String>(pinHash),
      'pinSalt': serializer.toJson<String>(pinSalt),
      'fingerprint': serializer.toJson<bool>(fingerprint),
      'wrongTries': serializer.toJson<int>(wrongTries),
      'waitUntil': serializer.toJson<DateTime?>(waitUntil),
      'lastBackupAt': serializer.toJson<DateTime?>(lastBackupAt),
      'theme': serializer.toJson<String>(theme),
      'language': serializer.toJson<String>(language),
      'closingReminder': serializer.toJson<bool>(closingReminder),
      'usageChoice': serializer.toJson<String>(usageChoice),
    };
  }

  DeviceSettingsRow copyWith({
    int? id,
    String? pinHash,
    String? pinSalt,
    bool? fingerprint,
    int? wrongTries,
    Value<DateTime?> waitUntil = const Value.absent(),
    Value<DateTime?> lastBackupAt = const Value.absent(),
    String? theme,
    String? language,
    bool? closingReminder,
    String? usageChoice,
  }) => DeviceSettingsRow(
    id: id ?? this.id,
    pinHash: pinHash ?? this.pinHash,
    pinSalt: pinSalt ?? this.pinSalt,
    fingerprint: fingerprint ?? this.fingerprint,
    wrongTries: wrongTries ?? this.wrongTries,
    waitUntil: waitUntil.present ? waitUntil.value : this.waitUntil,
    lastBackupAt: lastBackupAt.present ? lastBackupAt.value : this.lastBackupAt,
    theme: theme ?? this.theme,
    language: language ?? this.language,
    closingReminder: closingReminder ?? this.closingReminder,
    usageChoice: usageChoice ?? this.usageChoice,
  );
  DeviceSettingsRow copyWithCompanion(DeviceSettingsCompanion data) {
    return DeviceSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      pinSalt: data.pinSalt.present ? data.pinSalt.value : this.pinSalt,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      wrongTries: data.wrongTries.present
          ? data.wrongTries.value
          : this.wrongTries,
      waitUntil: data.waitUntil.present ? data.waitUntil.value : this.waitUntil,
      lastBackupAt: data.lastBackupAt.present
          ? data.lastBackupAt.value
          : this.lastBackupAt,
      theme: data.theme.present ? data.theme.value : this.theme,
      language: data.language.present ? data.language.value : this.language,
      closingReminder: data.closingReminder.present
          ? data.closingReminder.value
          : this.closingReminder,
      usageChoice: data.usageChoice.present
          ? data.usageChoice.value
          : this.usageChoice,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceSettingsRow(')
          ..write('id: $id, ')
          ..write('pinHash: $pinHash, ')
          ..write('pinSalt: $pinSalt, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('wrongTries: $wrongTries, ')
          ..write('waitUntil: $waitUntil, ')
          ..write('lastBackupAt: $lastBackupAt, ')
          ..write('theme: $theme, ')
          ..write('language: $language, ')
          ..write('closingReminder: $closingReminder, ')
          ..write('usageChoice: $usageChoice')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    pinHash,
    pinSalt,
    fingerprint,
    wrongTries,
    waitUntil,
    lastBackupAt,
    theme,
    language,
    closingReminder,
    usageChoice,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeviceSettingsRow &&
          other.id == this.id &&
          other.pinHash == this.pinHash &&
          other.pinSalt == this.pinSalt &&
          other.fingerprint == this.fingerprint &&
          other.wrongTries == this.wrongTries &&
          other.waitUntil == this.waitUntil &&
          other.lastBackupAt == this.lastBackupAt &&
          other.theme == this.theme &&
          other.language == this.language &&
          other.closingReminder == this.closingReminder &&
          other.usageChoice == this.usageChoice);
}

class DeviceSettingsCompanion extends UpdateCompanion<DeviceSettingsRow> {
  final Value<int> id;
  final Value<String> pinHash;
  final Value<String> pinSalt;
  final Value<bool> fingerprint;
  final Value<int> wrongTries;
  final Value<DateTime?> waitUntil;
  final Value<DateTime?> lastBackupAt;
  final Value<String> theme;
  final Value<String> language;
  final Value<bool> closingReminder;
  final Value<String> usageChoice;
  const DeviceSettingsCompanion({
    this.id = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.pinSalt = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.wrongTries = const Value.absent(),
    this.waitUntil = const Value.absent(),
    this.lastBackupAt = const Value.absent(),
    this.theme = const Value.absent(),
    this.language = const Value.absent(),
    this.closingReminder = const Value.absent(),
    this.usageChoice = const Value.absent(),
  });
  DeviceSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.pinSalt = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.wrongTries = const Value.absent(),
    this.waitUntil = const Value.absent(),
    this.lastBackupAt = const Value.absent(),
    this.theme = const Value.absent(),
    this.language = const Value.absent(),
    this.closingReminder = const Value.absent(),
    this.usageChoice = const Value.absent(),
  });
  static Insertable<DeviceSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? pinHash,
    Expression<String>? pinSalt,
    Expression<bool>? fingerprint,
    Expression<int>? wrongTries,
    Expression<DateTime>? waitUntil,
    Expression<DateTime>? lastBackupAt,
    Expression<String>? theme,
    Expression<String>? language,
    Expression<bool>? closingReminder,
    Expression<String>? usageChoice,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pinHash != null) 'pin_hash': pinHash,
      if (pinSalt != null) 'pin_salt': pinSalt,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (wrongTries != null) 'wrong_tries': wrongTries,
      if (waitUntil != null) 'wait_until': waitUntil,
      if (lastBackupAt != null) 'last_backup_at': lastBackupAt,
      if (theme != null) 'theme': theme,
      if (language != null) 'language': language,
      if (closingReminder != null) 'closing_reminder': closingReminder,
      if (usageChoice != null) 'usage_choice': usageChoice,
    });
  }

  DeviceSettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? pinHash,
    Value<String>? pinSalt,
    Value<bool>? fingerprint,
    Value<int>? wrongTries,
    Value<DateTime?>? waitUntil,
    Value<DateTime?>? lastBackupAt,
    Value<String>? theme,
    Value<String>? language,
    Value<bool>? closingReminder,
    Value<String>? usageChoice,
  }) {
    return DeviceSettingsCompanion(
      id: id ?? this.id,
      pinHash: pinHash ?? this.pinHash,
      pinSalt: pinSalt ?? this.pinSalt,
      fingerprint: fingerprint ?? this.fingerprint,
      wrongTries: wrongTries ?? this.wrongTries,
      waitUntil: waitUntil ?? this.waitUntil,
      lastBackupAt: lastBackupAt ?? this.lastBackupAt,
      theme: theme ?? this.theme,
      language: language ?? this.language,
      closingReminder: closingReminder ?? this.closingReminder,
      usageChoice: usageChoice ?? this.usageChoice,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (pinSalt.present) {
      map['pin_salt'] = Variable<String>(pinSalt.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<bool>(fingerprint.value);
    }
    if (wrongTries.present) {
      map['wrong_tries'] = Variable<int>(wrongTries.value);
    }
    if (waitUntil.present) {
      map['wait_until'] = Variable<DateTime>(waitUntil.value);
    }
    if (lastBackupAt.present) {
      map['last_backup_at'] = Variable<DateTime>(lastBackupAt.value);
    }
    if (theme.present) {
      map['theme'] = Variable<String>(theme.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (closingReminder.present) {
      map['closing_reminder'] = Variable<bool>(closingReminder.value);
    }
    if (usageChoice.present) {
      map['usage_choice'] = Variable<String>(usageChoice.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeviceSettingsCompanion(')
          ..write('id: $id, ')
          ..write('pinHash: $pinHash, ')
          ..write('pinSalt: $pinSalt, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('wrongTries: $wrongTries, ')
          ..write('waitUntil: $waitUntil, ')
          ..write('lastBackupAt: $lastBackupAt, ')
          ..write('theme: $theme, ')
          ..write('language: $language, ')
          ..write('closingReminder: $closingReminder, ')
          ..write('usageChoice: $usageChoice')
          ..write(')'))
        .toString();
  }
}

class $QrPicturesTable extends QrPictures
    with TableInfo<$QrPicturesTable, QrPictureRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QrPicturesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pictureMeta = const VerificationMeta(
    'picture',
  );
  @override
  late final GeneratedColumn<String> picture = GeneratedColumn<String>(
    'picture',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, picture];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'qr_pictures';
  @override
  VerificationContext validateIntegrity(
    Insertable<QrPictureRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('picture')) {
      context.handle(
        _pictureMeta,
        picture.isAcceptableOrUnknown(data['picture']!, _pictureMeta),
      );
    } else if (isInserting) {
      context.missing(_pictureMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QrPictureRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QrPictureRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      picture: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}picture'],
      )!,
    );
  }

  @override
  $QrPicturesTable createAlias(String alias) {
    return $QrPicturesTable(attachedDatabase, alias);
  }
}

class QrPictureRow extends DataClass implements Insertable<QrPictureRow> {
  final int id;

  /// The picture file (PNG or JPEG), base64, so a backup can hold it.
  final String picture;
  const QrPictureRow({required this.id, required this.picture});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['picture'] = Variable<String>(picture);
    return map;
  }

  QrPicturesCompanion toCompanion(bool nullToAbsent) {
    return QrPicturesCompanion(id: Value(id), picture: Value(picture));
  }

  factory QrPictureRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QrPictureRow(
      id: serializer.fromJson<int>(json['id']),
      picture: serializer.fromJson<String>(json['picture']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'picture': serializer.toJson<String>(picture),
    };
  }

  QrPictureRow copyWith({int? id, String? picture}) =>
      QrPictureRow(id: id ?? this.id, picture: picture ?? this.picture);
  QrPictureRow copyWithCompanion(QrPicturesCompanion data) {
    return QrPictureRow(
      id: data.id.present ? data.id.value : this.id,
      picture: data.picture.present ? data.picture.value : this.picture,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QrPictureRow(')
          ..write('id: $id, ')
          ..write('picture: $picture')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, picture);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QrPictureRow &&
          other.id == this.id &&
          other.picture == this.picture);
}

class QrPicturesCompanion extends UpdateCompanion<QrPictureRow> {
  final Value<int> id;
  final Value<String> picture;
  const QrPicturesCompanion({
    this.id = const Value.absent(),
    this.picture = const Value.absent(),
  });
  QrPicturesCompanion.insert({
    this.id = const Value.absent(),
    required String picture,
  }) : picture = Value(picture);
  static Insertable<QrPictureRow> custom({
    Expression<int>? id,
    Expression<String>? picture,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (picture != null) 'picture': picture,
    });
  }

  QrPicturesCompanion copyWith({Value<int>? id, Value<String>? picture}) {
    return QrPicturesCompanion(
      id: id ?? this.id,
      picture: picture ?? this.picture,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (picture.present) {
      map['picture'] = Variable<String>(picture.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QrPicturesCompanion(')
          ..write('id: $id, ')
          ..write('picture: $picture')
          ..write(')'))
        .toString();
  }
}

class $OnlineAccountsTable extends OnlineAccounts
    with TableInfo<$OnlineAccountsTable, OnlineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OnlineAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _savedHashMeta = const VerificationMeta(
    'savedHash',
  );
  @override
  late final GeneratedColumn<String> savedHash = GeneratedColumn<String>(
    'saved_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sendingHashMeta = const VerificationMeta(
    'sendingHash',
  );
  @override
  late final GeneratedColumn<String> sendingHash = GeneratedColumn<String>(
    'sending_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    token,
    revision,
    savedHash,
    sendingHash,
    savedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'online_accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<OnlineRow> instance, {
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
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('saved_hash')) {
      context.handle(
        _savedHashMeta,
        savedHash.isAcceptableOrUnknown(data['saved_hash']!, _savedHashMeta),
      );
    }
    if (data.containsKey('sending_hash')) {
      context.handle(
        _sendingHashMeta,
        sendingHash.isAcceptableOrUnknown(
          data['sending_hash']!,
          _sendingHashMeta,
        ),
      );
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OnlineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OnlineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      savedHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_hash'],
      )!,
      sendingHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sending_hash'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      ),
    );
  }

  @override
  $OnlineAccountsTable createAlias(String alias) {
    return $OnlineAccountsTable(attachedDatabase, alias);
  }
}

class OnlineRow extends DataClass implements Insertable<OnlineRow> {
  final int id;
  final String name;

  /// The signed-in session. Empty = signed out by the server: sign in again.
  final String token;

  /// The online save this browser's records last matched, and the
  /// fingerprint of those records. 0 and '' before the first save.
  final int revision;
  final String savedHash;

  /// The fingerprint of a save on its way, in case the answer never comes.
  final String sendingHash;
  final DateTime? savedAt;
  const OnlineRow({
    required this.id,
    required this.name,
    required this.token,
    required this.revision,
    required this.savedHash,
    required this.sendingHash,
    this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['token'] = Variable<String>(token);
    map['revision'] = Variable<int>(revision);
    map['saved_hash'] = Variable<String>(savedHash);
    map['sending_hash'] = Variable<String>(sendingHash);
    if (!nullToAbsent || savedAt != null) {
      map['saved_at'] = Variable<DateTime>(savedAt);
    }
    return map;
  }

  OnlineAccountsCompanion toCompanion(bool nullToAbsent) {
    return OnlineAccountsCompanion(
      id: Value(id),
      name: Value(name),
      token: Value(token),
      revision: Value(revision),
      savedHash: Value(savedHash),
      sendingHash: Value(sendingHash),
      savedAt: savedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(savedAt),
    );
  }

  factory OnlineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OnlineRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      token: serializer.fromJson<String>(json['token']),
      revision: serializer.fromJson<int>(json['revision']),
      savedHash: serializer.fromJson<String>(json['savedHash']),
      sendingHash: serializer.fromJson<String>(json['sendingHash']),
      savedAt: serializer.fromJson<DateTime?>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'token': serializer.toJson<String>(token),
      'revision': serializer.toJson<int>(revision),
      'savedHash': serializer.toJson<String>(savedHash),
      'sendingHash': serializer.toJson<String>(sendingHash),
      'savedAt': serializer.toJson<DateTime?>(savedAt),
    };
  }

  OnlineRow copyWith({
    int? id,
    String? name,
    String? token,
    int? revision,
    String? savedHash,
    String? sendingHash,
    Value<DateTime?> savedAt = const Value.absent(),
  }) => OnlineRow(
    id: id ?? this.id,
    name: name ?? this.name,
    token: token ?? this.token,
    revision: revision ?? this.revision,
    savedHash: savedHash ?? this.savedHash,
    sendingHash: sendingHash ?? this.sendingHash,
    savedAt: savedAt.present ? savedAt.value : this.savedAt,
  );
  OnlineRow copyWithCompanion(OnlineAccountsCompanion data) {
    return OnlineRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      token: data.token.present ? data.token.value : this.token,
      revision: data.revision.present ? data.revision.value : this.revision,
      savedHash: data.savedHash.present ? data.savedHash.value : this.savedHash,
      sendingHash: data.sendingHash.present
          ? data.sendingHash.value
          : this.sendingHash,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OnlineRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('token: $token, ')
          ..write('revision: $revision, ')
          ..write('savedHash: $savedHash, ')
          ..write('sendingHash: $sendingHash, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, token, revision, savedHash, sendingHash, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OnlineRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.token == this.token &&
          other.revision == this.revision &&
          other.savedHash == this.savedHash &&
          other.sendingHash == this.sendingHash &&
          other.savedAt == this.savedAt);
}

class OnlineAccountsCompanion extends UpdateCompanion<OnlineRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> token;
  final Value<int> revision;
  final Value<String> savedHash;
  final Value<String> sendingHash;
  final Value<DateTime?> savedAt;
  const OnlineAccountsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.token = const Value.absent(),
    this.revision = const Value.absent(),
    this.savedHash = const Value.absent(),
    this.sendingHash = const Value.absent(),
    this.savedAt = const Value.absent(),
  });
  OnlineAccountsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String token,
    this.revision = const Value.absent(),
    this.savedHash = const Value.absent(),
    this.sendingHash = const Value.absent(),
    this.savedAt = const Value.absent(),
  }) : name = Value(name),
       token = Value(token);
  static Insertable<OnlineRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? token,
    Expression<int>? revision,
    Expression<String>? savedHash,
    Expression<String>? sendingHash,
    Expression<DateTime>? savedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (token != null) 'token': token,
      if (revision != null) 'revision': revision,
      if (savedHash != null) 'saved_hash': savedHash,
      if (sendingHash != null) 'sending_hash': sendingHash,
      if (savedAt != null) 'saved_at': savedAt,
    });
  }

  OnlineAccountsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? token,
    Value<int>? revision,
    Value<String>? savedHash,
    Value<String>? sendingHash,
    Value<DateTime?>? savedAt,
  }) {
    return OnlineAccountsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      token: token ?? this.token,
      revision: revision ?? this.revision,
      savedHash: savedHash ?? this.savedHash,
      sendingHash: sendingHash ?? this.sendingHash,
      savedAt: savedAt ?? this.savedAt,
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
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (savedHash.present) {
      map['saved_hash'] = Variable<String>(savedHash.value);
    }
    if (sendingHash.present) {
      map['sending_hash'] = Variable<String>(sendingHash.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OnlineAccountsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('token: $token, ')
          ..write('revision: $revision, ')
          ..write('savedHash: $savedHash, ')
          ..write('sendingHash: $sendingHash, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $PlacesTable places = $PlacesTable(this);
  late final $StallNightsTable stallNights = $StallNightsTable(this);
  late final $StallsTable stalls = $StallsTable(this);
  late final $QrPaymentsTable qrPayments = $QrPaymentsTable(this);
  late final $StockBuysTable stockBuys = $StockBuysTable(this);
  late final $BillsTable bills = $BillsTable(this);
  late final $BillPeopleTable billPeople = $BillPeopleTable(this);
  late final $BillItemsTable billItems = $BillItemsTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $DeviceSettingsTable deviceSettings = $DeviceSettingsTable(this);
  late final $QrPicturesTable qrPictures = $QrPicturesTable(this);
  late final $OnlineAccountsTable onlineAccounts = $OnlineAccountsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    places,
    stallNights,
    stalls,
    qrPayments,
    stockBuys,
    bills,
    billPeople,
    billItems,
    transactions,
    deviceSettings,
    qrPictures,
    onlineAccounts,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bills',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bill_people', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bills',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bill_items', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ProfilesTableCreateCompanionBuilder =
    ProfilesCompanion Function({
      Value<int> id,
      Value<String> sellerName,
      Value<String> stallName,
      Value<String> product,
      Value<bool> stallSetUp,
      Value<bool> sample,
      Value<int?> ownDailyLimitSen,
      Value<int> salaryThresholdSen,
    });
typedef $$ProfilesTableUpdateCompanionBuilder =
    ProfilesCompanion Function({
      Value<int> id,
      Value<String> sellerName,
      Value<String> stallName,
      Value<String> product,
      Value<bool> stallSetUp,
      Value<bool> sample,
      Value<int?> ownDailyLimitSen,
      Value<int> salaryThresholdSen,
    });

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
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

  ColumnFilters<String> get sellerName => $composableBuilder(
    column: $table.sellerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stallName => $composableBuilder(
    column: $table.stallName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get product => $composableBuilder(
    column: $table.product,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get stallSetUp => $composableBuilder(
    column: $table.stallSetUp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sample => $composableBuilder(
    column: $table.sample,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ownDailyLimitSen => $composableBuilder(
    column: $table.ownDailyLimitSen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get salaryThresholdSen => $composableBuilder(
    column: $table.salaryThresholdSen,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get sellerName => $composableBuilder(
    column: $table.sellerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stallName => $composableBuilder(
    column: $table.stallName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get product => $composableBuilder(
    column: $table.product,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get stallSetUp => $composableBuilder(
    column: $table.stallSetUp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sample => $composableBuilder(
    column: $table.sample,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ownDailyLimitSen => $composableBuilder(
    column: $table.ownDailyLimitSen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get salaryThresholdSen => $composableBuilder(
    column: $table.salaryThresholdSen,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sellerName => $composableBuilder(
    column: $table.sellerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stallName =>
      $composableBuilder(column: $table.stallName, builder: (column) => column);

  GeneratedColumn<String> get product =>
      $composableBuilder(column: $table.product, builder: (column) => column);

  GeneratedColumn<bool> get stallSetUp => $composableBuilder(
    column: $table.stallSetUp,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get sample =>
      $composableBuilder(column: $table.sample, builder: (column) => column);

  GeneratedColumn<int> get ownDailyLimitSen => $composableBuilder(
    column: $table.ownDailyLimitSen,
    builder: (column) => column,
  );

  GeneratedColumn<int> get salaryThresholdSen => $composableBuilder(
    column: $table.salaryThresholdSen,
    builder: (column) => column,
  );
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          Profile,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (Profile, BaseReferences<_$AppDatabase, $ProfilesTable, Profile>),
          Profile,
          PrefetchHooks Function()
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sellerName = const Value.absent(),
                Value<String> stallName = const Value.absent(),
                Value<String> product = const Value.absent(),
                Value<bool> stallSetUp = const Value.absent(),
                Value<bool> sample = const Value.absent(),
                Value<int?> ownDailyLimitSen = const Value.absent(),
                Value<int> salaryThresholdSen = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                sellerName: sellerName,
                stallName: stallName,
                product: product,
                stallSetUp: stallSetUp,
                sample: sample,
                ownDailyLimitSen: ownDailyLimitSen,
                salaryThresholdSen: salaryThresholdSen,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sellerName = const Value.absent(),
                Value<String> stallName = const Value.absent(),
                Value<String> product = const Value.absent(),
                Value<bool> stallSetUp = const Value.absent(),
                Value<bool> sample = const Value.absent(),
                Value<int?> ownDailyLimitSen = const Value.absent(),
                Value<int> salaryThresholdSen = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                sellerName: sellerName,
                stallName: stallName,
                product: product,
                stallSetUp: stallSetUp,
                sample: sample,
                ownDailyLimitSen: ownDailyLimitSen,
                salaryThresholdSen: salaryThresholdSen,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, Profile>(table),
                  BaseReferences<_$AppDatabase, $ProfilesTable, Profile>(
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

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      Profile,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (Profile, BaseReferences<_$AppDatabase, $ProfilesTable, Profile>),
      Profile,
      PrefetchHooks Function()
    >;
typedef $$PlacesTableCreateCompanionBuilder =
    PlacesCompanion Function({
      Value<int> id,
      required String name,
      Value<int> feeSen,
      Value<int> days,
      Value<int?> closesAt,
      Value<bool> archived,
      Value<bool> sample,
    });
typedef $$PlacesTableUpdateCompanionBuilder =
    PlacesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> feeSen,
      Value<int> days,
      Value<int?> closesAt,
      Value<bool> archived,
      Value<bool> sample,
    });

final class $$PlacesTableReferences
    extends BaseReferences<_$AppDatabase, $PlacesTable, Place> {
  $$PlacesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StallsTable, List<Stall>> _stallsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.stalls,
    aliasName: 'places__id__stalls__place_id',
  );

  $$StallsTableProcessedTableManager get stallsRefs {
    final manager = $$StallsTableTableManager(
      $_db,
      $_db.stalls,
    ).filter((f) => f.placeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_stallsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlacesTableFilterComposer
    extends Composer<_$AppDatabase, $PlacesTable> {
  $$PlacesTableFilterComposer({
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

  ColumnFilters<int> get feeSen => $composableBuilder(
    column: $table.feeSen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get closesAt => $composableBuilder(
    column: $table.closesAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sample => $composableBuilder(
    column: $table.sample,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> stallsRefs(
    Expression<bool> Function($$StallsTableFilterComposer f) f,
  ) {
    final $$StallsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stalls,
      getReferencedColumn: (t) => t.placeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StallsTableFilterComposer(
            $db: $db,
            $table: $db.stalls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlacesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlacesTable> {
  $$PlacesTableOrderingComposer({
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

  ColumnOrderings<int> get feeSen => $composableBuilder(
    column: $table.feeSen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get closesAt => $composableBuilder(
    column: $table.closesAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sample => $composableBuilder(
    column: $table.sample,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlacesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlacesTable> {
  $$PlacesTableAnnotationComposer({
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

  GeneratedColumn<int> get feeSen =>
      $composableBuilder(column: $table.feeSen, builder: (column) => column);

  GeneratedColumn<int> get days =>
      $composableBuilder(column: $table.days, builder: (column) => column);

  GeneratedColumn<int> get closesAt =>
      $composableBuilder(column: $table.closesAt, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<bool> get sample =>
      $composableBuilder(column: $table.sample, builder: (column) => column);

  Expression<T> stallsRefs<T extends Object>(
    Expression<T> Function($$StallsTableAnnotationComposer a) f,
  ) {
    final $$StallsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stalls,
      getReferencedColumn: (t) => t.placeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StallsTableAnnotationComposer(
            $db: $db,
            $table: $db.stalls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlacesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlacesTable,
          Place,
          $$PlacesTableFilterComposer,
          $$PlacesTableOrderingComposer,
          $$PlacesTableAnnotationComposer,
          $$PlacesTableCreateCompanionBuilder,
          $$PlacesTableUpdateCompanionBuilder,
          (Place, $$PlacesTableReferences),
          Place,
          PrefetchHooks Function({bool stallsRefs})
        > {
  $$PlacesTableTableManager(_$AppDatabase db, $PlacesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlacesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlacesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlacesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> feeSen = const Value.absent(),
                Value<int> days = const Value.absent(),
                Value<int?> closesAt = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<bool> sample = const Value.absent(),
              }) => PlacesCompanion(
                id: id,
                name: name,
                feeSen: feeSen,
                days: days,
                closesAt: closesAt,
                archived: archived,
                sample: sample,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int> feeSen = const Value.absent(),
                Value<int> days = const Value.absent(),
                Value<int?> closesAt = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<bool> sample = const Value.absent(),
              }) => PlacesCompanion.insert(
                id: id,
                name: name,
                feeSen: feeSen,
                days: days,
                closesAt: closesAt,
                archived: archived,
                sample: sample,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlacesTable, Place>(table),
                  $$PlacesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({stallsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (stallsRefs) db.stalls],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (stallsRefs)
                    await $_getPrefetchedDataByColumns<
                      Place,
                      $PlacesTable,
                      Stall,
                      $StallsTable
                    >(
                      currentTable: table,
                      referencedTable: $$PlacesTableReferences._stallsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$PlacesTableReferences(db, table, p0).stallsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'place_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PlacesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlacesTable,
      Place,
      $$PlacesTableFilterComposer,
      $$PlacesTableOrderingComposer,
      $$PlacesTableAnnotationComposer,
      $$PlacesTableCreateCompanionBuilder,
      $$PlacesTableUpdateCompanionBuilder,
      (Place, $$PlacesTableReferences),
      Place,
      PrefetchHooks Function({bool stallsRefs})
    >;
typedef $$StallNightsTableCreateCompanionBuilder =
    StallNightsCompanion Function({
      required String night,
      Value<bool> resting,
      Value<bool> sample,
      Value<String> restReason,
      Value<String> tngPart,
      Value<int> tngSen,
      Value<int> rowid,
    });
typedef $$StallNightsTableUpdateCompanionBuilder =
    StallNightsCompanion Function({
      Value<String> night,
      Value<bool> resting,
      Value<bool> sample,
      Value<String> restReason,
      Value<String> tngPart,
      Value<int> tngSen,
      Value<int> rowid,
    });

class $$StallNightsTableFilterComposer
    extends Composer<_$AppDatabase, $StallNightsTable> {
  $$StallNightsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get night => $composableBuilder(
    column: $table.night,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get resting => $composableBuilder(
    column: $table.resting,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sample => $composableBuilder(
    column: $table.sample,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get restReason => $composableBuilder(
    column: $table.restReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tngPart => $composableBuilder(
    column: $table.tngPart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tngSen => $composableBuilder(
    column: $table.tngSen,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StallNightsTableOrderingComposer
    extends Composer<_$AppDatabase, $StallNightsTable> {
  $$StallNightsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get night => $composableBuilder(
    column: $table.night,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get resting => $composableBuilder(
    column: $table.resting,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sample => $composableBuilder(
    column: $table.sample,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get restReason => $composableBuilder(
    column: $table.restReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tngPart => $composableBuilder(
    column: $table.tngPart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tngSen => $composableBuilder(
    column: $table.tngSen,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StallNightsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StallNightsTable> {
  $$StallNightsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get night =>
      $composableBuilder(column: $table.night, builder: (column) => column);

  GeneratedColumn<bool> get resting =>
      $composableBuilder(column: $table.resting, builder: (column) => column);

  GeneratedColumn<bool> get sample =>
      $composableBuilder(column: $table.sample, builder: (column) => column);

  GeneratedColumn<String> get restReason => $composableBuilder(
    column: $table.restReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tngPart =>
      $composableBuilder(column: $table.tngPart, builder: (column) => column);

  GeneratedColumn<int> get tngSen =>
      $composableBuilder(column: $table.tngSen, builder: (column) => column);
}

class $$StallNightsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StallNightsTable,
          StallNight,
          $$StallNightsTableFilterComposer,
          $$StallNightsTableOrderingComposer,
          $$StallNightsTableAnnotationComposer,
          $$StallNightsTableCreateCompanionBuilder,
          $$StallNightsTableUpdateCompanionBuilder,
          (
            StallNight,
            BaseReferences<_$AppDatabase, $StallNightsTable, StallNight>,
          ),
          StallNight,
          PrefetchHooks Function()
        > {
  $$StallNightsTableTableManager(_$AppDatabase db, $StallNightsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StallNightsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StallNightsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StallNightsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> night = const Value.absent(),
                Value<bool> resting = const Value.absent(),
                Value<bool> sample = const Value.absent(),
                Value<String> restReason = const Value.absent(),
                Value<String> tngPart = const Value.absent(),
                Value<int> tngSen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StallNightsCompanion(
                night: night,
                resting: resting,
                sample: sample,
                restReason: restReason,
                tngPart: tngPart,
                tngSen: tngSen,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String night,
                Value<bool> resting = const Value.absent(),
                Value<bool> sample = const Value.absent(),
                Value<String> restReason = const Value.absent(),
                Value<String> tngPart = const Value.absent(),
                Value<int> tngSen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StallNightsCompanion.insert(
                night: night,
                resting: resting,
                sample: sample,
                restReason: restReason,
                tngPart: tngPart,
                tngSen: tngSen,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StallNightsTable, StallNight>(table),
                  BaseReferences<_$AppDatabase, $StallNightsTable, StallNight>(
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

typedef $$StallNightsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StallNightsTable,
      StallNight,
      $$StallNightsTableFilterComposer,
      $$StallNightsTableOrderingComposer,
      $$StallNightsTableAnnotationComposer,
      $$StallNightsTableCreateCompanionBuilder,
      $$StallNightsTableUpdateCompanionBuilder,
      (
        StallNight,
        BaseReferences<_$AppDatabase, $StallNightsTable, StallNight>,
      ),
      StallNight,
      PrefetchHooks Function()
    >;
typedef $$StallsTableCreateCompanionBuilder =
    StallsCompanion Function({
      Value<int> id,
      required String night,
      Value<int?> placeId,
      Value<String> runBy,
      required int floatStartSen,
      Value<int?> floatEndSen,
      Value<int> sold,
      Value<int> feeSen,
      Value<int> cashForSuppliesSen,
      Value<int> cashTakenSen,
      Value<int> goodsCostSen,
      Value<bool> feeFromBox,
      required DateTime startedAt,
      Value<DateTime?> packedAt,
      Value<bool> sample,
    });
typedef $$StallsTableUpdateCompanionBuilder =
    StallsCompanion Function({
      Value<int> id,
      Value<String> night,
      Value<int?> placeId,
      Value<String> runBy,
      Value<int> floatStartSen,
      Value<int?> floatEndSen,
      Value<int> sold,
      Value<int> feeSen,
      Value<int> cashForSuppliesSen,
      Value<int> cashTakenSen,
      Value<int> goodsCostSen,
      Value<bool> feeFromBox,
      Value<DateTime> startedAt,
      Value<DateTime?> packedAt,
      Value<bool> sample,
    });

final class $$StallsTableReferences
    extends BaseReferences<_$AppDatabase, $StallsTable, Stall> {
  $$StallsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PlacesTable _placeIdTable(_$AppDatabase db) =>
      db.places.createAlias('stalls__place_id__places__id');

  $$PlacesTableProcessedTableManager? get placeId {
    final $_column = $_itemColumn<int>('place_id');
    if ($_column == null) return null;
    final manager = $$PlacesTableTableManager(
      $_db,
      $_db.places,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_placeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StallsTableFilterComposer
    extends Composer<_$AppDatabase, $StallsTable> {
  $$StallsTableFilterComposer({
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

  ColumnFilters<String> get night => $composableBuilder(
    column: $table.night,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get runBy => $composableBuilder(
    column: $table.runBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get floatStartSen => $composableBuilder(
    column: $table.floatStartSen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get floatEndSen => $composableBuilder(
    column: $table.floatEndSen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sold => $composableBuilder(
    column: $table.sold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feeSen => $composableBuilder(
    column: $table.feeSen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cashForSuppliesSen => $composableBuilder(
    column: $table.cashForSuppliesSen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cashTakenSen => $composableBuilder(
    column: $table.cashTakenSen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get goodsCostSen => $composableBuilder(
    column: $table.goodsCostSen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get feeFromBox => $composableBuilder(
    column: $table.feeFromBox,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get packedAt => $composableBuilder(
    column: $table.packedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sample => $composableBuilder(
    column: $table.sample,
    builder: (column) => ColumnFilters(column),
  );

  $$PlacesTableFilterComposer get placeId {
    final $$PlacesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.placeId,
      referencedTable: $db.places,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacesTableFilterComposer(
            $db: $db,
            $table: $db.places,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StallsTableOrderingComposer
    extends Composer<_$AppDatabase, $StallsTable> {
  $$StallsTableOrderingComposer({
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

  ColumnOrderings<String> get night => $composableBuilder(
    column: $table.night,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get runBy => $composableBuilder(
    column: $table.runBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get floatStartSen => $composableBuilder(
    column: $table.floatStartSen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get floatEndSen => $composableBuilder(
    column: $table.floatEndSen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sold => $composableBuilder(
    column: $table.sold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feeSen => $composableBuilder(
    column: $table.feeSen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashForSuppliesSen => $composableBuilder(
    column: $table.cashForSuppliesSen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashTakenSen => $composableBuilder(
    column: $table.cashTakenSen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get goodsCostSen => $composableBuilder(
    column: $table.goodsCostSen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get feeFromBox => $composableBuilder(
    column: $table.feeFromBox,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get packedAt => $composableBuilder(
    column: $table.packedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sample => $composableBuilder(
    column: $table.sample,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlacesTableOrderingComposer get placeId {
    final $$PlacesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.placeId,
      referencedTable: $db.places,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacesTableOrderingComposer(
            $db: $db,
            $table: $db.places,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StallsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StallsTable> {
  $$StallsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get night =>
      $composableBuilder(column: $table.night, builder: (column) => column);

  GeneratedColumn<String> get runBy =>
      $composableBuilder(column: $table.runBy, builder: (column) => column);

  GeneratedColumn<int> get floatStartSen => $composableBuilder(
    column: $table.floatStartSen,
    builder: (column) => column,
  );

  GeneratedColumn<int> get floatEndSen => $composableBuilder(
    column: $table.floatEndSen,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sold =>
      $composableBuilder(column: $table.sold, builder: (column) => column);

  GeneratedColumn<int> get feeSen =>
      $composableBuilder(column: $table.feeSen, builder: (column) => column);

  GeneratedColumn<int> get cashForSuppliesSen => $composableBuilder(
    column: $table.cashForSuppliesSen,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cashTakenSen => $composableBuilder(
    column: $table.cashTakenSen,
    builder: (column) => column,
  );

  GeneratedColumn<int> get goodsCostSen => $composableBuilder(
    column: $table.goodsCostSen,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get feeFromBox => $composableBuilder(
    column: $table.feeFromBox,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get packedAt =>
      $composableBuilder(column: $table.packedAt, builder: (column) => column);

  GeneratedColumn<bool> get sample =>
      $composableBuilder(column: $table.sample, builder: (column) => column);

  $$PlacesTableAnnotationComposer get placeId {
    final $$PlacesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.placeId,
      referencedTable: $db.places,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacesTableAnnotationComposer(
            $db: $db,
            $table: $db.places,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StallsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StallsTable,
          Stall,
          $$StallsTableFilterComposer,
          $$StallsTableOrderingComposer,
          $$StallsTableAnnotationComposer,
          $$StallsTableCreateCompanionBuilder,
          $$StallsTableUpdateCompanionBuilder,
          (Stall, $$StallsTableReferences),
          Stall,
          PrefetchHooks Function({bool placeId})
        > {
  $$StallsTableTableManager(_$AppDatabase db, $StallsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StallsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StallsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StallsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> night = const Value.absent(),
                Value<int?> placeId = const Value.absent(),
                Value<String> runBy = const Value.absent(),
                Value<int> floatStartSen = const Value.absent(),
                Value<int?> floatEndSen = const Value.absent(),
                Value<int> sold = const Value.absent(),
                Value<int> feeSen = const Value.absent(),
                Value<int> cashForSuppliesSen = const Value.absent(),
                Value<int> cashTakenSen = const Value.absent(),
                Value<int> goodsCostSen = const Value.absent(),
                Value<bool> feeFromBox = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> packedAt = const Value.absent(),
                Value<bool> sample = const Value.absent(),
              }) => StallsCompanion(
                id: id,
                night: night,
                placeId: placeId,
                runBy: runBy,
                floatStartSen: floatStartSen,
                floatEndSen: floatEndSen,
                sold: sold,
                feeSen: feeSen,
                cashForSuppliesSen: cashForSuppliesSen,
                cashTakenSen: cashTakenSen,
                goodsCostSen: goodsCostSen,
                feeFromBox: feeFromBox,
                startedAt: startedAt,
                packedAt: packedAt,
                sample: sample,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String night,
                Value<int?> placeId = const Value.absent(),
                Value<String> runBy = const Value.absent(),
                required int floatStartSen,
                Value<int?> floatEndSen = const Value.absent(),
                Value<int> sold = const Value.absent(),
                Value<int> feeSen = const Value.absent(),
                Value<int> cashForSuppliesSen = const Value.absent(),
                Value<int> cashTakenSen = const Value.absent(),
                Value<int> goodsCostSen = const Value.absent(),
                Value<bool> feeFromBox = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> packedAt = const Value.absent(),
                Value<bool> sample = const Value.absent(),
              }) => StallsCompanion.insert(
                id: id,
                night: night,
                placeId: placeId,
                runBy: runBy,
                floatStartSen: floatStartSen,
                floatEndSen: floatEndSen,
                sold: sold,
                feeSen: feeSen,
                cashForSuppliesSen: cashForSuppliesSen,
                cashTakenSen: cashTakenSen,
                goodsCostSen: goodsCostSen,
                feeFromBox: feeFromBox,
                startedAt: startedAt,
                packedAt: packedAt,
                sample: sample,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StallsTable, Stall>(table),
                  $$StallsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({placeId = false}) {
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
                    if (placeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.placeId,
                                referencedTable: $$StallsTableReferences
                                    ._placeIdTable(db),
                                referencedColumn: $$StallsTableReferences
                                    ._placeIdTable(db)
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

typedef $$StallsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StallsTable,
      Stall,
      $$StallsTableFilterComposer,
      $$StallsTableOrderingComposer,
      $$StallsTableAnnotationComposer,
      $$StallsTableCreateCompanionBuilder,
      $$StallsTableUpdateCompanionBuilder,
      (Stall, $$StallsTableReferences),
      Stall,
      PrefetchHooks Function({bool placeId})
    >;
typedef $$QrPaymentsTableCreateCompanionBuilder =
    QrPaymentsCompanion Function({
      Value<int> id,
      required DateTime at,
      required String night,
      Value<String> description,
      required int sen,
      required bool moneyIn,
      required String source,
      Value<String> guess,
      Value<String> guessReason,
      Value<String?> decision,
      Value<bool> sample,
      Value<int?> txId,
      Value<bool> hasTime,
    });
typedef $$QrPaymentsTableUpdateCompanionBuilder =
    QrPaymentsCompanion Function({
      Value<int> id,
      Value<DateTime> at,
      Value<String> night,
      Value<String> description,
      Value<int> sen,
      Value<bool> moneyIn,
      Value<String> source,
      Value<String> guess,
      Value<String> guessReason,
      Value<String?> decision,
      Value<bool> sample,
      Value<int?> txId,
      Value<bool> hasTime,
    });

class $$QrPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $QrPaymentsTable> {
  $$QrPaymentsTableFilterComposer({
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

  ColumnFilters<String> get night => $composableBuilder(
    column: $table.night,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sen => $composableBuilder(
    column: $table.sen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get moneyIn => $composableBuilder(
    column: $table.moneyIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get guess => $composableBuilder(
    column: $table.guess,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get guessReason => $composableBuilder(
    column: $table.guessReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decision => $composableBuilder(
    column: $table.decision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sample => $composableBuilder(
    column: $table.sample,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get txId => $composableBuilder(
    column: $table.txId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasTime => $composableBuilder(
    column: $table.hasTime,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QrPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $QrPaymentsTable> {
  $$QrPaymentsTableOrderingComposer({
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

  ColumnOrderings<String> get night => $composableBuilder(
    column: $table.night,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sen => $composableBuilder(
    column: $table.sen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get moneyIn => $composableBuilder(
    column: $table.moneyIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get guess => $composableBuilder(
    column: $table.guess,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get guessReason => $composableBuilder(
    column: $table.guessReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decision => $composableBuilder(
    column: $table.decision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sample => $composableBuilder(
    column: $table.sample,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get txId => $composableBuilder(
    column: $table.txId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasTime => $composableBuilder(
    column: $table.hasTime,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QrPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QrPaymentsTable> {
  $$QrPaymentsTableAnnotationComposer({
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

  GeneratedColumn<String> get night =>
      $composableBuilder(column: $table.night, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sen =>
      $composableBuilder(column: $table.sen, builder: (column) => column);

  GeneratedColumn<bool> get moneyIn =>
      $composableBuilder(column: $table.moneyIn, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get guess =>
      $composableBuilder(column: $table.guess, builder: (column) => column);

  GeneratedColumn<String> get guessReason => $composableBuilder(
    column: $table.guessReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get decision =>
      $composableBuilder(column: $table.decision, builder: (column) => column);

  GeneratedColumn<bool> get sample =>
      $composableBuilder(column: $table.sample, builder: (column) => column);

  GeneratedColumn<int> get txId =>
      $composableBuilder(column: $table.txId, builder: (column) => column);

  GeneratedColumn<bool> get hasTime =>
      $composableBuilder(column: $table.hasTime, builder: (column) => column);
}

class $$QrPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QrPaymentsTable,
          QrPayment,
          $$QrPaymentsTableFilterComposer,
          $$QrPaymentsTableOrderingComposer,
          $$QrPaymentsTableAnnotationComposer,
          $$QrPaymentsTableCreateCompanionBuilder,
          $$QrPaymentsTableUpdateCompanionBuilder,
          (
            QrPayment,
            BaseReferences<_$AppDatabase, $QrPaymentsTable, QrPayment>,
          ),
          QrPayment,
          PrefetchHooks Function()
        > {
  $$QrPaymentsTableTableManager(_$AppDatabase db, $QrPaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QrPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QrPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QrPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> night = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> sen = const Value.absent(),
                Value<bool> moneyIn = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> guess = const Value.absent(),
                Value<String> guessReason = const Value.absent(),
                Value<String?> decision = const Value.absent(),
                Value<bool> sample = const Value.absent(),
                Value<int?> txId = const Value.absent(),
                Value<bool> hasTime = const Value.absent(),
              }) => QrPaymentsCompanion(
                id: id,
                at: at,
                night: night,
                description: description,
                sen: sen,
                moneyIn: moneyIn,
                source: source,
                guess: guess,
                guessReason: guessReason,
                decision: decision,
                sample: sample,
                txId: txId,
                hasTime: hasTime,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime at,
                required String night,
                Value<String> description = const Value.absent(),
                required int sen,
                required bool moneyIn,
                required String source,
                Value<String> guess = const Value.absent(),
                Value<String> guessReason = const Value.absent(),
                Value<String?> decision = const Value.absent(),
                Value<bool> sample = const Value.absent(),
                Value<int?> txId = const Value.absent(),
                Value<bool> hasTime = const Value.absent(),
              }) => QrPaymentsCompanion.insert(
                id: id,
                at: at,
                night: night,
                description: description,
                sen: sen,
                moneyIn: moneyIn,
                source: source,
                guess: guess,
                guessReason: guessReason,
                decision: decision,
                sample: sample,
                txId: txId,
                hasTime: hasTime,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QrPaymentsTable, QrPayment>(table),
                  BaseReferences<_$AppDatabase, $QrPaymentsTable, QrPayment>(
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

typedef $$QrPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QrPaymentsTable,
      QrPayment,
      $$QrPaymentsTableFilterComposer,
      $$QrPaymentsTableOrderingComposer,
      $$QrPaymentsTableAnnotationComposer,
      $$QrPaymentsTableCreateCompanionBuilder,
      $$QrPaymentsTableUpdateCompanionBuilder,
      (QrPayment, BaseReferences<_$AppDatabase, $QrPaymentsTable, QrPayment>),
      QrPayment,
      PrefetchHooks Function()
    >;
typedef $$StockBuysTableCreateCompanionBuilder =
    StockBuysCompanion Function({
      Value<int> id,
      required String name,
      required String bought,
      required int costSen,
      required int nights,
      Value<bool> sample,
    });
typedef $$StockBuysTableUpdateCompanionBuilder =
    StockBuysCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> bought,
      Value<int> costSen,
      Value<int> nights,
      Value<bool> sample,
    });

class $$StockBuysTableFilterComposer
    extends Composer<_$AppDatabase, $StockBuysTable> {
  $$StockBuysTableFilterComposer({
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

  ColumnFilters<String> get bought => $composableBuilder(
    column: $table.bought,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costSen => $composableBuilder(
    column: $table.costSen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nights => $composableBuilder(
    column: $table.nights,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sample => $composableBuilder(
    column: $table.sample,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StockBuysTableOrderingComposer
    extends Composer<_$AppDatabase, $StockBuysTable> {
  $$StockBuysTableOrderingComposer({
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

  ColumnOrderings<String> get bought => $composableBuilder(
    column: $table.bought,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costSen => $composableBuilder(
    column: $table.costSen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nights => $composableBuilder(
    column: $table.nights,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sample => $composableBuilder(
    column: $table.sample,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StockBuysTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockBuysTable> {
  $$StockBuysTableAnnotationComposer({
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

  GeneratedColumn<String> get bought =>
      $composableBuilder(column: $table.bought, builder: (column) => column);

  GeneratedColumn<int> get costSen =>
      $composableBuilder(column: $table.costSen, builder: (column) => column);

  GeneratedColumn<int> get nights =>
      $composableBuilder(column: $table.nights, builder: (column) => column);

  GeneratedColumn<bool> get sample =>
      $composableBuilder(column: $table.sample, builder: (column) => column);
}

class $$StockBuysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockBuysTable,
          StockRow,
          $$StockBuysTableFilterComposer,
          $$StockBuysTableOrderingComposer,
          $$StockBuysTableAnnotationComposer,
          $$StockBuysTableCreateCompanionBuilder,
          $$StockBuysTableUpdateCompanionBuilder,
          (StockRow, BaseReferences<_$AppDatabase, $StockBuysTable, StockRow>),
          StockRow,
          PrefetchHooks Function()
        > {
  $$StockBuysTableTableManager(_$AppDatabase db, $StockBuysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockBuysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockBuysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockBuysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> bought = const Value.absent(),
                Value<int> costSen = const Value.absent(),
                Value<int> nights = const Value.absent(),
                Value<bool> sample = const Value.absent(),
              }) => StockBuysCompanion(
                id: id,
                name: name,
                bought: bought,
                costSen: costSen,
                nights: nights,
                sample: sample,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String bought,
                required int costSen,
                required int nights,
                Value<bool> sample = const Value.absent(),
              }) => StockBuysCompanion.insert(
                id: id,
                name: name,
                bought: bought,
                costSen: costSen,
                nights: nights,
                sample: sample,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StockBuysTable, StockRow>(table),
                  BaseReferences<_$AppDatabase, $StockBuysTable, StockRow>(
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

typedef $$StockBuysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockBuysTable,
      StockRow,
      $$StockBuysTableFilterComposer,
      $$StockBuysTableOrderingComposer,
      $$StockBuysTableAnnotationComposer,
      $$StockBuysTableCreateCompanionBuilder,
      $$StockBuysTableUpdateCompanionBuilder,
      (StockRow, BaseReferences<_$AppDatabase, $StockBuysTable, StockRow>),
      StockRow,
      PrefetchHooks Function()
    >;
typedef $$BillsTableCreateCompanionBuilder =
    BillsCompanion Function({
      Value<int> id,
      required String title,
      required String date,
      required int foodSen,
      Value<int> serviceSen,
      Value<int> sstSen,
      Value<int?> receiptTotalSen,
      required DateTime createdAt,
    });
typedef $$BillsTableUpdateCompanionBuilder =
    BillsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> date,
      Value<int> foodSen,
      Value<int> serviceSen,
      Value<int> sstSen,
      Value<int?> receiptTotalSen,
      Value<DateTime> createdAt,
    });

final class $$BillsTableReferences
    extends BaseReferences<_$AppDatabase, $BillsTable, BillRow> {
  $$BillsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BillPeopleTable, List<BillPersonRow>>
  _billPeopleRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.billPeople,
    aliasName: 'bills__id__bill_people__bill_id',
  );

  $$BillPeopleTableProcessedTableManager get billPeopleRefs {
    final manager = $$BillPeopleTableTableManager(
      $_db,
      $_db.billPeople,
    ).filter((f) => f.billId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_billPeopleRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BillItemsTable, List<BillItemRow>>
  _billItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.billItems,
    aliasName: 'bills__id__bill_items__bill_id',
  );

  $$BillItemsTableProcessedTableManager get billItemsRefs {
    final manager = $$BillItemsTableTableManager(
      $_db,
      $_db.billItems,
    ).filter((f) => f.billId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_billItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BillsTableFilterComposer extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get foodSen => $composableBuilder(
    column: $table.foodSen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serviceSen => $composableBuilder(
    column: $table.serviceSen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sstSen => $composableBuilder(
    column: $table.sstSen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receiptTotalSen => $composableBuilder(
    column: $table.receiptTotalSen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> billPeopleRefs(
    Expression<bool> Function($$BillPeopleTableFilterComposer f) f,
  ) {
    final $$BillPeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billPeople,
      getReferencedColumn: (t) => t.billId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillPeopleTableFilterComposer(
            $db: $db,
            $table: $db.billPeople,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> billItemsRefs(
    Expression<bool> Function($$BillItemsTableFilterComposer f) f,
  ) {
    final $$BillItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billItems,
      getReferencedColumn: (t) => t.billId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillItemsTableFilterComposer(
            $db: $db,
            $table: $db.billItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BillsTableOrderingComposer
    extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get foodSen => $composableBuilder(
    column: $table.foodSen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serviceSen => $composableBuilder(
    column: $table.serviceSen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sstSen => $composableBuilder(
    column: $table.sstSen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receiptTotalSen => $composableBuilder(
    column: $table.receiptTotalSen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableAnnotationComposer({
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

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get foodSen =>
      $composableBuilder(column: $table.foodSen, builder: (column) => column);

  GeneratedColumn<int> get serviceSen => $composableBuilder(
    column: $table.serviceSen,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sstSen =>
      $composableBuilder(column: $table.sstSen, builder: (column) => column);

  GeneratedColumn<int> get receiptTotalSen => $composableBuilder(
    column: $table.receiptTotalSen,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> billPeopleRefs<T extends Object>(
    Expression<T> Function($$BillPeopleTableAnnotationComposer a) f,
  ) {
    final $$BillPeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billPeople,
      getReferencedColumn: (t) => t.billId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillPeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.billPeople,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> billItemsRefs<T extends Object>(
    Expression<T> Function($$BillItemsTableAnnotationComposer a) f,
  ) {
    final $$BillItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billItems,
      getReferencedColumn: (t) => t.billId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.billItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BillsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillsTable,
          BillRow,
          $$BillsTableFilterComposer,
          $$BillsTableOrderingComposer,
          $$BillsTableAnnotationComposer,
          $$BillsTableCreateCompanionBuilder,
          $$BillsTableUpdateCompanionBuilder,
          (BillRow, $$BillsTableReferences),
          BillRow,
          PrefetchHooks Function({bool billPeopleRefs, bool billItemsRefs})
        > {
  $$BillsTableTableManager(_$AppDatabase db, $BillsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> foodSen = const Value.absent(),
                Value<int> serviceSen = const Value.absent(),
                Value<int> sstSen = const Value.absent(),
                Value<int?> receiptTotalSen = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BillsCompanion(
                id: id,
                title: title,
                date: date,
                foodSen: foodSen,
                serviceSen: serviceSen,
                sstSen: sstSen,
                receiptTotalSen: receiptTotalSen,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String date,
                required int foodSen,
                Value<int> serviceSen = const Value.absent(),
                Value<int> sstSen = const Value.absent(),
                Value<int?> receiptTotalSen = const Value.absent(),
                required DateTime createdAt,
              }) => BillsCompanion.insert(
                id: id,
                title: title,
                date: date,
                foodSen: foodSen,
                serviceSen: serviceSen,
                sstSen: sstSen,
                receiptTotalSen: receiptTotalSen,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillsTable, BillRow>(table),
                  $$BillsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({billPeopleRefs = false, billItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (billPeopleRefs) db.billPeople,
                    if (billItemsRefs) db.billItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (billPeopleRefs)
                        await $_getPrefetchedDataByColumns<
                          BillRow,
                          $BillsTable,
                          BillPersonRow,
                          $BillPeopleTable
                        >(
                          currentTable: table,
                          referencedTable: $$BillsTableReferences
                              ._billPeopleRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BillsTableReferences(
                                db,
                                table,
                                p0,
                              ).billPeopleRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bill_id',
                          typedResults: items,
                        ),
                      if (billItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          BillRow,
                          $BillsTable,
                          BillItemRow,
                          $BillItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BillsTableReferences
                              ._billItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BillsTableReferences(
                                db,
                                table,
                                p0,
                              ).billItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bill_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BillsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillsTable,
      BillRow,
      $$BillsTableFilterComposer,
      $$BillsTableOrderingComposer,
      $$BillsTableAnnotationComposer,
      $$BillsTableCreateCompanionBuilder,
      $$BillsTableUpdateCompanionBuilder,
      (BillRow, $$BillsTableReferences),
      BillRow,
      PrefetchHooks Function({bool billPeopleRefs, bool billItemsRefs})
    >;
typedef $$BillPeopleTableCreateCompanionBuilder =
    BillPeopleCompanion Function({
      Value<int> id,
      required int billId,
      required int position,
      required String name,
      Value<bool> isMe,
      Value<bool> isPayer,
      required int shareSen,
      Value<String> working,
      Value<bool> paid,
    });
typedef $$BillPeopleTableUpdateCompanionBuilder =
    BillPeopleCompanion Function({
      Value<int> id,
      Value<int> billId,
      Value<int> position,
      Value<String> name,
      Value<bool> isMe,
      Value<bool> isPayer,
      Value<int> shareSen,
      Value<String> working,
      Value<bool> paid,
    });

final class $$BillPeopleTableReferences
    extends BaseReferences<_$AppDatabase, $BillPeopleTable, BillPersonRow> {
  $$BillPeopleTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BillsTable _billIdTable(_$AppDatabase db) =>
      db.bills.createAlias('bill_people__bill_id__bills__id');

  $$BillsTableProcessedTableManager get billId {
    final $_column = $_itemColumn<int>('bill_id')!;

    final manager = $$BillsTableTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_billIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BillPeopleTableFilterComposer
    extends Composer<_$AppDatabase, $BillPeopleTable> {
  $$BillPeopleTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMe => $composableBuilder(
    column: $table.isMe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPayer => $composableBuilder(
    column: $table.isPayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shareSen => $composableBuilder(
    column: $table.shareSen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get working => $composableBuilder(
    column: $table.working,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get paid => $composableBuilder(
    column: $table.paid,
    builder: (column) => ColumnFilters(column),
  );

  $$BillsTableFilterComposer get billId {
    final $$BillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillPeopleTableOrderingComposer
    extends Composer<_$AppDatabase, $BillPeopleTable> {
  $$BillPeopleTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMe => $composableBuilder(
    column: $table.isMe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPayer => $composableBuilder(
    column: $table.isPayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shareSen => $composableBuilder(
    column: $table.shareSen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get working => $composableBuilder(
    column: $table.working,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get paid => $composableBuilder(
    column: $table.paid,
    builder: (column) => ColumnOrderings(column),
  );

  $$BillsTableOrderingComposer get billId {
    final $$BillsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableOrderingComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillPeopleTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillPeopleTable> {
  $$BillPeopleTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isMe =>
      $composableBuilder(column: $table.isMe, builder: (column) => column);

  GeneratedColumn<bool> get isPayer =>
      $composableBuilder(column: $table.isPayer, builder: (column) => column);

  GeneratedColumn<int> get shareSen =>
      $composableBuilder(column: $table.shareSen, builder: (column) => column);

  GeneratedColumn<String> get working =>
      $composableBuilder(column: $table.working, builder: (column) => column);

  GeneratedColumn<bool> get paid =>
      $composableBuilder(column: $table.paid, builder: (column) => column);

  $$BillsTableAnnotationComposer get billId {
    final $$BillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillPeopleTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillPeopleTable,
          BillPersonRow,
          $$BillPeopleTableFilterComposer,
          $$BillPeopleTableOrderingComposer,
          $$BillPeopleTableAnnotationComposer,
          $$BillPeopleTableCreateCompanionBuilder,
          $$BillPeopleTableUpdateCompanionBuilder,
          (BillPersonRow, $$BillPeopleTableReferences),
          BillPersonRow,
          PrefetchHooks Function({bool billId})
        > {
  $$BillPeopleTableTableManager(_$AppDatabase db, $BillPeopleTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillPeopleTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillPeopleTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillPeopleTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> billId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isMe = const Value.absent(),
                Value<bool> isPayer = const Value.absent(),
                Value<int> shareSen = const Value.absent(),
                Value<String> working = const Value.absent(),
                Value<bool> paid = const Value.absent(),
              }) => BillPeopleCompanion(
                id: id,
                billId: billId,
                position: position,
                name: name,
                isMe: isMe,
                isPayer: isPayer,
                shareSen: shareSen,
                working: working,
                paid: paid,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int billId,
                required int position,
                required String name,
                Value<bool> isMe = const Value.absent(),
                Value<bool> isPayer = const Value.absent(),
                required int shareSen,
                Value<String> working = const Value.absent(),
                Value<bool> paid = const Value.absent(),
              }) => BillPeopleCompanion.insert(
                id: id,
                billId: billId,
                position: position,
                name: name,
                isMe: isMe,
                isPayer: isPayer,
                shareSen: shareSen,
                working: working,
                paid: paid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillPeopleTable, BillPersonRow>(table),
                  $$BillPeopleTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({billId = false}) {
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
                    if (billId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.billId,
                                referencedTable: $$BillPeopleTableReferences
                                    ._billIdTable(db),
                                referencedColumn: $$BillPeopleTableReferences
                                    ._billIdTable(db)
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

typedef $$BillPeopleTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillPeopleTable,
      BillPersonRow,
      $$BillPeopleTableFilterComposer,
      $$BillPeopleTableOrderingComposer,
      $$BillPeopleTableAnnotationComposer,
      $$BillPeopleTableCreateCompanionBuilder,
      $$BillPeopleTableUpdateCompanionBuilder,
      (BillPersonRow, $$BillPeopleTableReferences),
      BillPersonRow,
      PrefetchHooks Function({bool billId})
    >;
typedef $$BillItemsTableCreateCompanionBuilder =
    BillItemsCompanion Function({
      Value<int> id,
      required int billId,
      required int position,
      required String name,
      required int priceSen,
      required int qty,
      Value<bool> shared,
      Value<String> taps,
    });
typedef $$BillItemsTableUpdateCompanionBuilder =
    BillItemsCompanion Function({
      Value<int> id,
      Value<int> billId,
      Value<int> position,
      Value<String> name,
      Value<int> priceSen,
      Value<int> qty,
      Value<bool> shared,
      Value<String> taps,
    });

final class $$BillItemsTableReferences
    extends BaseReferences<_$AppDatabase, $BillItemsTable, BillItemRow> {
  $$BillItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BillsTable _billIdTable(_$AppDatabase db) =>
      db.bills.createAlias('bill_items__bill_id__bills__id');

  $$BillsTableProcessedTableManager get billId {
    final $_column = $_itemColumn<int>('bill_id')!;

    final manager = $$BillsTableTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_billIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BillItemsTableFilterComposer
    extends Composer<_$AppDatabase, $BillItemsTable> {
  $$BillItemsTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceSen => $composableBuilder(
    column: $table.priceSen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get shared => $composableBuilder(
    column: $table.shared,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taps => $composableBuilder(
    column: $table.taps,
    builder: (column) => ColumnFilters(column),
  );

  $$BillsTableFilterComposer get billId {
    final $$BillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $BillItemsTable> {
  $$BillItemsTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceSen => $composableBuilder(
    column: $table.priceSen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get shared => $composableBuilder(
    column: $table.shared,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taps => $composableBuilder(
    column: $table.taps,
    builder: (column) => ColumnOrderings(column),
  );

  $$BillsTableOrderingComposer get billId {
    final $$BillsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableOrderingComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillItemsTable> {
  $$BillItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get priceSen =>
      $composableBuilder(column: $table.priceSen, builder: (column) => column);

  GeneratedColumn<int> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<bool> get shared =>
      $composableBuilder(column: $table.shared, builder: (column) => column);

  GeneratedColumn<String> get taps =>
      $composableBuilder(column: $table.taps, builder: (column) => column);

  $$BillsTableAnnotationComposer get billId {
    final $$BillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillItemsTable,
          BillItemRow,
          $$BillItemsTableFilterComposer,
          $$BillItemsTableOrderingComposer,
          $$BillItemsTableAnnotationComposer,
          $$BillItemsTableCreateCompanionBuilder,
          $$BillItemsTableUpdateCompanionBuilder,
          (BillItemRow, $$BillItemsTableReferences),
          BillItemRow,
          PrefetchHooks Function({bool billId})
        > {
  $$BillItemsTableTableManager(_$AppDatabase db, $BillItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> billId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> priceSen = const Value.absent(),
                Value<int> qty = const Value.absent(),
                Value<bool> shared = const Value.absent(),
                Value<String> taps = const Value.absent(),
              }) => BillItemsCompanion(
                id: id,
                billId: billId,
                position: position,
                name: name,
                priceSen: priceSen,
                qty: qty,
                shared: shared,
                taps: taps,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int billId,
                required int position,
                required String name,
                required int priceSen,
                required int qty,
                Value<bool> shared = const Value.absent(),
                Value<String> taps = const Value.absent(),
              }) => BillItemsCompanion.insert(
                id: id,
                billId: billId,
                position: position,
                name: name,
                priceSen: priceSen,
                qty: qty,
                shared: shared,
                taps: taps,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillItemsTable, BillItemRow>(table),
                  $$BillItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({billId = false}) {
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
                    if (billId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.billId,
                                referencedTable: $$BillItemsTableReferences
                                    ._billIdTable(db),
                                referencedColumn: $$BillItemsTableReferences
                                    ._billIdTable(db)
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

typedef $$BillItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillItemsTable,
      BillItemRow,
      $$BillItemsTableFilterComposer,
      $$BillItemsTableOrderingComposer,
      $$BillItemsTableAnnotationComposer,
      $$BillItemsTableCreateCompanionBuilder,
      $$BillItemsTableUpdateCompanionBuilder,
      (BillItemRow, $$BillItemsTableReferences),
      BillItemRow,
      PrefetchHooks Function({bool billId})
    >;
typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      Value<int> id,
      required String date,
      required String description,
      required int sen,
      required bool moneyIn,
      required String category,
      Value<String> bank,
      required String source,
      Value<bool> leftOut,
      Value<bool> sample,
      required DateTime createdAt,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<int> id,
      Value<String> date,
      Value<String> description,
      Value<int> sen,
      Value<bool> moneyIn,
      Value<String> category,
      Value<String> bank,
      Value<String> source,
      Value<bool> leftOut,
      Value<bool> sample,
      Value<DateTime> createdAt,
    });

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sen => $composableBuilder(
    column: $table.sen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get moneyIn => $composableBuilder(
    column: $table.moneyIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get leftOut => $composableBuilder(
    column: $table.leftOut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sample => $composableBuilder(
    column: $table.sample,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sen => $composableBuilder(
    column: $table.sen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get moneyIn => $composableBuilder(
    column: $table.moneyIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get leftOut => $composableBuilder(
    column: $table.leftOut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sample => $composableBuilder(
    column: $table.sample,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sen =>
      $composableBuilder(column: $table.sen, builder: (column) => column);

  GeneratedColumn<bool> get moneyIn =>
      $composableBuilder(column: $table.moneyIn, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get leftOut =>
      $composableBuilder(column: $table.leftOut, builder: (column) => column);

  GeneratedColumn<bool> get sample =>
      $composableBuilder(column: $table.sample, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTable,
          TxRow,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (TxRow, BaseReferences<_$AppDatabase, $TransactionsTable, TxRow>),
          TxRow,
          PrefetchHooks Function()
        > {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> sen = const Value.absent(),
                Value<bool> moneyIn = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> bank = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<bool> leftOut = const Value.absent(),
                Value<bool> sample = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                date: date,
                description: description,
                sen: sen,
                moneyIn: moneyIn,
                category: category,
                bank: bank,
                source: source,
                leftOut: leftOut,
                sample: sample,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                required String description,
                required int sen,
                required bool moneyIn,
                required String category,
                Value<String> bank = const Value.absent(),
                required String source,
                Value<bool> leftOut = const Value.absent(),
                Value<bool> sample = const Value.absent(),
                required DateTime createdAt,
              }) => TransactionsCompanion.insert(
                id: id,
                date: date,
                description: description,
                sen: sen,
                moneyIn: moneyIn,
                category: category,
                bank: bank,
                source: source,
                leftOut: leftOut,
                sample: sample,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionsTable, TxRow>(table),
                  BaseReferences<_$AppDatabase, $TransactionsTable, TxRow>(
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

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTable,
      TxRow,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (TxRow, BaseReferences<_$AppDatabase, $TransactionsTable, TxRow>),
      TxRow,
      PrefetchHooks Function()
    >;
typedef $$DeviceSettingsTableCreateCompanionBuilder =
    DeviceSettingsCompanion Function({
      Value<int> id,
      Value<String> pinHash,
      Value<String> pinSalt,
      Value<bool> fingerprint,
      Value<int> wrongTries,
      Value<DateTime?> waitUntil,
      Value<DateTime?> lastBackupAt,
      Value<String> theme,
      Value<String> language,
      Value<bool> closingReminder,
      Value<String> usageChoice,
    });
typedef $$DeviceSettingsTableUpdateCompanionBuilder =
    DeviceSettingsCompanion Function({
      Value<int> id,
      Value<String> pinHash,
      Value<String> pinSalt,
      Value<bool> fingerprint,
      Value<int> wrongTries,
      Value<DateTime?> waitUntil,
      Value<DateTime?> lastBackupAt,
      Value<String> theme,
      Value<String> language,
      Value<bool> closingReminder,
      Value<String> usageChoice,
    });

class $$DeviceSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $DeviceSettingsTable> {
  $$DeviceSettingsTableFilterComposer({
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

  ColumnFilters<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinSalt => $composableBuilder(
    column: $table.pinSalt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wrongTries => $composableBuilder(
    column: $table.wrongTries,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get waitUntil => $composableBuilder(
    column: $table.waitUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastBackupAt => $composableBuilder(
    column: $table.lastBackupAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get closingReminder => $composableBuilder(
    column: $table.closingReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usageChoice => $composableBuilder(
    column: $table.usageChoice,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeviceSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $DeviceSettingsTable> {
  $$DeviceSettingsTableOrderingComposer({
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

  ColumnOrderings<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinSalt => $composableBuilder(
    column: $table.pinSalt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wrongTries => $composableBuilder(
    column: $table.wrongTries,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get waitUntil => $composableBuilder(
    column: $table.waitUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastBackupAt => $composableBuilder(
    column: $table.lastBackupAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get closingReminder => $composableBuilder(
    column: $table.closingReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usageChoice => $composableBuilder(
    column: $table.usageChoice,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeviceSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeviceSettingsTable> {
  $$DeviceSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<String> get pinSalt =>
      $composableBuilder(column: $table.pinSalt, builder: (column) => column);

  GeneratedColumn<bool> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wrongTries => $composableBuilder(
    column: $table.wrongTries,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get waitUntil =>
      $composableBuilder(column: $table.waitUntil, builder: (column) => column);

  GeneratedColumn<DateTime> get lastBackupAt => $composableBuilder(
    column: $table.lastBackupAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get theme =>
      $composableBuilder(column: $table.theme, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<bool> get closingReminder => $composableBuilder(
    column: $table.closingReminder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get usageChoice => $composableBuilder(
    column: $table.usageChoice,
    builder: (column) => column,
  );
}

class $$DeviceSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeviceSettingsTable,
          DeviceSettingsRow,
          $$DeviceSettingsTableFilterComposer,
          $$DeviceSettingsTableOrderingComposer,
          $$DeviceSettingsTableAnnotationComposer,
          $$DeviceSettingsTableCreateCompanionBuilder,
          $$DeviceSettingsTableUpdateCompanionBuilder,
          (
            DeviceSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $DeviceSettingsTable,
              DeviceSettingsRow
            >,
          ),
          DeviceSettingsRow,
          PrefetchHooks Function()
        > {
  $$DeviceSettingsTableTableManager(
    _$AppDatabase db,
    $DeviceSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeviceSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeviceSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeviceSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> pinHash = const Value.absent(),
                Value<String> pinSalt = const Value.absent(),
                Value<bool> fingerprint = const Value.absent(),
                Value<int> wrongTries = const Value.absent(),
                Value<DateTime?> waitUntil = const Value.absent(),
                Value<DateTime?> lastBackupAt = const Value.absent(),
                Value<String> theme = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<bool> closingReminder = const Value.absent(),
                Value<String> usageChoice = const Value.absent(),
              }) => DeviceSettingsCompanion(
                id: id,
                pinHash: pinHash,
                pinSalt: pinSalt,
                fingerprint: fingerprint,
                wrongTries: wrongTries,
                waitUntil: waitUntil,
                lastBackupAt: lastBackupAt,
                theme: theme,
                language: language,
                closingReminder: closingReminder,
                usageChoice: usageChoice,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> pinHash = const Value.absent(),
                Value<String> pinSalt = const Value.absent(),
                Value<bool> fingerprint = const Value.absent(),
                Value<int> wrongTries = const Value.absent(),
                Value<DateTime?> waitUntil = const Value.absent(),
                Value<DateTime?> lastBackupAt = const Value.absent(),
                Value<String> theme = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<bool> closingReminder = const Value.absent(),
                Value<String> usageChoice = const Value.absent(),
              }) => DeviceSettingsCompanion.insert(
                id: id,
                pinHash: pinHash,
                pinSalt: pinSalt,
                fingerprint: fingerprint,
                wrongTries: wrongTries,
                waitUntil: waitUntil,
                lastBackupAt: lastBackupAt,
                theme: theme,
                language: language,
                closingReminder: closingReminder,
                usageChoice: usageChoice,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeviceSettingsTable, DeviceSettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DeviceSettingsTable,
                    DeviceSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeviceSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeviceSettingsTable,
      DeviceSettingsRow,
      $$DeviceSettingsTableFilterComposer,
      $$DeviceSettingsTableOrderingComposer,
      $$DeviceSettingsTableAnnotationComposer,
      $$DeviceSettingsTableCreateCompanionBuilder,
      $$DeviceSettingsTableUpdateCompanionBuilder,
      (
        DeviceSettingsRow,
        BaseReferences<_$AppDatabase, $DeviceSettingsTable, DeviceSettingsRow>,
      ),
      DeviceSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$QrPicturesTableCreateCompanionBuilder =
    QrPicturesCompanion Function({Value<int> id, required String picture});
typedef $$QrPicturesTableUpdateCompanionBuilder =
    QrPicturesCompanion Function({Value<int> id, Value<String> picture});

class $$QrPicturesTableFilterComposer
    extends Composer<_$AppDatabase, $QrPicturesTable> {
  $$QrPicturesTableFilterComposer({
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

  ColumnFilters<String> get picture => $composableBuilder(
    column: $table.picture,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QrPicturesTableOrderingComposer
    extends Composer<_$AppDatabase, $QrPicturesTable> {
  $$QrPicturesTableOrderingComposer({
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

  ColumnOrderings<String> get picture => $composableBuilder(
    column: $table.picture,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QrPicturesTableAnnotationComposer
    extends Composer<_$AppDatabase, $QrPicturesTable> {
  $$QrPicturesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get picture =>
      $composableBuilder(column: $table.picture, builder: (column) => column);
}

class $$QrPicturesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QrPicturesTable,
          QrPictureRow,
          $$QrPicturesTableFilterComposer,
          $$QrPicturesTableOrderingComposer,
          $$QrPicturesTableAnnotationComposer,
          $$QrPicturesTableCreateCompanionBuilder,
          $$QrPicturesTableUpdateCompanionBuilder,
          (
            QrPictureRow,
            BaseReferences<_$AppDatabase, $QrPicturesTable, QrPictureRow>,
          ),
          QrPictureRow,
          PrefetchHooks Function()
        > {
  $$QrPicturesTableTableManager(_$AppDatabase db, $QrPicturesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QrPicturesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QrPicturesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QrPicturesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> picture = const Value.absent(),
              }) => QrPicturesCompanion(id: id, picture: picture),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String picture,
              }) => QrPicturesCompanion.insert(id: id, picture: picture),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QrPicturesTable, QrPictureRow>(table),
                  BaseReferences<_$AppDatabase, $QrPicturesTable, QrPictureRow>(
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

typedef $$QrPicturesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QrPicturesTable,
      QrPictureRow,
      $$QrPicturesTableFilterComposer,
      $$QrPicturesTableOrderingComposer,
      $$QrPicturesTableAnnotationComposer,
      $$QrPicturesTableCreateCompanionBuilder,
      $$QrPicturesTableUpdateCompanionBuilder,
      (
        QrPictureRow,
        BaseReferences<_$AppDatabase, $QrPicturesTable, QrPictureRow>,
      ),
      QrPictureRow,
      PrefetchHooks Function()
    >;
typedef $$OnlineAccountsTableCreateCompanionBuilder =
    OnlineAccountsCompanion Function({
      Value<int> id,
      required String name,
      required String token,
      Value<int> revision,
      Value<String> savedHash,
      Value<String> sendingHash,
      Value<DateTime?> savedAt,
    });
typedef $$OnlineAccountsTableUpdateCompanionBuilder =
    OnlineAccountsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> token,
      Value<int> revision,
      Value<String> savedHash,
      Value<String> sendingHash,
      Value<DateTime?> savedAt,
    });

class $$OnlineAccountsTableFilterComposer
    extends Composer<_$AppDatabase, $OnlineAccountsTable> {
  $$OnlineAccountsTableFilterComposer({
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

  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savedHash => $composableBuilder(
    column: $table.savedHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sendingHash => $composableBuilder(
    column: $table.sendingHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OnlineAccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $OnlineAccountsTable> {
  $$OnlineAccountsTableOrderingComposer({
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

  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savedHash => $composableBuilder(
    column: $table.savedHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sendingHash => $composableBuilder(
    column: $table.sendingHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OnlineAccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OnlineAccountsTable> {
  $$OnlineAccountsTableAnnotationComposer({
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

  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get savedHash =>
      $composableBuilder(column: $table.savedHash, builder: (column) => column);

  GeneratedColumn<String> get sendingHash => $composableBuilder(
    column: $table.sendingHash,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$OnlineAccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OnlineAccountsTable,
          OnlineRow,
          $$OnlineAccountsTableFilterComposer,
          $$OnlineAccountsTableOrderingComposer,
          $$OnlineAccountsTableAnnotationComposer,
          $$OnlineAccountsTableCreateCompanionBuilder,
          $$OnlineAccountsTableUpdateCompanionBuilder,
          (
            OnlineRow,
            BaseReferences<_$AppDatabase, $OnlineAccountsTable, OnlineRow>,
          ),
          OnlineRow,
          PrefetchHooks Function()
        > {
  $$OnlineAccountsTableTableManager(
    _$AppDatabase db,
    $OnlineAccountsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OnlineAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OnlineAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OnlineAccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> token = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> savedHash = const Value.absent(),
                Value<String> sendingHash = const Value.absent(),
                Value<DateTime?> savedAt = const Value.absent(),
              }) => OnlineAccountsCompanion(
                id: id,
                name: name,
                token: token,
                revision: revision,
                savedHash: savedHash,
                sendingHash: sendingHash,
                savedAt: savedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String token,
                Value<int> revision = const Value.absent(),
                Value<String> savedHash = const Value.absent(),
                Value<String> sendingHash = const Value.absent(),
                Value<DateTime?> savedAt = const Value.absent(),
              }) => OnlineAccountsCompanion.insert(
                id: id,
                name: name,
                token: token,
                revision: revision,
                savedHash: savedHash,
                sendingHash: sendingHash,
                savedAt: savedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OnlineAccountsTable, OnlineRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OnlineAccountsTable,
                    OnlineRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OnlineAccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OnlineAccountsTable,
      OnlineRow,
      $$OnlineAccountsTableFilterComposer,
      $$OnlineAccountsTableOrderingComposer,
      $$OnlineAccountsTableAnnotationComposer,
      $$OnlineAccountsTableCreateCompanionBuilder,
      $$OnlineAccountsTableUpdateCompanionBuilder,
      (
        OnlineRow,
        BaseReferences<_$AppDatabase, $OnlineAccountsTable, OnlineRow>,
      ),
      OnlineRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$PlacesTableTableManager get places =>
      $$PlacesTableTableManager(_db, _db.places);
  $$StallNightsTableTableManager get stallNights =>
      $$StallNightsTableTableManager(_db, _db.stallNights);
  $$StallsTableTableManager get stalls =>
      $$StallsTableTableManager(_db, _db.stalls);
  $$QrPaymentsTableTableManager get qrPayments =>
      $$QrPaymentsTableTableManager(_db, _db.qrPayments);
  $$StockBuysTableTableManager get stockBuys =>
      $$StockBuysTableTableManager(_db, _db.stockBuys);
  $$BillsTableTableManager get bills =>
      $$BillsTableTableManager(_db, _db.bills);
  $$BillPeopleTableTableManager get billPeople =>
      $$BillPeopleTableTableManager(_db, _db.billPeople);
  $$BillItemsTableTableManager get billItems =>
      $$BillItemsTableTableManager(_db, _db.billItems);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$DeviceSettingsTableTableManager get deviceSettings =>
      $$DeviceSettingsTableTableManager(_db, _db.deviceSettings);
  $$QrPicturesTableTableManager get qrPictures =>
      $$QrPicturesTableTableManager(_db, _db.qrPictures);
  $$OnlineAccountsTableTableManager get onlineAccounts =>
      $$OnlineAccountsTableTableManager(_db, _db.onlineAccounts);
}
