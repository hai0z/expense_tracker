import 'package:flutter/material.dart';
import '../../../domain/entities/wallet.dart';
import '../common/section_header.dart';
import '../wallet/wallet_card.dart';

class WalletList extends StatelessWidget {
  final List<Wallet> wallets;
  final Wallet? selectedWallet;
  final Function(Wallet)? onWalletTap;
  final VoidCallback? onViewAll;

  const WalletList({
    super.key,
    required this.wallets,
    this.selectedWallet,
    this.onWalletTap,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    if (wallets.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SectionHeader(
          title: 'Ví của tôi',
          actionText: 'Xem tất cả',
          onActionTap: onViewAll,
        ),
        SizedBox(
          height: 130,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: wallets.length,
            itemBuilder: (context, index) {
              final wallet = wallets[index];
              return WalletCard(
                wallet: wallet,
                isSelected: selectedWallet?.id == wallet.id,
                onTap: () => onWalletTap?.call(wallet),
              );
            },
          ),
        ),
      ],
    );
  }
}
