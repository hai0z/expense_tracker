import 'package:flutter/material.dart';
import 'package:realm/realm.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';

part 'category_model.realm.dart';

@RealmModel()
class _CategoryModel {
  @PrimaryKey()
  late String id;
  late String name;
  late String icon;
  late int colorValue;
  late String type; // income, expense
  late bool isDefault;
  late int order;
  late DateTime createdAt;
}

extension CategoryModelMapper on CategoryModel {
  Category toEntity() {
    return Category(
      id: id,
      name: name,
      icon: icon,
      color: Color(colorValue),
      type: TransactionType.values.firstWhere(
        (e) => e.name == type,
        orElse: () => TransactionType.expense,
      ),
      isDefault: isDefault,
      order: order,
      createdAt: createdAt,
    );
  }
}

extension CategoryEntityMapper on Category {
  CategoryModel toModel() {
    return CategoryModel(
      id,
      name,
      icon,
      color.toARGB32(),
      type.name,
      isDefault,
      order,
      createdAt,
    );
  }
}
