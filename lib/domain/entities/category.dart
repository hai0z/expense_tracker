import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'transaction.dart';

class Category extends Equatable {
  final String id;
  final String name;
  final String icon;
  final Color color;
  final TransactionType type;
  final bool isDefault;
  final int order;
  final DateTime createdAt;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
    this.isDefault = false,
    this.order = 0,
    required this.createdAt,
  });

  Category copyWith({
    String? id,
    String? name,
    String? icon,
    Color? color,
    TransactionType? type,
    bool? isDefault,
    int? order,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      type: type ?? this.type,
      isDefault: isDefault ?? this.isDefault,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    icon,
    color,
    type,
    isDefault,
    order,
    createdAt,
  ];
}
