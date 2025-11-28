import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum WalletType { cash, bank, creditCard, eWallet, savings, investment }

class Wallet extends Equatable {
  final String id;
  final String name;
  final WalletType type;
  final double balance;
  final String icon;
  final Color color;
  final String? bankName;
  final String? accountNumber;
  final bool isDefault;
  final bool includeInTotal;
  final int order;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Wallet({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.icon,
    required this.color,
    this.bankName,
    this.accountNumber,
    this.isDefault = false,
    this.includeInTotal = true,
    this.order = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  Wallet copyWith({
    String? id,
    String? name,
    WalletType? type,
    double? balance,
    String? icon,
    Color? color,
    String? bankName,
    String? accountNumber,
    bool? isDefault,
    bool? includeInTotal,
    int? order,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Wallet(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      isDefault: isDefault ?? this.isDefault,
      includeInTotal: includeInTotal ?? this.includeInTotal,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get typeLabel {
    switch (type) {
      case WalletType.cash:
        return 'Tiền mặt';
      case WalletType.bank:
        return 'Ngân hàng';
      case WalletType.creditCard:
        return 'Thẻ tín dụng';
      case WalletType.eWallet:
        return 'Ví điện tử';
      case WalletType.savings:
        return 'Tiết kiệm';
      case WalletType.investment:
        return 'Đầu tư';
    }
  }

  @override
  List<Object?> get props => [
    id,
    name,
    type,
    balance,
    icon,
    color,
    bankName,
    accountNumber,
    isDefault,
    includeInTotal,
    order,
    createdAt,
    updatedAt,
  ];
}
