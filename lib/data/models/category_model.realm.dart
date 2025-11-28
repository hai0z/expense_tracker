// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_model.dart';

// **************************************************************************
// RealmObjectGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
class CategoryModel extends _CategoryModel
    with RealmEntity, RealmObjectBase, RealmObject {
  CategoryModel(
    String id,
    String name,
    String icon,
    int colorValue,
    String type,
    bool isDefault,
    int order,
    DateTime createdAt,
  ) {
    RealmObjectBase.set(this, 'id', id);
    RealmObjectBase.set(this, 'name', name);
    RealmObjectBase.set(this, 'icon', icon);
    RealmObjectBase.set(this, 'colorValue', colorValue);
    RealmObjectBase.set(this, 'type', type);
    RealmObjectBase.set(this, 'isDefault', isDefault);
    RealmObjectBase.set(this, 'order', order);
    RealmObjectBase.set(this, 'createdAt', createdAt);
  }

  CategoryModel._();

  @override
  String get id => RealmObjectBase.get<String>(this, 'id') as String;
  @override
  set id(String value) => RealmObjectBase.set(this, 'id', value);

  @override
  String get name => RealmObjectBase.get<String>(this, 'name') as String;
  @override
  set name(String value) => RealmObjectBase.set(this, 'name', value);

  @override
  String get icon => RealmObjectBase.get<String>(this, 'icon') as String;
  @override
  set icon(String value) => RealmObjectBase.set(this, 'icon', value);

  @override
  int get colorValue => RealmObjectBase.get<int>(this, 'colorValue') as int;
  @override
  set colorValue(int value) => RealmObjectBase.set(this, 'colorValue', value);

  @override
  String get type => RealmObjectBase.get<String>(this, 'type') as String;
  @override
  set type(String value) => RealmObjectBase.set(this, 'type', value);

  @override
  bool get isDefault => RealmObjectBase.get<bool>(this, 'isDefault') as bool;
  @override
  set isDefault(bool value) => RealmObjectBase.set(this, 'isDefault', value);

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
  Stream<RealmObjectChanges<CategoryModel>> get changes =>
      RealmObjectBase.getChanges<CategoryModel>(this);

  @override
  Stream<RealmObjectChanges<CategoryModel>> changesFor([
    List<String>? keyPaths,
  ]) => RealmObjectBase.getChangesFor<CategoryModel>(this, keyPaths);

  @override
  CategoryModel freeze() => RealmObjectBase.freezeObject<CategoryModel>(this);

  EJsonValue toEJson() {
    return <String, dynamic>{
      'id': id.toEJson(),
      'name': name.toEJson(),
      'icon': icon.toEJson(),
      'colorValue': colorValue.toEJson(),
      'type': type.toEJson(),
      'isDefault': isDefault.toEJson(),
      'order': order.toEJson(),
      'createdAt': createdAt.toEJson(),
    };
  }

  static EJsonValue _toEJson(CategoryModel value) => value.toEJson();
  static CategoryModel _fromEJson(EJsonValue ejson) {
    if (ejson is! Map<String, dynamic>) return raiseInvalidEJson(ejson);
    return switch (ejson) {
      {
        'id': EJsonValue id,
        'name': EJsonValue name,
        'icon': EJsonValue icon,
        'colorValue': EJsonValue colorValue,
        'type': EJsonValue type,
        'isDefault': EJsonValue isDefault,
        'order': EJsonValue order,
        'createdAt': EJsonValue createdAt,
      } =>
        CategoryModel(
          fromEJson(id),
          fromEJson(name),
          fromEJson(icon),
          fromEJson(colorValue),
          fromEJson(type),
          fromEJson(isDefault),
          fromEJson(order),
          fromEJson(createdAt),
        ),
      _ => raiseInvalidEJson(ejson),
    };
  }

  static final schema = () {
    RealmObjectBase.registerFactory(CategoryModel._);
    register(_toEJson, _fromEJson);
    return const SchemaObject(
      ObjectType.realmObject,
      CategoryModel,
      'CategoryModel',
      [
        SchemaProperty('id', RealmPropertyType.string, primaryKey: true),
        SchemaProperty('name', RealmPropertyType.string),
        SchemaProperty('icon', RealmPropertyType.string),
        SchemaProperty('colorValue', RealmPropertyType.int),
        SchemaProperty('type', RealmPropertyType.string),
        SchemaProperty('isDefault', RealmPropertyType.bool),
        SchemaProperty('order', RealmPropertyType.int),
        SchemaProperty('createdAt', RealmPropertyType.timestamp),
      ],
    );
  }();

  @override
  SchemaObject get objectSchema => RealmObjectBase.getSchema(this) ?? schema;
}
