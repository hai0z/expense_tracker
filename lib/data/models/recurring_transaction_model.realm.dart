// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_transaction_model.dart';

// **************************************************************************
// RealmObjectGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
class RecurringTransactionModel extends _RecurringTransactionModel
    with RealmEntity, RealmObjectBase, RealmObject {
  RecurringTransactionModel(
    String id,
    String name,
    double amount,
    String type,
    String categoryId,
    String walletId,
    String frequency,
    DateTime startDate,
    DateTime nextExecuteDate,
    bool isActive,
    DateTime createdAt,
    DateTime updatedAt, {
    String? toWalletId,
    String? note,
    DateTime? endDate,
    DateTime? lastExecutedDate,
  }) {
    RealmObjectBase.set(this, 'id', id);
    RealmObjectBase.set(this, 'name', name);
    RealmObjectBase.set(this, 'amount', amount);
    RealmObjectBase.set(this, 'type', type);
    RealmObjectBase.set(this, 'categoryId', categoryId);
    RealmObjectBase.set(this, 'walletId', walletId);
    RealmObjectBase.set(this, 'toWalletId', toWalletId);
    RealmObjectBase.set(this, 'note', note);
    RealmObjectBase.set(this, 'frequency', frequency);
    RealmObjectBase.set(this, 'startDate', startDate);
    RealmObjectBase.set(this, 'endDate', endDate);
    RealmObjectBase.set(this, 'lastExecutedDate', lastExecutedDate);
    RealmObjectBase.set(this, 'nextExecuteDate', nextExecuteDate);
    RealmObjectBase.set(this, 'isActive', isActive);
    RealmObjectBase.set(this, 'createdAt', createdAt);
    RealmObjectBase.set(this, 'updatedAt', updatedAt);
  }

  RecurringTransactionModel._();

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
  String get type => RealmObjectBase.get<String>(this, 'type') as String;
  @override
  set type(String value) => RealmObjectBase.set(this, 'type', value);

  @override
  String get categoryId =>
      RealmObjectBase.get<String>(this, 'categoryId') as String;
  @override
  set categoryId(String value) =>
      RealmObjectBase.set(this, 'categoryId', value);

  @override
  String get walletId =>
      RealmObjectBase.get<String>(this, 'walletId') as String;
  @override
  set walletId(String value) => RealmObjectBase.set(this, 'walletId', value);

  @override
  String? get toWalletId =>
      RealmObjectBase.get<String>(this, 'toWalletId') as String?;
  @override
  set toWalletId(String? value) =>
      RealmObjectBase.set(this, 'toWalletId', value);

  @override
  String? get note => RealmObjectBase.get<String>(this, 'note') as String?;
  @override
  set note(String? value) => RealmObjectBase.set(this, 'note', value);

  @override
  String get frequency =>
      RealmObjectBase.get<String>(this, 'frequency') as String;
  @override
  set frequency(String value) => RealmObjectBase.set(this, 'frequency', value);

  @override
  DateTime get startDate =>
      RealmObjectBase.get<DateTime>(this, 'startDate') as DateTime;
  @override
  set startDate(DateTime value) =>
      RealmObjectBase.set(this, 'startDate', value);

  @override
  DateTime? get endDate =>
      RealmObjectBase.get<DateTime>(this, 'endDate') as DateTime?;
  @override
  set endDate(DateTime? value) => RealmObjectBase.set(this, 'endDate', value);

  @override
  DateTime? get lastExecutedDate =>
      RealmObjectBase.get<DateTime>(this, 'lastExecutedDate') as DateTime?;
  @override
  set lastExecutedDate(DateTime? value) =>
      RealmObjectBase.set(this, 'lastExecutedDate', value);

  @override
  DateTime get nextExecuteDate =>
      RealmObjectBase.get<DateTime>(this, 'nextExecuteDate') as DateTime;
  @override
  set nextExecuteDate(DateTime value) =>
      RealmObjectBase.set(this, 'nextExecuteDate', value);

  @override
  bool get isActive => RealmObjectBase.get<bool>(this, 'isActive') as bool;
  @override
  set isActive(bool value) => RealmObjectBase.set(this, 'isActive', value);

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
  Stream<RealmObjectChanges<RecurringTransactionModel>> get changes =>
      RealmObjectBase.getChanges<RecurringTransactionModel>(this);

  @override
  Stream<RealmObjectChanges<RecurringTransactionModel>> changesFor([
    List<String>? keyPaths,
  ]) =>
      RealmObjectBase.getChangesFor<RecurringTransactionModel>(this, keyPaths);

  @override
  RecurringTransactionModel freeze() =>
      RealmObjectBase.freezeObject<RecurringTransactionModel>(this);

  EJsonValue toEJson() {
    return <String, dynamic>{
      'id': id.toEJson(),
      'name': name.toEJson(),
      'amount': amount.toEJson(),
      'type': type.toEJson(),
      'categoryId': categoryId.toEJson(),
      'walletId': walletId.toEJson(),
      'toWalletId': toWalletId.toEJson(),
      'note': note.toEJson(),
      'frequency': frequency.toEJson(),
      'startDate': startDate.toEJson(),
      'endDate': endDate.toEJson(),
      'lastExecutedDate': lastExecutedDate.toEJson(),
      'nextExecuteDate': nextExecuteDate.toEJson(),
      'isActive': isActive.toEJson(),
      'createdAt': createdAt.toEJson(),
      'updatedAt': updatedAt.toEJson(),
    };
  }

  static EJsonValue _toEJson(RecurringTransactionModel value) =>
      value.toEJson();
  static RecurringTransactionModel _fromEJson(EJsonValue ejson) {
    if (ejson is! Map<String, dynamic>) return raiseInvalidEJson(ejson);
    return switch (ejson) {
      {
        'id': EJsonValue id,
        'name': EJsonValue name,
        'amount': EJsonValue amount,
        'type': EJsonValue type,
        'categoryId': EJsonValue categoryId,
        'walletId': EJsonValue walletId,
        'frequency': EJsonValue frequency,
        'startDate': EJsonValue startDate,
        'nextExecuteDate': EJsonValue nextExecuteDate,
        'isActive': EJsonValue isActive,
        'createdAt': EJsonValue createdAt,
        'updatedAt': EJsonValue updatedAt,
      } =>
        RecurringTransactionModel(
          fromEJson(id),
          fromEJson(name),
          fromEJson(amount),
          fromEJson(type),
          fromEJson(categoryId),
          fromEJson(walletId),
          fromEJson(frequency),
          fromEJson(startDate),
          fromEJson(nextExecuteDate),
          fromEJson(isActive),
          fromEJson(createdAt),
          fromEJson(updatedAt),
          toWalletId: fromEJson(ejson['toWalletId']),
          note: fromEJson(ejson['note']),
          endDate: fromEJson(ejson['endDate']),
          lastExecutedDate: fromEJson(ejson['lastExecutedDate']),
        ),
      _ => raiseInvalidEJson(ejson),
    };
  }

  static final schema = () {
    RealmObjectBase.registerFactory(RecurringTransactionModel._);
    register(_toEJson, _fromEJson);
    return const SchemaObject(
      ObjectType.realmObject,
      RecurringTransactionModel,
      'RecurringTransactionModel',
      [
        SchemaProperty('id', RealmPropertyType.string, primaryKey: true),
        SchemaProperty('name', RealmPropertyType.string),
        SchemaProperty('amount', RealmPropertyType.double),
        SchemaProperty('type', RealmPropertyType.string),
        SchemaProperty('categoryId', RealmPropertyType.string),
        SchemaProperty('walletId', RealmPropertyType.string),
        SchemaProperty('toWalletId', RealmPropertyType.string, optional: true),
        SchemaProperty('note', RealmPropertyType.string, optional: true),
        SchemaProperty('frequency', RealmPropertyType.string),
        SchemaProperty('startDate', RealmPropertyType.timestamp),
        SchemaProperty('endDate', RealmPropertyType.timestamp, optional: true),
        SchemaProperty(
          'lastExecutedDate',
          RealmPropertyType.timestamp,
          optional: true,
        ),
        SchemaProperty('nextExecuteDate', RealmPropertyType.timestamp),
        SchemaProperty('isActive', RealmPropertyType.bool),
        SchemaProperty('createdAt', RealmPropertyType.timestamp),
        SchemaProperty('updatedAt', RealmPropertyType.timestamp),
      ],
    );
  }();

  @override
  SchemaObject get objectSchema => RealmObjectBase.getSchema(this) ?? schema;
}
