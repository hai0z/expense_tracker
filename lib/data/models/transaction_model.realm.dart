// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_model.dart';

// **************************************************************************
// RealmObjectGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
class TransactionModel extends _TransactionModel
    with RealmEntity, RealmObjectBase, RealmObject {
  TransactionModel(
    String id,
    double amount,
    String type,
    String categoryId,
    String walletId,
    DateTime date,
    DateTime createdAt,
    DateTime updatedAt, {
    String? toWalletId,
    String? note,
    String? imagePath,
  }) {
    RealmObjectBase.set(this, 'id', id);
    RealmObjectBase.set(this, 'amount', amount);
    RealmObjectBase.set(this, 'type', type);
    RealmObjectBase.set(this, 'categoryId', categoryId);
    RealmObjectBase.set(this, 'walletId', walletId);
    RealmObjectBase.set(this, 'toWalletId', toWalletId);
    RealmObjectBase.set(this, 'date', date);
    RealmObjectBase.set(this, 'note', note);
    RealmObjectBase.set(this, 'imagePath', imagePath);
    RealmObjectBase.set(this, 'createdAt', createdAt);
    RealmObjectBase.set(this, 'updatedAt', updatedAt);
  }

  TransactionModel._();

  @override
  String get id => RealmObjectBase.get<String>(this, 'id') as String;
  @override
  set id(String value) => RealmObjectBase.set(this, 'id', value);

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
  DateTime get date => RealmObjectBase.get<DateTime>(this, 'date') as DateTime;
  @override
  set date(DateTime value) => RealmObjectBase.set(this, 'date', value);

  @override
  String? get note => RealmObjectBase.get<String>(this, 'note') as String?;
  @override
  set note(String? value) => RealmObjectBase.set(this, 'note', value);

  @override
  String? get imagePath =>
      RealmObjectBase.get<String>(this, 'imagePath') as String?;
  @override
  set imagePath(String? value) => RealmObjectBase.set(this, 'imagePath', value);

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
  Stream<RealmObjectChanges<TransactionModel>> get changes =>
      RealmObjectBase.getChanges<TransactionModel>(this);

  @override
  Stream<RealmObjectChanges<TransactionModel>> changesFor([
    List<String>? keyPaths,
  ]) => RealmObjectBase.getChangesFor<TransactionModel>(this, keyPaths);

  @override
  TransactionModel freeze() =>
      RealmObjectBase.freezeObject<TransactionModel>(this);

  EJsonValue toEJson() {
    return <String, dynamic>{
      'id': id.toEJson(),
      'amount': amount.toEJson(),
      'type': type.toEJson(),
      'categoryId': categoryId.toEJson(),
      'walletId': walletId.toEJson(),
      'toWalletId': toWalletId.toEJson(),
      'date': date.toEJson(),
      'note': note.toEJson(),
      'imagePath': imagePath.toEJson(),
      'createdAt': createdAt.toEJson(),
      'updatedAt': updatedAt.toEJson(),
    };
  }

  static EJsonValue _toEJson(TransactionModel value) => value.toEJson();
  static TransactionModel _fromEJson(EJsonValue ejson) {
    if (ejson is! Map<String, dynamic>) return raiseInvalidEJson(ejson);
    return switch (ejson) {
      {
        'id': EJsonValue id,
        'amount': EJsonValue amount,
        'type': EJsonValue type,
        'categoryId': EJsonValue categoryId,
        'walletId': EJsonValue walletId,
        'date': EJsonValue date,
        'createdAt': EJsonValue createdAt,
        'updatedAt': EJsonValue updatedAt,
      } =>
        TransactionModel(
          fromEJson(id),
          fromEJson(amount),
          fromEJson(type),
          fromEJson(categoryId),
          fromEJson(walletId),
          fromEJson(date),
          fromEJson(createdAt),
          fromEJson(updatedAt),
          toWalletId: fromEJson(ejson['toWalletId']),
          note: fromEJson(ejson['note']),
          imagePath: fromEJson(ejson['imagePath']),
        ),
      _ => raiseInvalidEJson(ejson),
    };
  }

  static final schema = () {
    RealmObjectBase.registerFactory(TransactionModel._);
    register(_toEJson, _fromEJson);
    return const SchemaObject(
      ObjectType.realmObject,
      TransactionModel,
      'TransactionModel',
      [
        SchemaProperty('id', RealmPropertyType.string, primaryKey: true),
        SchemaProperty('amount', RealmPropertyType.double),
        SchemaProperty('type', RealmPropertyType.string),
        SchemaProperty('categoryId', RealmPropertyType.string),
        SchemaProperty('walletId', RealmPropertyType.string),
        SchemaProperty('toWalletId', RealmPropertyType.string, optional: true),
        SchemaProperty('date', RealmPropertyType.timestamp),
        SchemaProperty('note', RealmPropertyType.string, optional: true),
        SchemaProperty('imagePath', RealmPropertyType.string, optional: true),
        SchemaProperty('createdAt', RealmPropertyType.timestamp),
        SchemaProperty('updatedAt', RealmPropertyType.timestamp),
      ],
    );
  }();

  @override
  SchemaObject get objectSchema => RealmObjectBase.getSchema(this) ?? schema;
}
