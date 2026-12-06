// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BrewsTable extends Brews with TableInfo<$BrewsTable, BrewRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BrewsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brewedAtMeta = const VerificationMeta(
    'brewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> brewedAt = GeneratedColumn<DateTime>(
    'brewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doseGMeta = const VerificationMeta('doseG');
  @override
  late final GeneratedColumn<double> doseG = GeneratedColumn<double>(
    'dose_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BrewMethod, String> method =
      GeneratedColumn<String>(
        'method',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(BrewMethod.espresso.name),
      ).withConverter<BrewMethod>($BrewsTable.$convertermethod);
  static const VerificationMeta _yieldGMeta = const VerificationMeta('yieldG');
  @override
  late final GeneratedColumn<double> yieldG = GeneratedColumn<double>(
    'yield_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shotTimeSMeta = const VerificationMeta(
    'shotTimeS',
  );
  @override
  late final GeneratedColumn<int> shotTimeS = GeneratedColumn<int>(
    'shot_time_s',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _grindSettingMeta = const VerificationMeta(
    'grindSetting',
  );
  @override
  late final GeneratedColumn<String> grindSetting = GeneratedColumn<String>(
    'grind_setting',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waterTempCMeta = const VerificationMeta(
    'waterTempC',
  );
  @override
  late final GeneratedColumn<double> waterTempC = GeneratedColumn<double>(
    'water_temp_c',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pressureBarMeta = const VerificationMeta(
    'pressureBar',
  );
  @override
  late final GeneratedColumn<double> pressureBar = GeneratedColumn<double>(
    'pressure_bar',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preinfusionSMeta = const VerificationMeta(
    'preinfusionS',
  );
  @override
  late final GeneratedColumn<int> preinfusionS = GeneratedColumn<int>(
    'preinfusion_s',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waterGMeta = const VerificationMeta('waterG');
  @override
  late final GeneratedColumn<double> waterG = GeneratedColumn<double>(
    'water_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bloomWaterGMeta = const VerificationMeta(
    'bloomWaterG',
  );
  @override
  late final GeneratedColumn<double> bloomWaterG = GeneratedColumn<double>(
    'bloom_water_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bloomSMeta = const VerificationMeta('bloomS');
  @override
  late final GeneratedColumn<int> bloomS = GeneratedColumn<int>(
    'bloom_s',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _poursMeta = const VerificationMeta('pours');
  @override
  late final GeneratedColumn<int> pours = GeneratedColumn<int>(
    'pours',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalTimeSMeta = const VerificationMeta(
    'totalTimeS',
  );
  @override
  late final GeneratedColumn<int> totalTimeS = GeneratedColumn<int>(
    'total_time_s',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _steepSMeta = const VerificationMeta('steepS');
  @override
  late final GeneratedColumn<int> steepS = GeneratedColumn<int>(
    'steep_s',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Vessel?, String> vessel =
      GeneratedColumn<String>(
        'vessel',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Vessel?>($BrewsTable.$convertervesseln);
  @override
  late final GeneratedColumnWithTypeConverter<List<TeaAddition>, String>
  additions = GeneratedColumn<String>(
    'additions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<TeaAddition>>($BrewsTable.$converteradditions);
  static const VerificationMeta _rinseMeta = const VerificationMeta('rinse');
  @override
  late final GeneratedColumn<bool> rinse = GeneratedColumn<bool>(
    'rinse',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("rinse" IN (0, 1))',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<Steep>, String> steeps =
      GeneratedColumn<String>(
        'steeps',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<Steep>>($BrewsTable.$convertersteeps);
  static const VerificationMeta _invertedMeta = const VerificationMeta(
    'inverted',
  );
  @override
  late final GeneratedColumn<bool> inverted = GeneratedColumn<bool>(
    'inverted',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("inverted" IN (0, 1))',
    ),
  );
  static const VerificationMeta _concentrateMeta = const VerificationMeta(
    'concentrate',
  );
  @override
  late final GeneratedColumn<bool> concentrate = GeneratedColumn<bool>(
    'concentrate',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("concentrate" IN (0, 1))',
    ),
  );
  static const VerificationMeta _dilutionGMeta = const VerificationMeta(
    'dilutionG',
  );
  @override
  late final GeneratedColumn<double> dilutionG = GeneratedColumn<double>(
    'dilution_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _machineMeta = const VerificationMeta(
    'machine',
  );
  @override
  late final GeneratedColumn<String> machine = GeneratedColumn<String>(
    'machine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<double> rating = GeneratedColumn<double>(
    'rating',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Taste?, String> taste =
      GeneratedColumn<String>(
        'taste',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Taste?>($BrewsTable.$convertertasten);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _beanIdMeta = const VerificationMeta('beanId');
  @override
  late final GeneratedColumn<String> beanId = GeneratedColumn<String>(
    'bean_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _teaIdMeta = const VerificationMeta('teaId');
  @override
  late final GeneratedColumn<String> teaId = GeneratedColumn<String>(
    'tea_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<BagShare>, String>
  bagShares = GeneratedColumn<String>(
    'bag_shares',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<BagShare>>($BrewsTable.$converterbagShares);
  static const VerificationMeta _basedOnBrewIdMeta = const VerificationMeta(
    'basedOnBrewId',
  );
  @override
  late final GeneratedColumn<String> basedOnBrewId = GeneratedColumn<String>(
    'based_on_brew_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<FlavorTag>, String> flavors =
      GeneratedColumn<String>(
        'flavors',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<FlavorTag>>($BrewsTable.$converterflavors);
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
    brewedAt,
    doseG,
    method,
    yieldG,
    shotTimeS,
    grindSetting,
    waterTempC,
    pressureBar,
    preinfusionS,
    waterG,
    bloomWaterG,
    bloomS,
    pours,
    totalTimeS,
    steepS,
    vessel,
    additions,
    rinse,
    steeps,
    inverted,
    concentrate,
    dilutionG,
    machine,
    rating,
    taste,
    notes,
    beanId,
    teaId,
    bagShares,
    basedOnBrewId,
    flavors,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'brews';
  @override
  VerificationContext validateIntegrity(
    Insertable<BrewRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('brewed_at')) {
      context.handle(
        _brewedAtMeta,
        brewedAt.isAcceptableOrUnknown(data['brewed_at']!, _brewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_brewedAtMeta);
    }
    if (data.containsKey('dose_g')) {
      context.handle(
        _doseGMeta,
        doseG.isAcceptableOrUnknown(data['dose_g']!, _doseGMeta),
      );
    } else if (isInserting) {
      context.missing(_doseGMeta);
    }
    if (data.containsKey('yield_g')) {
      context.handle(
        _yieldGMeta,
        yieldG.isAcceptableOrUnknown(data['yield_g']!, _yieldGMeta),
      );
    }
    if (data.containsKey('shot_time_s')) {
      context.handle(
        _shotTimeSMeta,
        shotTimeS.isAcceptableOrUnknown(data['shot_time_s']!, _shotTimeSMeta),
      );
    }
    if (data.containsKey('grind_setting')) {
      context.handle(
        _grindSettingMeta,
        grindSetting.isAcceptableOrUnknown(
          data['grind_setting']!,
          _grindSettingMeta,
        ),
      );
    }
    if (data.containsKey('water_temp_c')) {
      context.handle(
        _waterTempCMeta,
        waterTempC.isAcceptableOrUnknown(
          data['water_temp_c']!,
          _waterTempCMeta,
        ),
      );
    }
    if (data.containsKey('pressure_bar')) {
      context.handle(
        _pressureBarMeta,
        pressureBar.isAcceptableOrUnknown(
          data['pressure_bar']!,
          _pressureBarMeta,
        ),
      );
    }
    if (data.containsKey('preinfusion_s')) {
      context.handle(
        _preinfusionSMeta,
        preinfusionS.isAcceptableOrUnknown(
          data['preinfusion_s']!,
          _preinfusionSMeta,
        ),
      );
    }
    if (data.containsKey('water_g')) {
      context.handle(
        _waterGMeta,
        waterG.isAcceptableOrUnknown(data['water_g']!, _waterGMeta),
      );
    }
    if (data.containsKey('bloom_water_g')) {
      context.handle(
        _bloomWaterGMeta,
        bloomWaterG.isAcceptableOrUnknown(
          data['bloom_water_g']!,
          _bloomWaterGMeta,
        ),
      );
    }
    if (data.containsKey('bloom_s')) {
      context.handle(
        _bloomSMeta,
        bloomS.isAcceptableOrUnknown(data['bloom_s']!, _bloomSMeta),
      );
    }
    if (data.containsKey('pours')) {
      context.handle(
        _poursMeta,
        pours.isAcceptableOrUnknown(data['pours']!, _poursMeta),
      );
    }
    if (data.containsKey('total_time_s')) {
      context.handle(
        _totalTimeSMeta,
        totalTimeS.isAcceptableOrUnknown(
          data['total_time_s']!,
          _totalTimeSMeta,
        ),
      );
    }
    if (data.containsKey('steep_s')) {
      context.handle(
        _steepSMeta,
        steepS.isAcceptableOrUnknown(data['steep_s']!, _steepSMeta),
      );
    }
    if (data.containsKey('rinse')) {
      context.handle(
        _rinseMeta,
        rinse.isAcceptableOrUnknown(data['rinse']!, _rinseMeta),
      );
    }
    if (data.containsKey('inverted')) {
      context.handle(
        _invertedMeta,
        inverted.isAcceptableOrUnknown(data['inverted']!, _invertedMeta),
      );
    }
    if (data.containsKey('concentrate')) {
      context.handle(
        _concentrateMeta,
        concentrate.isAcceptableOrUnknown(
          data['concentrate']!,
          _concentrateMeta,
        ),
      );
    }
    if (data.containsKey('dilution_g')) {
      context.handle(
        _dilutionGMeta,
        dilutionG.isAcceptableOrUnknown(data['dilution_g']!, _dilutionGMeta),
      );
    }
    if (data.containsKey('machine')) {
      context.handle(
        _machineMeta,
        machine.isAcceptableOrUnknown(data['machine']!, _machineMeta),
      );
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('bean_id')) {
      context.handle(
        _beanIdMeta,
        beanId.isAcceptableOrUnknown(data['bean_id']!, _beanIdMeta),
      );
    }
    if (data.containsKey('tea_id')) {
      context.handle(
        _teaIdMeta,
        teaId.isAcceptableOrUnknown(data['tea_id']!, _teaIdMeta),
      );
    }
    if (data.containsKey('based_on_brew_id')) {
      context.handle(
        _basedOnBrewIdMeta,
        basedOnBrewId.isAcceptableOrUnknown(
          data['based_on_brew_id']!,
          _basedOnBrewIdMeta,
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
  BrewRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BrewRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      brewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}brewed_at'],
      )!,
      doseG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dose_g'],
      )!,
      method: $BrewsTable.$convertermethod.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}method'],
        )!,
      ),
      yieldG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}yield_g'],
      ),
      shotTimeS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shot_time_s'],
      ),
      grindSetting: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grind_setting'],
      ),
      waterTempC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}water_temp_c'],
      ),
      pressureBar: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pressure_bar'],
      ),
      preinfusionS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}preinfusion_s'],
      ),
      waterG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}water_g'],
      ),
      bloomWaterG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bloom_water_g'],
      ),
      bloomS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bloom_s'],
      ),
      pours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pours'],
      ),
      totalTimeS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_time_s'],
      ),
      steepS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steep_s'],
      ),
      vessel: $BrewsTable.$convertervesseln.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}vessel'],
        ),
      ),
      additions: $BrewsTable.$converteradditions.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}additions'],
        )!,
      ),
      rinse: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}rinse'],
      ),
      steeps: $BrewsTable.$convertersteeps.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}steeps'],
        )!,
      ),
      inverted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}inverted'],
      ),
      concentrate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}concentrate'],
      ),
      dilutionG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dilution_g'],
      ),
      machine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}machine'],
      ),
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rating'],
      ),
      taste: $BrewsTable.$convertertasten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}taste'],
        ),
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      beanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bean_id'],
      ),
      teaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tea_id'],
      ),
      bagShares: $BrewsTable.$converterbagShares.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}bag_shares'],
        )!,
      ),
      basedOnBrewId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}based_on_brew_id'],
      ),
      flavors: $BrewsTable.$converterflavors.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}flavors'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $BrewsTable createAlias(String alias) {
    return $BrewsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BrewMethod, String, String> $convertermethod =
      const EnumNameConverter<BrewMethod>(BrewMethod.values);
  static JsonTypeConverter2<Vessel, String, String> $convertervessel =
      const EnumNameConverter<Vessel>(Vessel.values);
  static JsonTypeConverter2<Vessel?, String?, String?> $convertervesseln =
      JsonTypeConverter2.asNullable($convertervessel);
  static TypeConverter<List<TeaAddition>, String> $converteradditions =
      const TeaAdditionsConverter();
  static TypeConverter<List<Steep>, String> $convertersteeps =
      const SteepsConverter();
  static JsonTypeConverter2<Taste, String, String> $convertertaste =
      const EnumNameConverter<Taste>(Taste.values);
  static JsonTypeConverter2<Taste?, String?, String?> $convertertasten =
      JsonTypeConverter2.asNullable($convertertaste);
  static TypeConverter<List<BagShare>, String> $converterbagShares =
      const BagSharesConverter();
  static TypeConverter<List<FlavorTag>, String> $converterflavors =
      const FlavorTagsConverter();
}

