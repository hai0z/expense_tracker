// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'savings_goal_model.dart';

// **************************************************************************
// RealmObjectGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
class SavingsGoalModel extends _SavingsGoalModel
    with RealmEntity, RealmObjectBase, RealmObject {
  SavingsGoalModel(
    String id,
    String name,
    double targetAmount,
    double currentAmount,
    String icon,
    int colorValue,
    bool isCompleted,
    DateTime createdAt,
    DateTime updatedAt, {
    String? walletId,
    DateTime? targetDate,
  }) {
    RealmObjectBase.set(this, 'id', id);
    RealmObjectBase.set(this, 'name', name);
    RealmObjectBase.set(this, 'targetAmount', targetAmount);
    RealmObjectBase.set(this, 'currentAmount', currentAmount);
    RealmObjectBase.set(this, 'walletId', walletId);
    RealmObjectBase.set(this, 'targetDate', targetDate);
    RealmObjectBase.set(this, 'icon', icon);
    RealmObjectBase.set(this, 'colorValue', colorValue);
    RealmObjectBase.set(this, 'isCompleted', isCompleted);
    RealmObjectBase.set(this, 'createdAt', createdAt);
    RealmObjectBase.set(this, 'updatedAt', updatedAt);
  }

  SavingsGoalModel._();

  @override
  String get id => RealmObjectBase.get<String>(this, 'id') as String;
  @override
  set id(String value) => RealmObjectBase.set(this, 'id', value);

  @override
  String get name => RealmObjectBase.get<String>(this, 'name') as String;
  @override
  set name(String value) => RealmObjectBase.set(this, 'name', value);

  @override
  double get targetAmount =>
      RealmObjectBase.get<double>(this, 'targetAmount') as double;
  @override
  set targetAmount(double value) =>
      RealmObjectBase.set(this, 'targetAmount', value);

  @override
  double get currentAmount =>
      RealmObjectBase.get<double>(this, 'currentAmount') as double;
  @override
  set currentAmount(double value) =>
      RealmObjectBase.set(this, 'currentAmount', value);

  @override
  String? get walletId =>
      RealmObjectBase.get<String>(this, 'walletId') as String?;
  @override
  set walletId(String? value) => RealmObjectBase.set(this, 'walletId', value);

  @override
  DateTime? get targetDate =>
      RealmObjectBase.get<DateTime>(this, 'targetDate') as DateTime?;
  @override
  set targetDate(DateTime? value) =>
      RealmObjectBase.set(this, 'targetDate', value);

  @override
  String get icon => RealmObjectBase.get<String>(this, 'icon') as String;
  @override
  set icon(String value) => RealmObjectBase.set(this, 'icon', value);

  @override
  int get colorValue => RealmObjectBase.get<int>(this, 'colorValue') as int;
  @override
  set colorValue(int value) => RealmObjectBase.set(this, 'colorValue', value);

  @override
  bool get isCompleted =>
      RealmObjectBase.get<bool>(this, 'isCompleted') as bool;
  @override
  set isCompleted(bool value) =>
      RealmObjectBase.set(this, 'isCompleted', value);

  @override
  DateTime get createdAt =>
      RealmObjectBase.get<DateTime>(this, 'createdAt') as DateTime;
  @override
  set createdAt(DateTime value) =>
      RealmObjectBase.set(this, 'createdAt', value);

  @override
  DateTime get updatedAt =>
      RealmObjectBase.get<DateTime>(this, 'updatedAt') as DateTime;
  @override
  set updatedAt(DateTime value) =>
      RealmObjectBase.set(this, 'updatedAt', value);

  @override
  Stream<RealmObjectChanges<SavingsGoalModel>> get changes =>
      RealmObjectBase.getChanges<SavingsGoalModel>(this);

  @override
  Stream<RealmObjectChanges<SavingsGoalModel>> changesFor([
    List<String>? keyPaths,
  ]) => RealmObjectBase.getChangesFor<SavingsGoalModel>(this, keyPaths);

  @override
  SavingsGoalModel freeze() =>
      RealmObjectBase.freezeObject<SavingsGoalModel>(this);

  EJsonValue toEJson() {
    return <String, dynamic>{
      'id': id.toEJson(),
      'name': name.toEJson(),
      'targetAmount': targetAmount.toEJson(),
      'currentAmount': currentAmount.toEJson(),
      'walletId': walletId.toEJson(),
      'targetDate': targetDate.toEJson(),
      'icon': icon.toEJson(),
      'colorValue': colorValue.toEJson(),
      'isCompleted': isCompleted.toEJson(),
      'createdAt': createdAt.toEJson(),
      'updatedAt': updatedAt.toEJson(),
    };
  }

  static EJsonValue _toEJson(SavingsGoalModel value) => value.toEJson();
  static SavingsGoalModel _fromEJson(EJsonValue ejson) {
    if (ejson is! Map<String, dynamic>) return raiseInvalidEJson(ejson);
    return switch (ejson) {
      {
        'id': EJsonValue id,
        'name': EJsonValue name,
        'targetAmount': EJsonValue targetAmount,
        'currentAmount': EJsonValue currentAmount,
        'icon': EJsonValue icon,
        'colorValue': EJsonValue colorValue,
        'isCompleted': EJsonValue isCompleted,
        'createdAt': EJsonValue createdAt,
        'updatedAt': EJsonValue updatedAt,
      } =>
        SavingsGoalModel(
          fromEJson(id),
          fromEJson(name),
          fromEJson(targetAmount),
          fromEJson(currentAmount),
          fromEJson(icon),
          fromEJson(colorValue),
          fromEJson(isCompleted),
          fromEJson(createdAt),
          fromEJson(updatedAt),
          walletId: fromEJson(ejson['walletId']),
          targetDate: fromEJson(ejson['targetDate']),
        ),
      _ => raiseInvalidEJson(ejson),
    };
  }

  static final schema = () {
    RealmObjectBase.registerFactory(SavingsGoalModel._);
    register(_toEJson, _fromEJson);
    return const SchemaObject(
      ObjectType.realmObject,
      SavingsGoalModel,
      'SavingsGoalModel',
      [
        SchemaProperty('id', RealmPropertyType.string, primaryKey: true),
        SchemaProperty('name', RealmPropertyType.string),
        SchemaProperty('targetAmount', RealmPropertyType.double),
        SchemaProperty('currentAmount', RealmPropertyType.double),
        SchemaProperty('walletId', RealmPropertyType.string, optional: true),
        SchemaProperty(
          'targetDate',
          RealmPropertyType.timestamp,
          optional: true,
        ),
        SchemaProperty('icon', RealmPropertyType.string),
        SchemaProperty('colorValue', RealmPropertyType.int),
        SchemaProperty('isCompleted', RealmPropertyType.bool),
        SchemaProperty('createdAt', RealmPropertyType.timestamp),
        SchemaProperty('updatedAt', RealmPropertyType.timestamp),
      ],
    );
  }();

  @override
  SchemaObject get objectSchema => RealmObjectBase.getSchema(this) ?? schema;
}
