import 'package:flutter/material.dart';
import 'package:realm/realm.dart';
import '../../domain/entities/wallet.dart';

part 'wallet_model.realm.dart';

@RealmModel()
class _WalletModel {
  @PrimaryKey()
  late String id;
  late String name;
  late String type; // cash, bank, creditCard, eWallet, savings, investment
  late double balance;
  late String icon;
  late int colorValue;
  late String? bankName;
  late String? accountNumber;
  late bool isDefault;
  late bool includeInTotal;
  late int order;
  late DateTime createdAt;
  late DateTime updatedAt;
}

extension WalletModelMapper on WalletModel {
  Wallet toEntity() {
    return Wallet(
      id: id,
      name: name,
      type: WalletType.values.firstWhere(
        (e) => e.name == type,
        orElse: () => WalletType.cash,
      ),
      balance: balance,
      icon: icon,
      color: Color(colorValue),
      bankName: bankName,
      accountNumber: accountNumber,
      isDefault: isDefault,
      includeInTotal: includeInTotal,
      order: order,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension WalletEntityMapper on Wallet {
  WalletModel toModel() {
    return WalletModel(
      id,
      name,
      type.name,
      balance,
      icon,
      color.toARGB32(),
      isDefault,
      includeInTotal,
      order,
      createdAt,
      updatedAt,
      bankName: bankName,
      accountNumber: accountNumber,
    );
  }
}