class BrewRow extends DataClass implements Insertable<BrewRow> {
  final String id;
  final DateTime brewedAt;
  final double doseG;

  /// How it was brewed. Rows from before methods existed are espresso.
  final BrewMethod method;
  final double? yieldG;
  final int? shotTimeS;
  final String? grindSetting;
  final double? waterTempC;
  final double? pressureBar;
  final int? preinfusionS;
  final double? waterG;
  final double? bloomWaterG;
  final int? bloomS;
  final int? pours;
  final int? totalTimeS;
  final int? steepS;
  final Vessel? vessel;

  /// What went into the cup (JSON).
  final List<TeaAddition> additions;

  /// Whether the leaf was rinsed first. Null for other methods.
  final bool? rinse;

  /// Every steep of the session, with its time and note (JSON).
  final List<Steep> steeps;

  /// Whether it was brewed upside down. Null for other methods.
  final bool? inverted;

  /// Whether it was made as a concentrate. Null for other methods.
  final bool? concentrate;

  /// Water or milk added to dilute a concentrate, in grams.
  final double? dilutionG;

  /// Which machine made it, like "Moccamaster". Null when none was given.
  final String? machine;
  final double? rating;
  final Taste? taste;
  final String? notes;

  /// Id of the bean used. Not a hard link: beans can be deleted, and a
  /// missing bean just shows no name.
  final String? beanId;

  /// Id of the tea used. Not a hard link, like [beanId].
  final String? teaId;

  /// Which bags the dose came out of, and how much from each (JSON).
  final List<BagShare> bagShares;

  /// Id of the shot this one was repeated from, if any. Not a hard link: that
  /// shot can be deleted.
  final String? basedOnBrewId;

