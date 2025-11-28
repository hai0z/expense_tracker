// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_model.dart';

// **************************************************************************
// RealmObjectGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
class BudgetModel extends _BudgetModel
    with RealmEntity, RealmObjectBase, RealmObject {
  BudgetModel(
    String id,
    String name,
    double amount,
    double spent,
    String period,
    DateTime startDate,
    DateTime endDate,
    bool isActive,
    bool notifyOnExceed,
    double notifyAtPercent,
    DateTime createdAt,
    DateTime updatedAt, {
    String? categoryId,
    String? walletId,
  }) {
    RealmObjectBase.set(this, 'id', id);
    RealmObjectBase.set(this, 'name', name);
    RealmObjectBase.set(this, 'amount', amount);
    RealmObjectBase.set(this, 'spent', spent);
    RealmObjectBase.set(this, 'categoryId', categoryId);
    RealmObjectBase.set(this, 'walletId', walletId);
    RealmObjectBase.set(this, 'period', period);
    RealmObjectBase.set(this, 'startDate', startDate);
    RealmObjectBase.set(this, 'endDate', endDate);
    RealmObjectBase.set(this, 'isActive', isActive);
    RealmObjectBase.set(this, 'notifyOnExceed', notifyOnExceed);
    RealmObjectBase.set(this, 'notifyAtPercent', notifyAtPercent);
    RealmObjectBase.set(this, 'createdAt', createdAt);
    RealmObjectBase.set(this, 'updatedAt', updatedAt);
  }

  BudgetModel._();

  @override
  String get id => RealmObjectBase.get<String>(this, 'id') as String;
  @override
  set id(String value) => RealmObjectBase.set(this, 'id', value);

  @override
  String get name => RealmObjectBase.get<String>(this, 'name') as String;
  @override
  set name(String value) => RealmObjectBase.set(this, 'name', value);

  @override
  double get amount => RealmObjectBase.get<double>(this, 'amount') as double;
  @override
  set amount(double value) => RealmObjectBase.set(this, 'amount', value);

  @override
  double get spent => RealmObjectBase.get<double>(this, 'spent') as double;
  @override
  set spent(double value) => RealmObjectBase.set(this, 'spent', value);

  @override
  String? get categoryId =>
      RealmObjectBase.get<String>(this, 'categoryId') as String?;
  @override
  set categoryId(String? value) =>
      RealmObjectBase.set(this, 'categoryId', value);

  @override
  String? get walletId =>
      RealmObjectBase.get<String>(this, 'walletId') as String?;
  @override
  set walletId(String? value) => RealmObjectBase.set(this, 'walletId', value);

  @override
  String get period => RealmObjectBase.get<String>(this, 'period') as String;
  @override
  set period(String value) => RealmObjectBase.set(this, 'period', value);

  @override
  DateTime get startDate =>
      RealmObjectBase.get<DateTime>(this, 'startDate') as DateTime;
  @override
  set startDate(DateTime value) =>
      RealmObjectBase.set(this, 'startDate', value);

  @override
  DateTime get endDate =>
      RealmObjectBase.get<DateTime>(this, 'endDate') as DateTime;
  @override
  set endDate(DateTime value) => RealmObjectBase.set(this, 'endDate', value);

  @override
  bool get isActive => RealmObjectBase.get<bool>(this, 'isActive') as bool;
  @override
  set isActive(bool value) => RealmObjectBase.set(this, 'isActive', value);

  @override
  bool get notifyOnExceed =>
      RealmObjectBase.get<bool>(this, 'notifyOnExceed') as bool;
  @override
  set notifyOnExceed(bool value) =>
      RealmObjectBase.set(this, 'notifyOnExceed', value);

  @override
  double get notifyAtPercent =>
      RealmObjectBase.get<double>(this, 'notifyAtPercent') as double;
  @override
  set notifyAtPercent(double value) =>
      RealmObjectBase.set(this, 'notifyAtPercent', value);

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
  Stream<RealmObjectChanges<BudgetModel>> get changes =>
      RealmObjectBase.getChanges<BudgetModel>(this);

  @override
  Stream<RealmObjectChanges<BudgetModel>> changesFor([
    List<String>? keyPaths,
  ]) => RealmObjectBase.getChangesFor<BudgetModel>(this, keyPaths);

  @override
  BudgetModel freeze() => RealmObjectBase.freezeObject<BudgetModel>(this);

  EJsonValue toEJson() {
    return <String, dynamic>{
      'id': id.toEJson(),
      'name': name.toEJson(),
      'amount': amount.toEJson(),
      'spent': spent.toEJson(),
      'categoryId': categoryId.toEJson(),
      'walletId': walletId.toEJson(),
      'period': period.toEJson(),
      'startDate': startDate.toEJson(),
      'endDate': endDate.toEJson(),
      'isActive': isActive.toEJson(),
      'notifyOnExceed': notifyOnExceed.toEJson(),
      'notifyAtPercent': notifyAtPercent.toEJson(),
      'createdAt': createdAt.toEJson(),
      'updatedAt': updatedAt.toEJson(),
    };
  }

  static EJsonValue _toEJson(BudgetModel value) => value.toEJson();
  static BudgetModel _fromEJson(EJsonValue ejson) {
    if (ejson is! Map<String, dynamic>) return raiseInvalidEJson(ejson);
    return switch (ejson) {
      {
        'id': EJsonValue id,
        'name': EJsonValue name,
        'amount': EJsonValue amount,
        'spent': EJsonValue spent,
        'period': EJsonValue period,
        'startDate': EJsonValue startDate,
        'endDate': EJsonValue endDate,
        'isActive': EJsonValue isActive,
        'notifyOnExceed': EJsonValue notifyOnExceed,
        'notifyAtPercent': EJsonValue notifyAtPercent,
        'createdAt': EJsonValue createdAt,
        'updatedAt': EJsonValue updatedAt,
      } =>
        BudgetModel(
          fromEJson(id),
          fromEJson(name),
          fromEJson(amount),
          fromEJson(spent),
          fromEJson(period),
          fromEJson(startDate),
          fromEJson(endDate),
          fromEJson(isActive),
          fromEJson(notifyOnExceed),
          fromEJson(notifyAtPercent),
          fromEJson(createdAt),
          fromEJson(updatedAt),
          categoryId: fromEJson(ejson['categoryId']),
          walletId: fromEJson(ejson['walletId']),
        ),
      _ => raiseInvalidEJson(ejson),
    };
  }

  static final schema = () {
    RealmObjectBase.registerFactory(BudgetModel._);
    register(_toEJson, _fromEJson);
    return const SchemaObject(
      ObjectType.realmObject,
      BudgetModel,
      'BudgetModel',
      [
        SchemaProperty('id', RealmPropertyType.string, primaryKey: true),
        SchemaProperty('name', RealmPropertyType.string),
        SchemaProperty('amount', RealmPropertyType.double),
        SchemaProperty('spent', RealmPropertyType.double),
        SchemaProperty('categoryId', RealmPropertyType.string, optional: true),
        SchemaProperty('walletId', RealmPropertyType.string, optional: true),
        SchemaProperty('period', RealmPropertyType.string),
        SchemaProperty('startDate', RealmPropertyType.timestamp),
        SchemaProperty('endDate', RealmPropertyType.timestamp),
        SchemaProperty('isActive', RealmPropertyType.bool),
        SchemaProperty('notifyOnExceed', RealmPropertyType.bool),
        SchemaProperty('notifyAtPercent', RealmPropertyType.double),
        SchemaProperty('createdAt', RealmPropertyType.timestamp),
        SchemaProperty('updatedAt', RealmPropertyType.timestamp),
      ],
    );
  }();

  @override
  SchemaObject get objectSchema => RealmObjectBase.getSchema(this) ?? schema;
}
