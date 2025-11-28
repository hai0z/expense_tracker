// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_model.dart';

// **************************************************************************
// RealmObjectGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
class WalletModel extends _WalletModel
    with RealmEntity, RealmObjectBase, RealmObject {
  WalletModel(
    String id,
    String name,
    String type,
    double balance,
    String icon,
    int colorValue,
    bool isDefault,
    bool includeInTotal,
    int order,
    DateTime createdAt,
    DateTime updatedAt, {
    String? bankName,
    String? accountNumber,
  }) {
    RealmObjectBase.set(this, 'id', id);
    RealmObjectBase.set(this, 'name', name);
    RealmObjectBase.set(this, 'type', type);
    RealmObjectBase.set(this, 'balance', balance);
    RealmObjectBase.set(this, 'icon', icon);
    RealmObjectBase.set(this, 'colorValue', colorValue);
    RealmObjectBase.set(this, 'bankName', bankName);
    RealmObjectBase.set(this, 'accountNumber', accountNumber);
    RealmObjectBase.set(this, 'isDefault', isDefault);
    RealmObjectBase.set(this, 'includeInTotal', includeInTotal);
    RealmObjectBase.set(this, 'order', order);
    RealmObjectBase.set(this, 'createdAt', createdAt);
    RealmObjectBase.set(this, 'updatedAt', updatedAt);
  }

  WalletModel._();

  @override
  String get id => RealmObjectBase.get<String>(this, 'id') as String;
  @override
  set id(String value) => RealmObjectBase.set(this, 'id', value);

  @override
  String get name => RealmObjectBase.get<String>(this, 'name') as String;
  @override
  set name(String value) => RealmObjectBase.set(this, 'name', value);

  @override
  String get type => RealmObjectBase.get<String>(this, 'type') as String;
  @override
  set type(String value) => RealmObjectBase.set(this, 'type', value);

  @override
  double get balance => RealmObjectBase.get<double>(this, 'balance') as double;
  @override
  set balance(double value) => RealmObjectBase.set(this, 'balance', value);

  @override
  String get icon => RealmObjectBase.get<String>(this, 'icon') as String;
  @override
  set icon(String value) => RealmObjectBase.set(this, 'icon', value);

  @override
  int get colorValue => RealmObjectBase.get<int>(this, 'colorValue') as int;
  @override
  set colorValue(int value) => RealmObjectBase.set(this, 'colorValue', value);

  @override
  String? get bankName =>
      RealmObjectBase.get<String>(this, 'bankName') as String?;
  @override
  set bankName(String? value) => RealmObjectBase.set(this, 'bankName', value);

  @override
  String? get accountNumber =>
      RealmObjectBase.get<String>(this, 'accountNumber') as String?;
  @override
  set accountNumber(String? value) =>
      RealmObjectBase.set(this, 'accountNumber', value);

  @override
  bool get isDefault => RealmObjectBase.get<bool>(this, 'isDefault') as bool;
  @override
  set isDefault(bool value) => RealmObjectBase.set(this, 'isDefault', value);

  @override
  bool get includeInTotal =>
      RealmObjectBase.get<bool>(this, 'includeInTotal') as bool;
  @override
  set includeInTotal(bool value) =>
      RealmObjectBase.set(this, 'includeInTotal', value);

  @override
  int get order => RealmObjectBase.get<int>(this, 'order') as int;
  @override
  set order(int value) => RealmObjectBase.set(this, 'order', value);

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
  Stream<RealmObjectChanges<WalletModel>> get changes =>
      RealmObjectBase.getChanges<WalletModel>(this);

  @override
  Stream<RealmObjectChanges<WalletModel>> changesFor([
    List<String>? keyPaths,
  ]) => RealmObjectBase.getChangesFor<WalletModel>(this, keyPaths);

  @override
  WalletModel freeze() => RealmObjectBase.freezeObject<WalletModel>(this);

  EJsonValue toEJson() {
    return <String, dynamic>{
      'id': id.toEJson(),
      'name': name.toEJson(),
      'type': type.toEJson(),
      'balance': balance.toEJson(),
      'icon': icon.toEJson(),
      'colorValue': colorValue.toEJson(),
      'bankName': bankName.toEJson(),
      'accountNumber': accountNumber.toEJson(),
      'isDefault': isDefault.toEJson(),
      'includeInTotal': includeInTotal.toEJson(),
      'order': order.toEJson(),
      'createdAt': createdAt.toEJson(),
      'updatedAt': updatedAt.toEJson(),
    };
  }

  static EJsonValue _toEJson(WalletModel value) => value.toEJson();
  static WalletModel _fromEJson(EJsonValue ejson) {
    if (ejson is! Map<String, dynamic>) return raiseInvalidEJson(ejson);
    return switch (ejson) {
      {
        'id': EJsonValue id,
        'name': EJsonValue name,
        'type': EJsonValue type,
        'balance': EJsonValue balance,
        'icon': EJsonValue icon,
        'colorValue': EJsonValue colorValue,
        'isDefault': EJsonValue isDefault,
        'includeInTotal': EJsonValue includeInTotal,
        'order': EJsonValue order,
        'createdAt': EJsonValue createdAt,
        'updatedAt': EJsonValue updatedAt,
      } =>
        WalletModel(
          fromEJson(id),
          fromEJson(name),
          fromEJson(type),
          fromEJson(balance),
          fromEJson(icon),
          fromEJson(colorValue),
          fromEJson(isDefault),
          fromEJson(includeInTotal),
          fromEJson(order),
          fromEJson(createdAt),
          fromEJson(updatedAt),
          bankName: fromEJson(ejson['bankName']),
          accountNumber: fromEJson(ejson['accountNumber']),
        ),
      _ => raiseInvalidEJson(ejson),
    };
  }

  static final schema = () {
    RealmObjectBase.registerFactory(WalletModel._);
    register(_toEJson, _fromEJson);
    return const SchemaObject(
      ObjectType.realmObject,
      WalletModel,
      'WalletModel',
      [
        SchemaProperty('id', RealmPropertyType.string, primaryKey: true),
        SchemaProperty('name', RealmPropertyType.string),
        SchemaProperty('type', RealmPropertyType.string),
        SchemaProperty('balance', RealmPropertyType.double),
        SchemaProperty('icon', RealmPropertyType.string),
        SchemaProperty('colorValue', RealmPropertyType.int),
        SchemaProperty('bankName', RealmPropertyType.string, optional: true),
        SchemaProperty(
          'accountNumber',
          RealmPropertyType.string,
          optional: true,
        ),
        SchemaProperty('isDefault', RealmPropertyType.bool),
        SchemaProperty('includeInTotal', RealmPropertyType.bool),
        SchemaProperty('order', RealmPropertyType.int),
        SchemaProperty('createdAt', RealmPropertyType.timestamp),
        SchemaProperty('updatedAt', RealmPropertyType.timestamp),
      ],
    );
  }();

  @override
  SchemaObject get objectSchema => RealmObjectBase.getSchema(this) ?? schema;
}