  /// What was tasted: flavor tag names (JSON).
  final List<FlavorTag> flavors;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const BrewRow({
    required this.id,
    required this.brewedAt,
    required this.doseG,
    required this.method,
    this.yieldG,
    this.shotTimeS,
    this.grindSetting,
    this.waterTempC,
    this.pressureBar,
    this.preinfusionS,
    this.waterG,
    this.bloomWaterG,
    this.bloomS,
    this.pours,
    this.totalTimeS,
    this.steepS,
    this.vessel,
    required this.additions,
    this.rinse,
    required this.steeps,
    this.inverted,
    this.concentrate,
    this.dilutionG,
    this.machine,
    this.rating,
    this.taste,
    this.notes,
    this.beanId,
    this.teaId,
    required this.bagShares,
    this.basedOnBrewId,
    required this.flavors,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['brewed_at'] = Variable<DateTime>(brewedAt);
    map['dose_g'] = Variable<double>(doseG);
    {
      map['method'] = Variable<String>(
        $BrewsTable.$convertermethod.toSql(method),
      );
    }
    if (!nullToAbsent || yieldG != null) {
      map['yield_g'] = Variable<double>(yieldG);
    }
    if (!nullToAbsent || shotTimeS != null) {
      map['shot_time_s'] = Variable<int>(shotTimeS);
    }
    if (!nullToAbsent || grindSetting != null) {
      map['grind_setting'] = Variable<String>(grindSetting);
    }
    if (!nullToAbsent || waterTempC != null) {
      map['water_temp_c'] = Variable<double>(waterTempC);
    }
    if (!nullToAbsent || pressureBar != null) {
      map['pressure_bar'] = Variable<double>(pressureBar);
    }
    if (!nullToAbsent || preinfusionS != null) {
      map['preinfusion_s'] = Variable<int>(preinfusionS);
    }
    if (!nullToAbsent || waterG != null) {
      map['water_g'] = Variable<double>(waterG);
    }
    if (!nullToAbsent || bloomWaterG != null) {
      map['bloom_water_g'] = Variable<double>(bloomWaterG);
    }
    if (!nullToAbsent || bloomS != null) {
      map['bloom_s'] = Variable<int>(bloomS);
    }
    if (!nullToAbsent || pours != null) {
      map['pours'] = Variable<int>(pours);
    }
    if (!nullToAbsent || totalTimeS != null) {
      map['total_time_s'] = Variable<int>(totalTimeS);
    }
    if (!nullToAbsent || steepS != null) {
      map['steep_s'] = Variable<int>(steepS);
    }
    if (!nullToAbsent || vessel != null) {
      map['vessel'] = Variable<String>(
        $BrewsTable.$convertervesseln.toSql(vessel),
      );
    }
    {
      map['additions'] = Variable<String>(
        $BrewsTable.$converteradditions.toSql(additions),
      );
    }
    if (!nullToAbsent || rinse != null) {
      map['rinse'] = Variable<bool>(rinse);
    }
    {
      map['steeps'] = Variable<String>(
        $BrewsTable.$convertersteeps.toSql(steeps),
      );
    }
    if (!nullToAbsent || inverted != null) {
      map['inverted'] = Variable<bool>(inverted);
    }
    if (!nullToAbsent || concentrate != null) {
      map['concentrate'] = Variable<bool>(concentrate);
    }
    if (!nullToAbsent || dilutionG != null) {
      map['dilution_g'] = Variable<double>(dilutionG);
    }
    if (!nullToAbsent || machine != null) {
      map['machine'] = Variable<String>(machine);
    }
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<double>(rating);
    }
    if (!nullToAbsent || taste != null) {
      map['taste'] = Variable<String>(
        $BrewsTable.$convertertasten.toSql(taste),
      );
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || beanId != null) {
      map['bean_id'] = Variable<String>(beanId);
    }
    if (!nullToAbsent || teaId != null) {
      map['tea_id'] = Variable<String>(teaId);
    }
    {
      map['bag_shares'] = Variable<String>(
        $BrewsTable.$converterbagShares.toSql(bagShares),
      );
    }
    if (!nullToAbsent || basedOnBrewId != null) {
      map['based_on_brew_id'] = Variable<String>(basedOnBrewId);
    }
    {
      map['flavors'] = Variable<String>(
        $BrewsTable.$converterflavors.toSql(flavors),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  BrewsCompanion toCompanion(bool nullToAbsent) {
    return BrewsCompanion(
      id: Value(id),
      brewedAt: Value(brewedAt),
      doseG: Value(doseG),
      method: Value(method),
      yieldG: yieldG == null && nullToAbsent
          ? const Value.absent()
          : Value(yieldG),
      shotTimeS: shotTimeS == null && nullToAbsent
          ? const Value.absent()
          : Value(shotTimeS),
      grindSetting: grindSetting == null && nullToAbsent
          ? const Value.absent()
          : Value(grindSetting),
      waterTempC: waterTempC == null && nullToAbsent
          ? const Value.absent()
          : Value(waterTempC),
      pressureBar: pressureBar == null && nullToAbsent
          ? const Value.absent()
          : Value(pressureBar),
      preinfusionS: preinfusionS == null && nullToAbsent
          ? const Value.absent()
          : Value(preinfusionS),
      waterG: waterG == null && nullToAbsent
          ? const Value.absent()
          : Value(waterG),
      bloomWaterG: bloomWaterG == null && nullToAbsent
          ? const Value.absent()
          : Value(bloomWaterG),
      bloomS: bloomS == null && nullToAbsent
          ? const Value.absent()
          : Value(bloomS),
      pours: pours == null && nullToAbsent
          ? const Value.absent()
          : Value(pours),
      totalTimeS: totalTimeS == null && nullToAbsent
          ? const Value.absent()
          : Value(totalTimeS),
      steepS: steepS == null && nullToAbsent
          ? const Value.absent()
          : Value(steepS),
      vessel: vessel == null && nullToAbsent
          ? const Value.absent()
          : Value(vessel),
      additions: Value(additions),
      rinse: rinse == null && nullToAbsent
          ? const Value.absent()
          : Value(rinse),
      steeps: Value(steeps),
      inverted: inverted == null && nullToAbsent
          ? const Value.absent()
          : Value(inverted),
      concentrate: concentrate == null && nullToAbsent
          ? const Value.absent()
          : Value(concentrate),
      dilutionG: dilutionG == null && nullToAbsent
          ? const Value.absent()
          : Value(dilutionG),
      machine: machine == null && nullToAbsent
          ? const Value.absent()
          : Value(machine),
      rating: rating == null && nullToAbsent
          ? const Value.absent()
          : Value(rating),
      taste: taste == null && nullToAbsent
          ? const Value.absent()
          : Value(taste),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      beanId: beanId == null && nullToAbsent
          ? const Value.absent()
          : Value(beanId),
      teaId: teaId == null && nullToAbsent
          ? const Value.absent()
          : Value(teaId),
      bagShares: Value(bagShares),
      basedOnBrewId: basedOnBrewId == null && nullToAbsent
          ? const Value.absent()
          : Value(basedOnBrewId),
      flavors: Value(flavors),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory BrewRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BrewRow(
      id: serializer.fromJson<String>(json['id']),
      brewedAt: serializer.fromJson<DateTime>(json['brewedAt']),
      doseG: serializer.fromJson<double>(json['doseG']),
      method: $BrewsTable.$convertermethod.fromJson(
        serializer.fromJson<String>(json['method']),
      ),
      yieldG: serializer.fromJson<double?>(json['yieldG']),
      shotTimeS: serializer.fromJson<int?>(json['shotTimeS']),
      grindSetting: serializer.fromJson<String?>(json['grindSetting']),
      waterTempC: serializer.fromJson<double?>(json['waterTempC']),
      pressureBar: serializer.fromJson<double?>(json['pressureBar']),
      preinfusionS: serializer.fromJson<int?>(json['preinfusionS']),
      waterG: serializer.fromJson<double?>(json['waterG']),
      bloomWaterG: serializer.fromJson<double?>(json['bloomWaterG']),
      bloomS: serializer.fromJson<int?>(json['bloomS']),
      pours: serializer.fromJson<int?>(json['pours']),
      totalTimeS: serializer.fromJson<int?>(json['totalTimeS']),
      steepS: serializer.fromJson<int?>(json['steepS']),
      vessel: $BrewsTable.$convertervesseln.fromJson(
        serializer.fromJson<String?>(json['vessel']),
      ),
      additions: serializer.fromJson<List<TeaAddition>>(json['additions']),
      rinse: serializer.fromJson<bool?>(json['rinse']),
      steeps: serializer.fromJson<List<Steep>>(json['steeps']),
      inverted: serializer.fromJson<bool?>(json['inverted']),
      concentrate: serializer.fromJson<bool?>(json['concentrate']),
      dilutionG: serializer.fromJson<double?>(json['dilutionG']),
      machine: serializer.fromJson<String?>(json['machine']),
      rating: serializer.fromJson<double?>(json['rating']),
      taste: $BrewsTable.$convertertasten.fromJson(
        serializer.fromJson<String?>(json['taste']),
      ),
      notes: serializer.fromJson<String?>(json['notes']),
      beanId: serializer.fromJson<String?>(json['beanId']),
      teaId: serializer.fromJson<String?>(json['teaId']),
      bagShares: serializer.fromJson<List<BagShare>>(json['bagShares']),
      basedOnBrewId: serializer.fromJson<String?>(json['basedOnBrewId']),
      flavors: serializer.fromJson<List<FlavorTag>>(json['flavors']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'brewedAt': serializer.toJson<DateTime>(brewedAt),
      'doseG': serializer.toJson<double>(doseG),
      'method': serializer.toJson<String>(
        $BrewsTable.$convertermethod.toJson(method),
      ),
      'yieldG': serializer.toJson<double?>(yieldG),
      'shotTimeS': serializer.toJson<int?>(shotTimeS),
      'grindSetting': serializer.toJson<String?>(grindSetting),
      'waterTempC': serializer.toJson<double?>(waterTempC),
      'pressureBar': serializer.toJson<double?>(pressureBar),
      'preinfusionS': serializer.toJson<int?>(preinfusionS),
      'waterG': serializer.toJson<double?>(waterG),
      'bloomWaterG': serializer.toJson<double?>(bloomWaterG),
      'bloomS': serializer.toJson<int?>(bloomS),
      'pours': serializer.toJson<int?>(pours),
      'totalTimeS': serializer.toJson<int?>(totalTimeS),
      'steepS': serializer.toJson<int?>(steepS),
      'vessel': serializer.toJson<String?>(
        $BrewsTable.$convertervesseln.toJson(vessel),
      ),
      'additions': serializer.toJson<List<TeaAddition>>(additions),
      'rinse': serializer.toJson<bool?>(rinse),
      'steeps': serializer.toJson<List<Steep>>(steeps),
      'inverted': serializer.toJson<bool?>(inverted),
      'concentrate': serializer.toJson<bool?>(concentrate),
      'dilutionG': serializer.toJson<double?>(dilutionG),
      'machine': serializer.toJson<String?>(machine),
      'rating': serializer.toJson<double?>(rating),
      'taste': serializer.toJson<String?>(
        $BrewsTable.$convertertasten.toJson(taste),
      ),
      'notes': serializer.toJson<String?>(notes),
      'beanId': serializer.toJson<String?>(beanId),
      'teaId': serializer.toJson<String?>(teaId),
      'bagShares': serializer.toJson<List<BagShare>>(bagShares),
      'basedOnBrewId': serializer.toJson<String?>(basedOnBrewId),
      'flavors': serializer.toJson<List<FlavorTag>>(flavors),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  BrewRow copyWith({
    String? id,
    DateTime? brewedAt,
    double? doseG,
    BrewMethod? method,
    Value<double?> yieldG = const Value.absent(),
    Value<int?> shotTimeS = const Value.absent(),
    Value<String?> grindSetting = const Value.absent(),
    Value<double?> waterTempC = const Value.absent(),
    Value<double?> pressureBar = const Value.absent(),
    Value<int?> preinfusionS = const Value.absent(),
    Value<double?> waterG = const Value.absent(),
    Value<double?> bloomWaterG = const Value.absent(),
    Value<int?> bloomS = const Value.absent(),
    Value<int?> pours = const Value.absent(),
    Value<int?> totalTimeS = const Value.absent(),
    Value<int?> steepS = const Value.absent(),
    Value<Vessel?> vessel = const Value.absent(),
    List<TeaAddition>? additions,
    Value<bool?> rinse = const Value.absent(),
    List<Steep>? steeps,
    Value<bool?> inverted = const Value.absent(),
    Value<bool?> concentrate = const Value.absent(),
    Value<double?> dilutionG = const Value.absent(),
    Value<String?> machine = const Value.absent(),
    Value<double?> rating = const Value.absent(),
    Value<Taste?> taste = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> beanId = const Value.absent(),
    Value<String?> teaId = const Value.absent(),
    List<BagShare>? bagShares,
    Value<String?> basedOnBrewId = const Value.absent(),
    List<FlavorTag>? flavors,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => BrewRow(
    id: id ?? this.id,
    brewedAt: brewedAt ?? this.brewedAt,
    doseG: doseG ?? this.doseG,
    method: method ?? this.method,
    yieldG: yieldG.present ? yieldG.value : this.yieldG,
    shotTimeS: shotTimeS.present ? shotTimeS.value : this.shotTimeS,
    grindSetting: grindSetting.present ? grindSetting.value : this.grindSetting,
    waterTempC: waterTempC.present ? waterTempC.value : this.waterTempC,
    pressureBar: pressureBar.present ? pressureBar.value : this.pressureBar,
    preinfusionS: preinfusionS.present ? preinfusionS.value : this.preinfusionS,
    waterG: waterG.present ? waterG.value : this.waterG,
    bloomWaterG: bloomWaterG.present ? bloomWaterG.value : this.bloomWaterG,
    bloomS: bloomS.present ? bloomS.value : this.bloomS,
    pours: pours.present ? pours.value : this.pours,
    totalTimeS: totalTimeS.present ? totalTimeS.value : this.totalTimeS,
    steepS: steepS.present ? steepS.value : this.steepS,
    vessel: vessel.present ? vessel.value : this.vessel,
    additions: additions ?? this.additions,
    rinse: rinse.present ? rinse.value : this.rinse,
    steeps: steeps ?? this.steeps,
    inverted: inverted.present ? inverted.value : this.inverted,
    concentrate: concentrate.present ? concentrate.value : this.concentrate,
    dilutionG: dilutionG.present ? dilutionG.value : this.dilutionG,
    machine: machine.present ? machine.value : this.machine,
    rating: rating.present ? rating.value : this.rating,
    taste: taste.present ? taste.value : this.taste,
    notes: notes.present ? notes.value : this.notes,
    beanId: beanId.present ? beanId.value : this.beanId,
    teaId: teaId.present ? teaId.value : this.teaId,
    bagShares: bagShares ?? this.bagShares,
    basedOnBrewId: basedOnBrewId.present
        ? basedOnBrewId.value
        : this.basedOnBrewId,
    flavors: flavors ?? this.flavors,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  BrewRow copyWithCompanion(BrewsCompanion data) {
    return BrewRow(
      id: data.id.present ? data.id.value : this.id,
      brewedAt: data.brewedAt.present ? data.brewedAt.value : this.brewedAt,
      doseG: data.doseG.present ? data.doseG.value : this.doseG,
      method: data.method.present ? data.method.value : this.method,
      yieldG: data.yieldG.present ? data.yieldG.value : this.yieldG,
      shotTimeS: data.shotTimeS.present ? data.shotTimeS.value : this.shotTimeS,
      grindSetting: data.grindSetting.present
          ? data.grindSetting.value
          : this.grindSetting,
      waterTempC: data.waterTempC.present
          ? data.waterTempC.value
          : this.waterTempC,
      pressureBar: data.pressureBar.present
          ? data.pressureBar.value
          : this.pressureBar,
      preinfusionS: data.preinfusionS.present
          ? data.preinfusionS.value
          : this.preinfusionS,
      waterG: data.waterG.present ? data.waterG.value : this.waterG,
      bloomWaterG: data.bloomWaterG.present
          ? data.bloomWaterG.value
          : this.bloomWaterG,
      bloomS: data.bloomS.present ? data.bloomS.value : this.bloomS,
      pours: data.pours.present ? data.pours.value : this.pours,
      totalTimeS: data.totalTimeS.present
          ? data.totalTimeS.value
          : this.totalTimeS,
      steepS: data.steepS.present ? data.steepS.value : this.steepS,
      vessel: data.vessel.present ? data.vessel.value : this.vessel,
      additions: data.additions.present ? data.additions.value : this.additions,
      rinse: data.rinse.present ? data.rinse.value : this.rinse,
      steeps: data.steeps.present ? data.steeps.value : this.steeps,
      inverted: data.inverted.present ? data.inverted.value : this.inverted,
      concentrate: data.concentrate.present
          ? data.concentrate.value
          : this.concentrate,
      dilutionG: data.dilutionG.present ? data.dilutionG.value : this.dilutionG,
      machine: data.machine.present ? data.machine.value : this.machine,
      rating: data.rating.present ? data.rating.value : this.rating,
      taste: data.taste.present ? data.taste.value : this.taste,
      notes: data.notes.present ? data.notes.value : this.notes,
      beanId: data.beanId.present ? data.beanId.value : this.beanId,
      teaId: data.teaId.present ? data.teaId.value : this.teaId,
      bagShares: data.bagShares.present ? data.bagShares.value : this.bagShares,
      basedOnBrewId: data.basedOnBrewId.present
          ? data.basedOnBrewId.value
          : this.basedOnBrewId,
      flavors: data.flavors.present ? data.flavors.value : this.flavors,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BrewRow(')
          ..write('id: $id, ')
          ..write('brewedAt: $brewedAt, ')
          ..write('doseG: $doseG, ')
          ..write('method: $method, ')
          ..write('yieldG: $yieldG, ')
          ..write('shotTimeS: $shotTimeS, ')
          ..write('grindSetting: $grindSetting, ')
          ..write('waterTempC: $waterTempC, ')
          ..write('pressureBar: $pressureBar, ')
          ..write('preinfusionS: $preinfusionS, ')
          ..write('waterG: $waterG, ')
          ..write('bloomWaterG: $bloomWaterG, ')
          ..write('bloomS: $bloomS, ')
          ..write('pours: $pours, ')
          ..write('totalTimeS: $totalTimeS, ')
          ..write('steepS: $steepS, ')
          ..write('vessel: $vessel, ')
          ..write('additions: $additions, ')
          ..write('rinse: $rinse, ')
          ..write('steeps: $steeps, ')
          ..write('inverted: $inverted, ')
          ..write('concentrate: $concentrate, ')
          ..write('dilutionG: $dilutionG, ')
          ..write('machine: $machine, ')
          ..write('rating: $rating, ')
          ..write('taste: $taste, ')
          ..write('notes: $notes, ')
          ..write('beanId: $beanId, ')
          ..write('teaId: $teaId, ')
          ..write('bagShares: $bagShares, ')
          ..write('basedOnBrewId: $basedOnBrewId, ')
          ..write('flavors: $flavors, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    brewedAt,
    doseG,
    method,
    yieldG,
    shotTimeS,
    grindSetting,
    waterTempC,
    pressureBar,
    preinfusionS,
    waterG,
    bloomWaterG,
    bloomS,
    pours,
    totalTimeS,
    steepS,
    vessel,
    additions,
    rinse,
    steeps,
    inverted,
    concentrate,
    dilutionG,
    machine,
    rating,
    taste,
    notes,
    beanId,
    teaId,
    bagShares,
    basedOnBrewId,
    flavors,
    createdAt,
    updatedAt,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BrewRow &&
          other.id == this.id &&
          other.brewedAt == this.brewedAt &&
          other.doseG == this.doseG &&
          other.method == this.method &&
          other.yieldG == this.yieldG &&
          other.shotTimeS == this.shotTimeS &&
          other.grindSetting == this.grindSetting &&
          other.waterTempC == this.waterTempC &&
          other.pressureBar == this.pressureBar &&
          other.preinfusionS == this.preinfusionS &&
          other.waterG == this.waterG &&
          other.bloomWaterG == this.bloomWaterG &&
          other.bloomS == this.bloomS &&
          other.pours == this.pours &&
          other.totalTimeS == this.totalTimeS &&
          other.steepS == this.steepS &&
          other.vessel == this.vessel &&
          other.additions == this.additions &&
          other.rinse == this.rinse &&
          other.steeps == this.steeps &&
          other.inverted == this.inverted &&
          other.concentrate == this.concentrate &&
          other.dilutionG == this.dilutionG &&
          other.machine == this.machine &&
          other.rating == this.rating &&
          other.taste == this.taste &&
          other.notes == this.notes &&
          other.beanId == this.beanId &&
          other.teaId == this.teaId &&
          other.bagShares == this.bagShares &&
          other.basedOnBrewId == this.basedOnBrewId &&
          other.flavors == this.flavors &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class BrewsCompanion extends UpdateCompanion<BrewRow> {
  final Value<String> id;
  final Value<DateTime> brewedAt;
  final Value<double> doseG;
  final Value<BrewMethod> method;
  final Value<double?> yieldG;
  final Value<int?> shotTimeS;
  final Value<String?> grindSetting;
  final Value<double?> waterTempC;
  final Value<double?> pressureBar;
  final Value<int?> preinfusionS;
  final Value<double?> waterG;
  final Value<double?> bloomWaterG;
  final Value<int?> bloomS;
  final Value<int?> pours;
  final Value<int?> totalTimeS;
  final Value<int?> steepS;
  final Value<Vessel?> vessel;
  final Value<List<TeaAddition>> additions;
  final Value<bool?> rinse;
  final Value<List<Steep>> steeps;
  final Value<bool?> inverted;
  final Value<bool?> concentrate;
  final Value<double?> dilutionG;
  final Value<String?> machine;
  final Value<double?> rating;
  final Value<Taste?> taste;
  final Value<String?> notes;
  final Value<String?> beanId;
  final Value<String?> teaId;
  final Value<List<BagShare>> bagShares;
  final Value<String?> basedOnBrewId;
  final Value<List<FlavorTag>> flavors;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const BrewsCompanion({
    this.id = const Value.absent(),
    this.brewedAt = const Value.absent(),
    this.doseG = const Value.absent(),
    this.method = const Value.absent(),
    this.yieldG = const Value.absent(),
    this.shotTimeS = const Value.absent(),
    this.grindSetting = const Value.absent(),
    this.waterTempC = const Value.absent(),
    this.pressureBar = const Value.absent(),
    this.preinfusionS = const Value.absent(),
    this.waterG = const Value.absent(),
    this.bloomWaterG = const Value.absent(),
    this.bloomS = const Value.absent(),
    this.pours = const Value.absent(),
    this.totalTimeS = const Value.absent(),
    this.steepS = const Value.absent(),
    this.vessel = const Value.absent(),
    this.additions = const Value.absent(),
    this.rinse = const Value.absent(),
    this.steeps = const Value.absent(),
    this.inverted = const Value.absent(),
    this.concentrate = const Value.absent(),
    this.dilutionG = const Value.absent(),
    this.machine = const Value.absent(),
    this.rating = const Value.absent(),
    this.taste = const Value.absent(),
    this.notes = const Value.absent(),
    this.beanId = const Value.absent(),
    this.teaId = const Value.absent(),
    this.bagShares = const Value.absent(),
    this.basedOnBrewId = const Value.absent(),
    this.flavors = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BrewsCompanion.insert({
    required String id,
    required DateTime brewedAt,
    required double doseG,
    this.method = const Value.absent(),
    this.yieldG = const Value.absent(),
    this.shotTimeS = const Value.absent(),
    this.grindSetting = const Value.absent(),
    this.waterTempC = const Value.absent(),
    this.pressureBar = const Value.absent(),
    this.preinfusionS = const Value.absent(),
    this.waterG = const Value.absent(),
    this.bloomWaterG = const Value.absent(),
    this.bloomS = const Value.absent(),
    this.pours = const Value.absent(),
    this.totalTimeS = const Value.absent(),
    this.steepS = const Value.absent(),
    this.vessel = const Value.absent(),
    this.additions = const Value.absent(),
    this.rinse = const Value.absent(),
    this.steeps = const Value.absent(),
    this.inverted = const Value.absent(),
    this.concentrate = const Value.absent(),
    this.dilutionG = const Value.absent(),
    this.machine = const Value.absent(),
    this.rating = const Value.absent(),
    this.taste = const Value.absent(),
    this.notes = const Value.absent(),
    this.beanId = const Value.absent(),
    this.teaId = const Value.absent(),
    this.bagShares = const Value.absent(),
    this.basedOnBrewId = const Value.absent(),
    this.flavors = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       brewedAt = Value(brewedAt),
       doseG = Value(doseG),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BrewRow> custom({
    Expression<String>? id,
    Expression<DateTime>? brewedAt,
    Expression<double>? doseG,
    Expression<String>? method,
    Expression<double>? yieldG,
    Expression<int>? shotTimeS,
    Expression<String>? grindSetting,
    Expression<double>? waterTempC,
    Expression<double>? pressureBar,
    Expression<int>? preinfusionS,
    Expression<double>? waterG,
    Expression<double>? bloomWaterG,
    Expression<int>? bloomS,
    Expression<int>? pours,
    Expression<int>? totalTimeS,
    Expression<int>? steepS,
    Expression<String>? vessel,
    Expression<String>? additions,
    Expression<bool>? rinse,
    Expression<String>? steeps,
    Expression<bool>? inverted,
    Expression<bool>? concentrate,
    Expression<double>? dilutionG,
    Expression<String>? machine,
    Expression<double>? rating,
    Expression<String>? taste,
    Expression<String>? notes,
    Expression<String>? beanId,
    Expression<String>? teaId,
    Expression<String>? bagShares,
    Expression<String>? basedOnBrewId,
    Expression<String>? flavors,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (brewedAt != null) 'brewed_at': brewedAt,
      if (doseG != null) 'dose_g': doseG,
      if (method != null) 'method': method,
      if (yieldG != null) 'yield_g': yieldG,
      if (shotTimeS != null) 'shot_time_s': shotTimeS,
      if (grindSetting != null) 'grind_setting': grindSetting,
      if (waterTempC != null) 'water_temp_c': waterTempC,
      if (pressureBar != null) 'pressure_bar': pressureBar,
      if (preinfusionS != null) 'preinfusion_s': preinfusionS,
      if (waterG != null) 'water_g': waterG,
      if (bloomWaterG != null) 'bloom_water_g': bloomWaterG,
      if (bloomS != null) 'bloom_s': bloomS,
      if (pours != null) 'pours': pours,
      if (totalTimeS != null) 'total_time_s': totalTimeS,
      if (steepS != null) 'steep_s': steepS,
      if (vessel != null) 'vessel': vessel,
      if (additions != null) 'additions': additions,
      if (rinse != null) 'rinse': rinse,
      if (steeps != null) 'steeps': steeps,
      if (inverted != null) 'inverted': inverted,
      if (concentrate != null) 'concentrate': concentrate,
      if (dilutionG != null) 'dilution_g': dilutionG,
      if (machine != null) 'machine': machine,
      if (rating != null) 'rating': rating,
      if (taste != null) 'taste': taste,
      if (notes != null) 'notes': notes,
      if (beanId != null) 'bean_id': beanId,
      if (teaId != null) 'tea_id': teaId,
      if (bagShares != null) 'bag_shares': bagShares,
      if (basedOnBrewId != null) 'based_on_brew_id': basedOnBrewId,
      if (flavors != null) 'flavors': flavors,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BrewsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? brewedAt,
    Value<double>? doseG,
    Value<BrewMethod>? method,
    Value<double?>? yieldG,
    Value<int?>? shotTimeS,
    Value<String?>? grindSetting,
    Value<double?>? waterTempC,
    Value<double?>? pressureBar,
    Value<int?>? preinfusionS,
    Value<double?>? waterG,
    Value<double?>? bloomWaterG,
    Value<int?>? bloomS,
    Value<int?>? pours,
    Value<int?>? totalTimeS,
    Value<int?>? steepS,
    Value<Vessel?>? vessel,
    Value<List<TeaAddition>>? additions,
    Value<bool?>? rinse,
    Value<List<Steep>>? steeps,
    Value<bool?>? inverted,
    Value<bool?>? concentrate,
    Value<double?>? dilutionG,
    Value<String?>? machine,
    Value<double?>? rating,
    Value<Taste?>? taste,
    Value<String?>? notes,
    Value<String?>? beanId,
    Value<String?>? teaId,
    Value<List<BagShare>>? bagShares,
    Value<String?>? basedOnBrewId,
    Value<List<FlavorTag>>? flavors,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return BrewsCompanion(
      id: id ?? this.id,
      brewedAt: brewedAt ?? this.brewedAt,
      doseG: doseG ?? this.doseG,
      method: method ?? this.method,
      yieldG: yieldG ?? this.yieldG,
      shotTimeS: shotTimeS ?? this.shotTimeS,
      grindSetting: grindSetting ?? this.grindSetting,
      waterTempC: waterTempC ?? this.waterTempC,
      pressureBar: pressureBar ?? this.pressureBar,
      preinfusionS: preinfusionS ?? this.preinfusionS,
      waterG: waterG ?? this.waterG,
      bloomWaterG: bloomWaterG ?? this.bloomWaterG,
      bloomS: bloomS ?? this.bloomS,
      pours: pours ?? this.pours,
      totalTimeS: totalTimeS ?? this.totalTimeS,
      steepS: steepS ?? this.steepS,
      vessel: vessel ?? this.vessel,
      additions: additions ?? this.additions,
      rinse: rinse ?? this.rinse,
      steeps: steeps ?? this.steeps,
      inverted: inverted ?? this.inverted,
      concentrate: concentrate ?? this.concentrate,
      dilutionG: dilutionG ?? this.dilutionG,
      machine: machine ?? this.machine,
      rating: rating ?? this.rating,
      taste: taste ?? this.taste,
      notes: notes ?? this.notes,
      beanId: beanId ?? this.beanId,
      teaId: teaId ?? this.teaId,
      bagShares: bagShares ?? this.bagShares,
      basedOnBrewId: basedOnBrewId ?? this.basedOnBrewId,
      flavors: flavors ?? this.flavors,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (brewedAt.present) {
      map['brewed_at'] = Variable<DateTime>(brewedAt.value);
    }
    if (doseG.present) {
      map['dose_g'] = Variable<double>(doseG.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(
        $BrewsTable.$convertermethod.toSql(method.value),
      );
    }
    if (yieldG.present) {
      map['yield_g'] = Variable<double>(yieldG.value);
    }
    if (shotTimeS.present) {
      map['shot_time_s'] = Variable<int>(shotTimeS.value);
    }
    if (grindSetting.present) {
      map['grind_setting'] = Variable<String>(grindSetting.value);
    }
    if (waterTempC.present) {
      map['water_temp_c'] = Variable<double>(waterTempC.value);
    }
    if (pressureBar.present) {
      map['pressure_bar'] = Variable<double>(pressureBar.value);
    }
    if (preinfusionS.present) {
      map['preinfusion_s'] = Variable<int>(preinfusionS.value);
    }
    if (waterG.present) {
      map['water_g'] = Variable<double>(waterG.value);
    }
    if (bloomWaterG.present) {
      map['bloom_water_g'] = Variable<double>(bloomWaterG.value);
    }
    if (bloomS.present) {
      map['bloom_s'] = Variable<int>(bloomS.value);
    }
    if (pours.present) {
      map['pours'] = Variable<int>(pours.value);
    }
    if (totalTimeS.present) {
      map['total_time_s'] = Variable<int>(totalTimeS.value);
    }
    if (steepS.present) {
      map['steep_s'] = Variable<int>(steepS.value);
    }
    if (vessel.present) {
      map['vessel'] = Variable<String>(
        $BrewsTable.$convertervesseln.toSql(vessel.value),
      );
    }
    if (additions.present) {
      map['additions'] = Variable<String>(
        $BrewsTable.$converteradditions.toSql(additions.value),
      );
    }
    if (rinse.present) {
      map['rinse'] = Variable<bool>(rinse.value);
    }
    if (steeps.present) {
      map['steeps'] = Variable<String>(
        $BrewsTable.$convertersteeps.toSql(steeps.value),
      );
    }
    if (inverted.present) {
      map['inverted'] = Variable<bool>(inverted.value);
    }
    if (concentrate.present) {
      map['concentrate'] = Variable<bool>(concentrate.value);
    }
    if (dilutionG.present) {
      map['dilution_g'] = Variable<double>(dilutionG.value);
    }
    if (machine.present) {
      map['machine'] = Variable<String>(machine.value);
    }
    if (rating.present) {
      map['rating'] = Variable<double>(rating.value);
    }
    if (taste.present) {
      map['taste'] = Variable<String>(
        $BrewsTable.$convertertasten.toSql(taste.value),
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (beanId.present) {
      map['bean_id'] = Variable<String>(beanId.value);
    }
    if (teaId.present) {
      map['tea_id'] = Variable<String>(teaId.value);
    }
    if (bagShares.present) {
      map['bag_shares'] = Variable<String>(
        $BrewsTable.$converterbagShares.toSql(bagShares.value),
      );
    }
    if (basedOnBrewId.present) {
      map['based_on_brew_id'] = Variable<String>(basedOnBrewId.value);
    }
    if (flavors.present) {
      map['flavors'] = Variable<String>(
        $BrewsTable.$converterflavors.toSql(flavors.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
    return (StringBuffer('BrewsCompanion(')
          ..write('id: $id, ')
          ..write('brewedAt: $brewedAt, ')
          ..write('doseG: $doseG, ')
          ..write('method: $method, ')
          ..write('yieldG: $yieldG, ')
          ..write('shotTimeS: $shotTimeS, ')
          ..write('grindSetting: $grindSetting, ')
          ..write('waterTempC: $waterTempC, ')
          ..write('pressureBar: $pressureBar, ')
          ..write('preinfusionS: $preinfusionS, ')
          ..write('waterG: $waterG, ')
          ..write('bloomWaterG: $bloomWaterG, ')
          ..write('bloomS: $bloomS, ')
          ..write('pours: $pours, ')
          ..write('totalTimeS: $totalTimeS, ')
          ..write('steepS: $steepS, ')
          ..write('vessel: $vessel, ')
          ..write('additions: $additions, ')
          ..write('rinse: $rinse, ')
          ..write('steeps: $steeps, ')
          ..write('inverted: $inverted, ')
          ..write('concentrate: $concentrate, ')
          ..write('dilutionG: $dilutionG, ')
          ..write('machine: $machine, ')
          ..write('rating: $rating, ')
          ..write('taste: $taste, ')
          ..write('notes: $notes, ')
          ..write('beanId: $beanId, ')
          ..write('teaId: $teaId, ')
          ..write('bagShares: $bagShares, ')
          ..write('basedOnBrewId: $basedOnBrewId, ')
          ..write('flavors: $flavors, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BeansTable extends Beans with TableInfo<$BeansTable, BeanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BeansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _roasterMeta = const VerificationMeta(
    'roaster',
  );
  @override
  late final GeneratedColumn<String> roaster = GeneratedColumn<String>(
    'roaster',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RoastLevel?, String> roastLevel =
      GeneratedColumn<String>(
        'roast_level',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<RoastLevel?>($BeansTable.$converterroastLeveln);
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
    name,
    roaster,
    origin,
    roastLevel,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'beans';
  @override
  VerificationContext validateIntegrity(
    Insertable<BeanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('roaster')) {
      context.handle(
        _roasterMeta,
        roaster.isAcceptableOrUnknown(data['roaster']!, _roasterMeta),
      );
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
  BeanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BeanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      roaster: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}roaster'],
      ),
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      roastLevel: $BeansTable.$converterroastLeveln.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}roast_level'],
        ),
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $BeansTable createAlias(String alias) {
    return $BeansTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RoastLevel, String, String> $converterroastLevel =
      const EnumNameConverter<RoastLevel>(RoastLevel.values);
  static JsonTypeConverter2<RoastLevel?, String?, String?>
  $converterroastLeveln = JsonTypeConverter2.asNullable($converterroastLevel);
}

class BeanRow extends DataClass implements Insertable<BeanRow> {
  final String id;
  final String name;
  final String? roaster;
  final String? origin;
  final RoastLevel? roastLevel;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const BeanRow({
    required this.id,
    required this.name,
    this.roaster,
    this.origin,
    this.roastLevel,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || roaster != null) {
      map['roaster'] = Variable<String>(roaster);
    }
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    if (!nullToAbsent || roastLevel != null) {
      map['roast_level'] = Variable<String>(
        $BeansTable.$converterroastLeveln.toSql(roastLevel),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  BeansCompanion toCompanion(bool nullToAbsent) {
    return BeansCompanion(
      id: Value(id),
      name: Value(name),
      roaster: roaster == null && nullToAbsent
          ? const Value.absent()
          : Value(roaster),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      roastLevel: roastLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(roastLevel),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory BeanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BeanRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      roaster: serializer.fromJson<String?>(json['roaster']),
      origin: serializer.fromJson<String?>(json['origin']),
      roastLevel: $BeansTable.$converterroastLeveln.fromJson(
        serializer.fromJson<String?>(json['roastLevel']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'roaster': serializer.toJson<String?>(roaster),
      'origin': serializer.toJson<String?>(origin),
      'roastLevel': serializer.toJson<String?>(
        $BeansTable.$converterroastLeveln.toJson(roastLevel),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  BeanRow copyWith({
    String? id,
    String? name,
    Value<String?> roaster = const Value.absent(),
    Value<String?> origin = const Value.absent(),
    Value<RoastLevel?> roastLevel = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => BeanRow(
    id: id ?? this.id,
    name: name ?? this.name,
    roaster: roaster.present ? roaster.value : this.roaster,
    origin: origin.present ? origin.value : this.origin,
    roastLevel: roastLevel.present ? roastLevel.value : this.roastLevel,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  BeanRow copyWithCompanion(BeansCompanion data) {
    return BeanRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      roaster: data.roaster.present ? data.roaster.value : this.roaster,
      origin: data.origin.present ? data.origin.value : this.origin,
      roastLevel: data.roastLevel.present
          ? data.roastLevel.value
          : this.roastLevel,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BeanRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('roaster: $roaster, ')
          ..write('origin: $origin, ')
          ..write('roastLevel: $roastLevel, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    roaster,
    origin,
    roastLevel,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BeanRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.roaster == this.roaster &&
          other.origin == this.origin &&
          other.roastLevel == this.roastLevel &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class BeansCompanion extends UpdateCompanion<BeanRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> roaster;
  final Value<String?> origin;
  final Value<RoastLevel?> roastLevel;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const BeansCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.roaster = const Value.absent(),
    this.origin = const Value.absent(),
    this.roastLevel = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BeansCompanion.insert({
    required String id,
    required String name,
    this.roaster = const Value.absent(),
    this.origin = const Value.absent(),
    this.roastLevel = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BeanRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? roaster,
    Expression<String>? origin,
    Expression<String>? roastLevel,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (roaster != null) 'roaster': roaster,
      if (origin != null) 'origin': origin,
      if (roastLevel != null) 'roast_level': roastLevel,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BeansCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? roaster,
    Value<String?>? origin,
    Value<RoastLevel?>? roastLevel,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return BeansCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      roaster: roaster ?? this.roaster,
      origin: origin ?? this.origin,
      roastLevel: roastLevel ?? this.roastLevel,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (roaster.present) {
      map['roaster'] = Variable<String>(roaster.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (roastLevel.present) {
      map['roast_level'] = Variable<String>(
        $BeansTable.$converterroastLeveln.toSql(roastLevel.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
    return (StringBuffer('BeansCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('roaster: $roaster, ')
          ..write('origin: $origin, ')
          ..write('roastLevel: $roastLevel, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BagsTable extends Bags with TableInfo<$BagsTable, BagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _beanIdMeta = const VerificationMeta('beanId');
  @override
  late final GeneratedColumn<String> beanId = GeneratedColumn<String>(
    'bean_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roastDateMeta = const VerificationMeta(
    'roastDate',
  );
  @override
  late final GeneratedColumn<DateTime> roastDate = GeneratedColumn<DateTime>(
    'roast_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeGMeta = const VerificationMeta('sizeG');
  @override
  late final GeneratedColumn<double> sizeG = GeneratedColumn<double>(
    'size_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
    beanId,
    roastDate,
    sizeG,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bags';
  @override
  VerificationContext validateIntegrity(
    Insertable<BagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('bean_id')) {
      context.handle(
        _beanIdMeta,
        beanId.isAcceptableOrUnknown(data['bean_id']!, _beanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_beanIdMeta);
    }
    if (data.containsKey('roast_date')) {
      context.handle(
        _roastDateMeta,
        roastDate.isAcceptableOrUnknown(data['roast_date']!, _roastDateMeta),
      );
    }
    if (data.containsKey('size_g')) {
      context.handle(
        _sizeGMeta,
        sizeG.isAcceptableOrUnknown(data['size_g']!, _sizeGMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
  BagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BagRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      beanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bean_id'],
      )!,
      roastDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}roast_date'],
      ),
      sizeG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}size_g'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $BagsTable createAlias(String alias) {
    return $BagsTable(attachedDatabase, alias);
  }
}

class BagRow extends DataClass implements Insertable<BagRow> {
  final String id;

  /// The bean this is a bag of. Not a hard link: see [Beans].
  final String beanId;
  final DateTime? roastDate;
  final double? sizeG;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const BagRow({
    required this.id,
    required this.beanId,
    this.roastDate,
    this.sizeG,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['bean_id'] = Variable<String>(beanId);
    if (!nullToAbsent || roastDate != null) {
      map['roast_date'] = Variable<DateTime>(roastDate);
    }
    if (!nullToAbsent || sizeG != null) {
      map['size_g'] = Variable<double>(sizeG);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  BagsCompanion toCompanion(bool nullToAbsent) {
    return BagsCompanion(
      id: Value(id),
      beanId: Value(beanId),
      roastDate: roastDate == null && nullToAbsent
          ? const Value.absent()
          : Value(roastDate),
      sizeG: sizeG == null && nullToAbsent
          ? const Value.absent()
          : Value(sizeG),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory BagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BagRow(
      id: serializer.fromJson<String>(json['id']),
      beanId: serializer.fromJson<String>(json['beanId']),
      roastDate: serializer.fromJson<DateTime?>(json['roastDate']),
      sizeG: serializer.fromJson<double?>(json['sizeG']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'beanId': serializer.toJson<String>(beanId),
      'roastDate': serializer.toJson<DateTime?>(roastDate),
      'sizeG': serializer.toJson<double?>(sizeG),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  BagRow copyWith({
    String? id,
    String? beanId,
    Value<DateTime?> roastDate = const Value.absent(),
    Value<double?> sizeG = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => BagRow(
    id: id ?? this.id,
    beanId: beanId ?? this.beanId,
    roastDate: roastDate.present ? roastDate.value : this.roastDate,
    sizeG: sizeG.present ? sizeG.value : this.sizeG,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  BagRow copyWithCompanion(BagsCompanion data) {
    return BagRow(
      id: data.id.present ? data.id.value : this.id,
      beanId: data.beanId.present ? data.beanId.value : this.beanId,
      roastDate: data.roastDate.present ? data.roastDate.value : this.roastDate,
      sizeG: data.sizeG.present ? data.sizeG.value : this.sizeG,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BagRow(')
          ..write('id: $id, ')
          ..write('beanId: $beanId, ')
          ..write('roastDate: $roastDate, ')
          ..write('sizeG: $sizeG, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    beanId,
    roastDate,
    sizeG,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BagRow &&
          other.id == this.id &&
          other.beanId == this.beanId &&
          other.roastDate == this.roastDate &&
          other.sizeG == this.sizeG &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class BagsCompanion extends UpdateCompanion<BagRow> {
  final Value<String> id;
  final Value<String> beanId;
  final Value<DateTime?> roastDate;
  final Value<double?> sizeG;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const BagsCompanion({
    this.id = const Value.absent(),
    this.beanId = const Value.absent(),
    this.roastDate = const Value.absent(),
    this.sizeG = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BagsCompanion.insert({
    required String id,
    required String beanId,
    this.roastDate = const Value.absent(),
    this.sizeG = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       beanId = Value(beanId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BagRow> custom({
    Expression<String>? id,
    Expression<String>? beanId,
    Expression<DateTime>? roastDate,
    Expression<double>? sizeG,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (beanId != null) 'bean_id': beanId,
      if (roastDate != null) 'roast_date': roastDate,
      if (sizeG != null) 'size_g': sizeG,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BagsCompanion copyWith({
    Value<String>? id,
    Value<String>? beanId,
    Value<DateTime?>? roastDate,
    Value<double?>? sizeG,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return BagsCompanion(
      id: id ?? this.id,
      beanId: beanId ?? this.beanId,
      roastDate: roastDate ?? this.roastDate,
      sizeG: sizeG ?? this.sizeG,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (beanId.present) {
      map['bean_id'] = Variable<String>(beanId.value);
    }
    if (roastDate.present) {
      map['roast_date'] = Variable<DateTime>(roastDate.value);
    }
    if (sizeG.present) {
      map['size_g'] = Variable<double>(sizeG.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
    return (StringBuffer('BagsCompanion(')
          ..write('id: $id, ')
          ..write('beanId: $beanId, ')
          ..write('roastDate: $roastDate, ')
          ..write('sizeG: $sizeG, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TeasTable extends Teas with TableInfo<$TeasTable, TeaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TeasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  @override
  late final GeneratedColumnWithTypeConverter<TeaType?, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<TeaType?>($TeasTable.$convertertypen);
  static const VerificationMeta _vendorMeta = const VerificationMeta('vendor');
  @override
  late final GeneratedColumn<String> vendor = GeneratedColumn<String>(
    'vendor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _harvestYearMeta = const VerificationMeta(
    'harvestYear',
  );
  @override
  late final GeneratedColumn<int> harvestYear = GeneratedColumn<int>(
    'harvest_year',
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
    name,
    type,
    vendor,
    origin,
    harvestYear,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'teas';
  @override
  VerificationContext validateIntegrity(
    Insertable<TeaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('vendor')) {
      context.handle(
        _vendorMeta,
        vendor.isAcceptableOrUnknown(data['vendor']!, _vendorMeta),
      );
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('harvest_year')) {
      context.handle(
        _harvestYearMeta,
        harvestYear.isAcceptableOrUnknown(
          data['harvest_year']!,
          _harvestYearMeta,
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
  TeaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TeaRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: $TeasTable.$convertertypen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        ),
      ),
      vendor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vendor'],
      ),
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      harvestYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harvest_year'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TeasTable createAlias(String alias) {
    return $TeasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TeaType, String, String> $convertertype =
      const EnumNameConverter<TeaType>(TeaType.values);
  static JsonTypeConverter2<TeaType?, String?, String?> $convertertypen =
      JsonTypeConverter2.asNullable($convertertype);
}

class TeaRow extends DataClass implements Insertable<TeaRow> {
  final String id;
  final String name;
  final TeaType? type;
  final String? vendor;
  final String? origin;
  final int? harvestYear;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const TeaRow({
    required this.id,
    required this.name,
    this.type,
    this.vendor,
    this.origin,
    this.harvestYear,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>($TeasTable.$convertertypen.toSql(type));
    }
    if (!nullToAbsent || vendor != null) {
      map['vendor'] = Variable<String>(vendor);
    }
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    if (!nullToAbsent || harvestYear != null) {
      map['harvest_year'] = Variable<int>(harvestYear);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  TeasCompanion toCompanion(bool nullToAbsent) {
    return TeasCompanion(
      id: Value(id),
      name: Value(name),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      vendor: vendor == null && nullToAbsent
          ? const Value.absent()
          : Value(vendor),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      harvestYear: harvestYear == null && nullToAbsent
          ? const Value.absent()
          : Value(harvestYear),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory TeaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TeaRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: $TeasTable.$convertertypen.fromJson(
        serializer.fromJson<String?>(json['type']),
      ),
      vendor: serializer.fromJson<String?>(json['vendor']),
      origin: serializer.fromJson<String?>(json['origin']),
      harvestYear: serializer.fromJson<int?>(json['harvestYear']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String?>(
        $TeasTable.$convertertypen.toJson(type),
      ),
      'vendor': serializer.toJson<String?>(vendor),
      'origin': serializer.toJson<String?>(origin),
      'harvestYear': serializer.toJson<int?>(harvestYear),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  TeaRow copyWith({
    String? id,
    String? name,
    Value<TeaType?> type = const Value.absent(),
    Value<String?> vendor = const Value.absent(),
    Value<String?> origin = const Value.absent(),
    Value<int?> harvestYear = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => TeaRow(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type.present ? type.value : this.type,
    vendor: vendor.present ? vendor.value : this.vendor,
    origin: origin.present ? origin.value : this.origin,
    harvestYear: harvestYear.present ? harvestYear.value : this.harvestYear,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  TeaRow copyWithCompanion(TeasCompanion data) {
    return TeaRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      vendor: data.vendor.present ? data.vendor.value : this.vendor,
      origin: data.origin.present ? data.origin.value : this.origin,
      harvestYear: data.harvestYear.present
          ? data.harvestYear.value
          : this.harvestYear,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TeaRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('vendor: $vendor, ')
          ..write('origin: $origin, ')
          ..write('harvestYear: $harvestYear, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    vendor,
    origin,
    harvestYear,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TeaRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.vendor == this.vendor &&
          other.origin == this.origin &&
          other.harvestYear == this.harvestYear &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class TeasCompanion extends UpdateCompanion<TeaRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<TeaType?> type;
  final Value<String?> vendor;
  final Value<String?> origin;
  final Value<int?> harvestYear;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const TeasCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.vendor = const Value.absent(),
    this.origin = const Value.absent(),
    this.harvestYear = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TeasCompanion.insert({
    required String id,
    required String name,
    this.type = const Value.absent(),
    this.vendor = const Value.absent(),
    this.origin = const Value.absent(),
    this.harvestYear = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TeaRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? vendor,
    Expression<String>? origin,
    Expression<int>? harvestYear,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (vendor != null) 'vendor': vendor,
      if (origin != null) 'origin': origin,
      if (harvestYear != null) 'harvest_year': harvestYear,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TeasCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<TeaType?>? type,
    Value<String?>? vendor,
    Value<String?>? origin,
    Value<int?>? harvestYear,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return TeasCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      vendor: vendor ?? this.vendor,
      origin: origin ?? this.origin,
      harvestYear: harvestYear ?? this.harvestYear,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $TeasTable.$convertertypen.toSql(type.value),
      );
    }
    if (vendor.present) {
      map['vendor'] = Variable<String>(vendor.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (harvestYear.present) {
      map['harvest_year'] = Variable<int>(harvestYear.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
    return (StringBuffer('TeasCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('vendor: $vendor, ')
          ..write('origin: $origin, ')
          ..write('harvestYear: $harvestYear, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BrewsTable brews = $BrewsTable(this);
  late final $BeansTable beans = $BeansTable(this);
  late final $BagsTable bags = $BagsTable(this);
  late final $TeasTable teas = $TeasTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    brews,
    beans,
    bags,
    teas,
  ];
}

typedef $$BrewsTableCreateCompanionBuilder = BrewsCompanion Function({
  required String id,
  required DateTime brewedAt,
  required double doseG,
  Value<BrewMethod> method,
  Value<double?> yieldG,
  Value<int?> shotTimeS,
  Value<String?> grindSetting,
  Value<double?> waterTempC,
  Value<double?> pressureBar,
  Value<int?> preinfusionS,
  Value<double?> waterG,
  Value<double?> bloomWaterG,
  Value<int?> bloomS,
  Value<int?> pours,
  Value<int?> totalTimeS,
  Value<int?> steepS,
  Value<Vessel?> vessel,
  Value<List<TeaAddition>> additions,
  Value<bool?> rinse,
  Value<List<Steep>> steeps,
  Value<bool?> inverted,
  Value<bool?> concentrate,
  Value<double?> dilutionG,
  Value<String?> machine,
  Value<double?> rating,
  Value<Taste?> taste,
  Value<String?> notes,
  Value<String?> beanId,
  Value<String?> teaId,
  Value<List<BagShare>> bagShares,
  Value<String?> basedOnBrewId,
  Value<List<FlavorTag>> flavors,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$BrewsTableUpdateCompanionBuilder = BrewsCompanion Function({
  Value<String> id,
  Value<DateTime> brewedAt,
  Value<double> doseG,
  Value<BrewMethod> method,
  Value<double?> yieldG,
  Value<int?> shotTimeS,
  Value<String?> grindSetting,
  Value<double?> waterTempC,
  Value<double?> pressureBar,
  Value<int?> preinfusionS,
  Value<double?> waterG,
  Value<double?> bloomWaterG,
  Value<int?> bloomS,
  Value<int?> pours,
  Value<int?> totalTimeS,
  Value<int?> steepS,
  Value<Vessel?> vessel,
  Value<List<TeaAddition>> additions,
  Value<bool?> rinse,
  Value<List<Steep>> steeps,
  Value<bool?> inverted,
  Value<bool?> concentrate,
  Value<double?> dilutionG,
  Value<String?> machine,
  Value<double?> rating,
  Value<Taste?> taste,
  Value<String?> notes,
  Value<String?> beanId,
  Value<String?> teaId,
  Value<List<BagShare>> bagShares,
  Value<String?> basedOnBrewId,
  Value<List<FlavorTag>> flavors,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$BrewsTableFilterComposer extends Composer<_$AppDatabase, $BrewsTable> {
  $$BrewsTableFilterComposer({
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

  ColumnFilters<DateTime> get brewedAt => $composableBuilder(
    column: $table.brewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get doseG => $composableBuilder(
    column: $table.doseG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BrewMethod, BrewMethod, String> get method =>
      $composableBuilder(
        column: $table.method,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get yieldG => $composableBuilder(
    column: $table.yieldG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shotTimeS => $composableBuilder(
    column: $table.shotTimeS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grindSetting => $composableBuilder(
    column: $table.grindSetting,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waterTempC => $composableBuilder(
    column: $table.waterTempC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pressureBar => $composableBuilder(
    column: $table.pressureBar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get preinfusionS => $composableBuilder(
    column: $table.preinfusionS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waterG => $composableBuilder(
    column: $table.waterG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bloomWaterG => $composableBuilder(
    column: $table.bloomWaterG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bloomS => $composableBuilder(
    column: $table.bloomS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pours => $composableBuilder(
    column: $table.pours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalTimeS => $composableBuilder(
    column: $table.totalTimeS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get steepS => $composableBuilder(
    column: $table.steepS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Vessel?, Vessel, String> get vessel =>
      $composableBuilder(
        column: $table.vessel,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<List<TeaAddition>, List<TeaAddition>, String>
  get additions => $composableBuilder(
    column: $table.additions,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get rinse => $composableBuilder(
    column: $table.rinse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<Steep>, List<Steep>, String> get steeps =>
      $composableBuilder(
        column: $table.steeps,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get inverted => $composableBuilder(
    column: $table.inverted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get concentrate => $composableBuilder(
    column: $table.concentrate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dilutionG => $composableBuilder(
    column: $table.dilutionG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get machine => $composableBuilder(
    column: $table.machine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Taste?, Taste, String> get taste =>
      $composableBuilder(
        column: $table.taste,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get beanId => $composableBuilder(
    column: $table.beanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get teaId => $composableBuilder(
    column: $table.teaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<BagShare>, List<BagShare>, String>
  get bagShares => $composableBuilder(
    column: $table.bagShares,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get basedOnBrewId => $composableBuilder(
    column: $table.basedOnBrewId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<FlavorTag>, List<FlavorTag>, String>
  get flavors => $composableBuilder(
    column: $table.flavors,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BrewsTableOrderingComposer
    extends Composer<_$AppDatabase, $BrewsTable> {
  $$BrewsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get brewedAt => $composableBuilder(
    column: $table.brewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get doseG => $composableBuilder(
    column: $table.doseG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get yieldG => $composableBuilder(
    column: $table.yieldG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shotTimeS => $composableBuilder(
    column: $table.shotTimeS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grindSetting => $composableBuilder(
    column: $table.grindSetting,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waterTempC => $composableBuilder(
    column: $table.waterTempC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pressureBar => $composableBuilder(
    column: $table.pressureBar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get preinfusionS => $composableBuilder(
    column: $table.preinfusionS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waterG => $composableBuilder(
    column: $table.waterG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bloomWaterG => $composableBuilder(
    column: $table.bloomWaterG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bloomS => $composableBuilder(
    column: $table.bloomS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pours => $composableBuilder(
    column: $table.pours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalTimeS => $composableBuilder(
    column: $table.totalTimeS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get steepS => $composableBuilder(
    column: $table.steepS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vessel => $composableBuilder(
    column: $table.vessel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get additions => $composableBuilder(
    column: $table.additions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get rinse => $composableBuilder(
    column: $table.rinse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get steeps => $composableBuilder(
    column: $table.steeps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get inverted => $composableBuilder(
    column: $table.inverted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get concentrate => $composableBuilder(
    column: $table.concentrate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dilutionG => $composableBuilder(
    column: $table.dilutionG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get machine => $composableBuilder(
    column: $table.machine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taste => $composableBuilder(
    column: $table.taste,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get beanId => $composableBuilder(
    column: $table.beanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get teaId => $composableBuilder(
    column: $table.teaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bagShares => $composableBuilder(
    column: $table.bagShares,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get basedOnBrewId => $composableBuilder(
    column: $table.basedOnBrewId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flavors => $composableBuilder(
    column: $table.flavors,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BrewsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BrewsTable> {
  $$BrewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get brewedAt =>
      $composableBuilder(column: $table.brewedAt, builder: (column) => column);

  GeneratedColumn<double> get doseG =>
      $composableBuilder(column: $table.doseG, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BrewMethod, String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<double> get yieldG =>
      $composableBuilder(column: $table.yieldG, builder: (column) => column);

  GeneratedColumn<int> get shotTimeS =>
      $composableBuilder(column: $table.shotTimeS, builder: (column) => column);

  GeneratedColumn<String> get grindSetting => $composableBuilder(
    column: $table.grindSetting,
    builder: (column) => column,
  );

  GeneratedColumn<double> get waterTempC => $composableBuilder(
    column: $table.waterTempC,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pressureBar => $composableBuilder(
    column: $table.pressureBar,
    builder: (column) => column,
  );

  GeneratedColumn<int> get preinfusionS => $composableBuilder(
    column: $table.preinfusionS,
    builder: (column) => column,
  );

  GeneratedColumn<double> get waterG =>
      $composableBuilder(column: $table.waterG, builder: (column) => column);

  GeneratedColumn<double> get bloomWaterG => $composableBuilder(
    column: $table.bloomWaterG,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bloomS =>
      $composableBuilder(column: $table.bloomS, builder: (column) => column);

  GeneratedColumn<int> get pours =>
      $composableBuilder(column: $table.pours, builder: (column) => column);

  GeneratedColumn<int> get totalTimeS => $composableBuilder(
    column: $table.totalTimeS,
    builder: (column) => column,
  );

  GeneratedColumn<int> get steepS =>
      $composableBuilder(column: $table.steepS, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Vessel?, String> get vessel =>
      $composableBuilder(column: $table.vessel, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<TeaAddition>, String> get additions =>
      $composableBuilder(column: $table.additions, builder: (column) => column);

  GeneratedColumn<bool> get rinse =>
      $composableBuilder(column: $table.rinse, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<Steep>, String> get steeps =>
      $composableBuilder(column: $table.steeps, builder: (column) => column);

  GeneratedColumn<bool> get inverted =>
      $composableBuilder(column: $table.inverted, builder: (column) => column);

  GeneratedColumn<bool> get concentrate => $composableBuilder(
    column: $table.concentrate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get dilutionG =>
      $composableBuilder(column: $table.dilutionG, builder: (column) => column);

  GeneratedColumn<String> get machine =>
      $composableBuilder(column: $table.machine, builder: (column) => column);

  GeneratedColumn<double> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Taste?, String> get taste =>
      $composableBuilder(column: $table.taste, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get beanId =>
      $composableBuilder(column: $table.beanId, builder: (column) => column);

  GeneratedColumn<String> get teaId =>
      $composableBuilder(column: $table.teaId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<BagShare>, String> get bagShares =>
      $composableBuilder(column: $table.bagShares, builder: (column) => column);

  GeneratedColumn<String> get basedOnBrewId => $composableBuilder(
    column: $table.basedOnBrewId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<FlavorTag>, String> get flavors =>
      $composableBuilder(column: $table.flavors, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$BrewsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BrewsTable,
          BrewRow,
          $$BrewsTableFilterComposer,
          $$BrewsTableOrderingComposer,
          $$BrewsTableAnnotationComposer,
          $$BrewsTableCreateCompanionBuilder,
          $$BrewsTableUpdateCompanionBuilder,
          (BrewRow, BaseReferences<_$AppDatabase, $BrewsTable, BrewRow>),
          BrewRow,
          PrefetchHooks Function()
        > {
  $$BrewsTableTableManager(_$AppDatabase db, $BrewsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BrewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BrewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BrewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> brewedAt = const Value.absent(),
                Value<double> doseG = const Value.absent(),
                Value<BrewMethod> method = const Value.absent(),
                Value<double?> yieldG = const Value.absent(),
                Value<int?> shotTimeS = const Value.absent(),
                Value<String?> grindSetting = const Value.absent(),
                Value<double?> waterTempC = const Value.absent(),
                Value<double?> pressureBar = const Value.absent(),
                Value<int?> preinfusionS = const Value.absent(),
                Value<double?> waterG = const Value.absent(),
                Value<double?> bloomWaterG = const Value.absent(),
                Value<int?> bloomS = const Value.absent(),
                Value<int?> pours = const Value.absent(),
                Value<int?> totalTimeS = const Value.absent(),
                Value<int?> steepS = const Value.absent(),
                Value<Vessel?> vessel = const Value.absent(),
                Value<List<TeaAddition>> additions = const Value.absent(),
                Value<bool?> rinse = const Value.absent(),
                Value<List<Steep>> steeps = const Value.absent(),
                Value<bool?> inverted = const Value.absent(),
                Value<bool?> concentrate = const Value.absent(),
                Value<double?> dilutionG = const Value.absent(),
                Value<String?> machine = const Value.absent(),
                Value<double?> rating = const Value.absent(),
                Value<Taste?> taste = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> beanId = const Value.absent(),
                Value<String?> teaId = const Value.absent(),
                Value<List<BagShare>> bagShares = const Value.absent(),
                Value<String?> basedOnBrewId = const Value.absent(),
                Value<List<FlavorTag>> flavors = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BrewsCompanion(
                id: id,
                brewedAt: brewedAt,
                doseG: doseG,
                method: method,
                yieldG: yieldG,
                shotTimeS: shotTimeS,
                grindSetting: grindSetting,
                waterTempC: waterTempC,
                pressureBar: pressureBar,
                preinfusionS: preinfusionS,
                waterG: waterG,
                bloomWaterG: bloomWaterG,
                bloomS: bloomS,
                pours: pours,
                totalTimeS: totalTimeS,
                steepS: steepS,
                vessel: vessel,
                additions: additions,
                rinse: rinse,
                steeps: steeps,
                inverted: inverted,
                concentrate: concentrate,
                dilutionG: dilutionG,
                machine: machine,
                rating: rating,
                taste: taste,
                notes: notes,
                beanId: beanId,
                teaId: teaId,
                bagShares: bagShares,
                basedOnBrewId: basedOnBrewId,
                flavors: flavors,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime brewedAt,
                required double doseG,
                Value<BrewMethod> method = const Value.absent(),
                Value<double?> yieldG = const Value.absent(),
                Value<int?> shotTimeS = const Value.absent(),
                Value<String?> grindSetting = const Value.absent(),
                Value<double?> waterTempC = const Value.absent(),
                Value<double?> pressureBar = const Value.absent(),
                Value<int?> preinfusionS = const Value.absent(),
                Value<double?> waterG = const Value.absent(),
                Value<double?> bloomWaterG = const Value.absent(),
                Value<int?> bloomS = const Value.absent(),
                Value<int?> pours = const Value.absent(),
                Value<int?> totalTimeS = const Value.absent(),
                Value<int?> steepS = const Value.absent(),
                Value<Vessel?> vessel = const Value.absent(),
                Value<List<TeaAddition>> additions = const Value.absent(),
                Value<bool?> rinse = const Value.absent(),
                Value<List<Steep>> steeps = const Value.absent(),
                Value<bool?> inverted = const Value.absent(),
                Value<bool?> concentrate = const Value.absent(),
                Value<double?> dilutionG = const Value.absent(),
                Value<String?> machine = const Value.absent(),
                Value<double?> rating = const Value.absent(),
                Value<Taste?> taste = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> beanId = const Value.absent(),
                Value<String?> teaId = const Value.absent(),
                Value<List<BagShare>> bagShares = const Value.absent(),
                Value<String?> basedOnBrewId = const Value.absent(),
                Value<List<FlavorTag>> flavors = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BrewsCompanion.insert(
                id: id,
                brewedAt: brewedAt,
                doseG: doseG,
                method: method,
                yieldG: yieldG,
                shotTimeS: shotTimeS,
                grindSetting: grindSetting,
                waterTempC: waterTempC,
                pressureBar: pressureBar,
                preinfusionS: preinfusionS,
                waterG: waterG,
                bloomWaterG: bloomWaterG,
                bloomS: bloomS,
                pours: pours,
                totalTimeS: totalTimeS,
                steepS: steepS,
                vessel: vessel,
                additions: additions,
                rinse: rinse,
                steeps: steeps,
                inverted: inverted,
                concentrate: concentrate,
                dilutionG: dilutionG,
                machine: machine,
                rating: rating,
                taste: taste,
                notes: notes,
                beanId: beanId,
                teaId: teaId,
                bagShares: bagShares,
                basedOnBrewId: basedOnBrewId,
                flavors: flavors,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BrewsTable, BrewRow>(table),
                  BaseReferences<_$AppDatabase, $BrewsTable, BrewRow>(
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

typedef $$BrewsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BrewsTable,
      BrewRow,
      $$BrewsTableFilterComposer,
      $$BrewsTableOrderingComposer,
      $$BrewsTableAnnotationComposer,
      $$BrewsTableCreateCompanionBuilder,
      $$BrewsTableUpdateCompanionBuilder,
      (BrewRow, BaseReferences<_$AppDatabase, $BrewsTable, BrewRow>),
      BrewRow,
      PrefetchHooks Function()
    >;
typedef $$BeansTableCreateCompanionBuilder = BeansCompanion Function({
  required String id,
  required String name,
  Value<String?> roaster,
  Value<String?> origin,
  Value<RoastLevel?> roastLevel,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$BeansTableUpdateCompanionBuilder = BeansCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> roaster,
  Value<String?> origin,
  Value<RoastLevel?> roastLevel,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$BeansTableFilterComposer extends Composer<_$AppDatabase, $BeansTable> {
  $$BeansTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roaster => $composableBuilder(
    column: $table.roaster,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RoastLevel?, RoastLevel, String>
  get roastLevel => $composableBuilder(
    column: $table.roastLevel,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BeansTableOrderingComposer
    extends Composer<_$AppDatabase, $BeansTable> {
  $$BeansTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roaster => $composableBuilder(
    column: $table.roaster,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roastLevel => $composableBuilder(
    column: $table.roastLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BeansTableAnnotationComposer
    extends Composer<_$AppDatabase, $BeansTable> {
  $$BeansTableAnnotationComposer({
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

  GeneratedColumn<String> get roaster =>
      $composableBuilder(column: $table.roaster, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RoastLevel?, String> get roastLevel =>
      $composableBuilder(
        column: $table.roastLevel,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$BeansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BeansTable,
          BeanRow,
          $$BeansTableFilterComposer,
          $$BeansTableOrderingComposer,
          $$BeansTableAnnotationComposer,
          $$BeansTableCreateCompanionBuilder,
          $$BeansTableUpdateCompanionBuilder,
          (BeanRow, BaseReferences<_$AppDatabase, $BeansTable, BeanRow>),
          BeanRow,
          PrefetchHooks Function()
        > {
  $$BeansTableTableManager(_$AppDatabase db, $BeansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BeansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BeansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BeansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> roaster = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<RoastLevel?> roastLevel = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BeansCompanion(
                id: id,
                name: name,
                roaster: roaster,
                origin: origin,
                roastLevel: roastLevel,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> roaster = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<RoastLevel?> roastLevel = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BeansCompanion.insert(
                id: id,
                name: name,
                roaster: roaster,
                origin: origin,
                roastLevel: roastLevel,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BeansTable, BeanRow>(table),
                  BaseReferences<_$AppDatabase, $BeansTable, BeanRow>(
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

typedef $$BeansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BeansTable,
      BeanRow,
      $$BeansTableFilterComposer,
      $$BeansTableOrderingComposer,
      $$BeansTableAnnotationComposer,
      $$BeansTableCreateCompanionBuilder,
      $$BeansTableUpdateCompanionBuilder,
      (BeanRow, BaseReferences<_$AppDatabase, $BeansTable, BeanRow>),
      BeanRow,
      PrefetchHooks Function()
    >;
typedef $$BagsTableCreateCompanionBuilder = BagsCompanion Function({
  required String id,
  required String beanId,
  Value<DateTime?> roastDate,
  Value<double?> sizeG,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$BagsTableUpdateCompanionBuilder = BagsCompanion Function({
  Value<String> id,
  Value<String> beanId,
  Value<DateTime?> roastDate,
  Value<double?> sizeG,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$BagsTableFilterComposer extends Composer<_$AppDatabase, $BagsTable> {
  $$BagsTableFilterComposer({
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

  ColumnFilters<String> get beanId => $composableBuilder(
    column: $table.beanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get roastDate => $composableBuilder(
    column: $table.roastDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sizeG => $composableBuilder(
    column: $table.sizeG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BagsTableOrderingComposer extends Composer<_$AppDatabase, $BagsTable> {
  $$BagsTableOrderingComposer({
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

  ColumnOrderings<String> get beanId => $composableBuilder(
    column: $table.beanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get roastDate => $composableBuilder(
    column: $table.roastDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sizeG => $composableBuilder(
    column: $table.sizeG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BagsTable> {
  $$BagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get beanId =>
      $composableBuilder(column: $table.beanId, builder: (column) => column);

  GeneratedColumn<DateTime> get roastDate =>
      $composableBuilder(column: $table.roastDate, builder: (column) => column);

  GeneratedColumn<double> get sizeG =>
      $composableBuilder(column: $table.sizeG, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$BagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BagsTable,
          BagRow,
          $$BagsTableFilterComposer,
          $$BagsTableOrderingComposer,
          $$BagsTableAnnotationComposer,
          $$BagsTableCreateCompanionBuilder,
          $$BagsTableUpdateCompanionBuilder,
          (BagRow, BaseReferences<_$AppDatabase, $BagsTable, BagRow>),
          BagRow,
          PrefetchHooks Function()
        > {
  $$BagsTableTableManager(_$AppDatabase db, $BagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> beanId = const Value.absent(),
                Value<DateTime?> roastDate = const Value.absent(),
                Value<double?> sizeG = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BagsCompanion(
                id: id,
                beanId: beanId,
                roastDate: roastDate,
                sizeG: sizeG,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String beanId,
                Value<DateTime?> roastDate = const Value.absent(),
                Value<double?> sizeG = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BagsCompanion.insert(
                id: id,
                beanId: beanId,
                roastDate: roastDate,
                sizeG: sizeG,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BagsTable, BagRow>(table),
                  BaseReferences<_$AppDatabase, $BagsTable, BagRow>(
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

typedef $$BagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BagsTable,
      BagRow,
      $$BagsTableFilterComposer,
      $$BagsTableOrderingComposer,
      $$BagsTableAnnotationComposer,
      $$BagsTableCreateCompanionBuilder,
      $$BagsTableUpdateCompanionBuilder,
      (BagRow, BaseReferences<_$AppDatabase, $BagsTable, BagRow>),
      BagRow,
      PrefetchHooks Function()
    >;
typedef $$TeasTableCreateCompanionBuilder = TeasCompanion Function({
  required String id,
  required String name,
  Value<TeaType?> type,
  Value<String?> vendor,
  Value<String?> origin,
  Value<int?> harvestYear,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$TeasTableUpdateCompanionBuilder = TeasCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<TeaType?> type,
  Value<String?> vendor,
  Value<String?> origin,
  Value<int?> harvestYear,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$TeasTableFilterComposer extends Composer<_$AppDatabase, $TeasTable> {
  $$TeasTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TeaType?, TeaType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get vendor => $composableBuilder(
    column: $table.vendor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get harvestYear => $composableBuilder(
    column: $table.harvestYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TeasTableOrderingComposer extends Composer<_$AppDatabase, $TeasTable> {
  $$TeasTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vendor => $composableBuilder(
    column: $table.vendor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get harvestYear => $composableBuilder(
    column: $table.harvestYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TeasTableAnnotationComposer
    extends Composer<_$AppDatabase, $TeasTable> {
  $$TeasTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<TeaType?, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get vendor =>
      $composableBuilder(column: $table.vendor, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<int> get harvestYear => $composableBuilder(
    column: $table.harvestYear,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$TeasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TeasTable,
          TeaRow,
          $$TeasTableFilterComposer,
          $$TeasTableOrderingComposer,
          $$TeasTableAnnotationComposer,
          $$TeasTableCreateCompanionBuilder,
          $$TeasTableUpdateCompanionBuilder,
          (TeaRow, BaseReferences<_$AppDatabase, $TeasTable, TeaRow>),
          TeaRow,
          PrefetchHooks Function()
        > {
  $$TeasTableTableManager(_$AppDatabase db, $TeasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TeasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TeasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TeasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<TeaType?> type = const Value.absent(),
                Value<String?> vendor = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<int?> harvestYear = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TeasCompanion(
                id: id,
                name: name,
                type: type,
                vendor: vendor,
                origin: origin,
                harvestYear: harvestYear,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<TeaType?> type = const Value.absent(),
                Value<String?> vendor = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<int?> harvestYear = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TeasCompanion.insert(
                id: id,
                name: name,
                type: type,
                vendor: vendor,
                origin: origin,
                harvestYear: harvestYear,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TeasTable, TeaRow>(table),
                  BaseReferences<_$AppDatabase, $TeasTable, TeaRow>(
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

typedef $$TeasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TeasTable,
      TeaRow,
      $$TeasTableFilterComposer,
      $$TeasTableOrderingComposer,
      $$TeasTableAnnotationComposer,
      $$TeasTableCreateCompanionBuilder,
      $$TeasTableUpdateCompanionBuilder,
      (TeaRow, BaseReferences<_$AppDatabase, $TeasTable, TeaRow>),
      TeaRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BrewsTableTableManager get brews =>
      $$BrewsTableTableManager(_db, _db.brews);
  $$BeansTableTableManager get beans =>
      $$BeansTableTableManager(_db, _db.beans);
  $$BagsTableTableManager get bags => $$BagsTableTableManager(_db, _db.bags);
  $$TeasTableTableManager get teas => $$TeasTableTableManager(_db, _db.teas);
}
