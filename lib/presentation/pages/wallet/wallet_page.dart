import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/utils/extensions.dart';
import '../../../domain/entities/wallet.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';
import 'wallet_detail_page.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  @override
  void initState() {
    super.initState();
    context.read<WalletBloc>().add(LoadWallets());
  }

  void _showAddWalletDialog({Wallet? wallet}) {
    final isEditing = wallet != null;
    final nameController = TextEditingController(text: wallet?.name ?? '');
    final balanceController = TextEditingController(
      text: wallet?.balance.toStringAsFixed(0) ?? '0',
    );
    WalletType selectedType = wallet?.type ?? WalletType.cash;
    Color selectedColor = wallet?.color ?? AppColors.primary;
    bool isDefault = wallet?.isDefault ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing ? 'Sửa ví' : 'Thêm ví mới',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Tên ví',
                    hintText: 'VD: Tiền mặt, Vietcombank...',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: balanceController,
                  keyboardType: TextInputType.number,
                  enabled: !isEditing, // Không cho sửa số dư trực tiếp
                  decoration: InputDecoration(
                    labelText: isEditing ? 'Số dư hiện tại' : 'Số dư ban đầu',
                    suffixText: '₫',
                    helperText: isEditing
                        ? 'Số dư được cập nhật qua giao dịch'
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Loại ví',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: WalletType.values.map((type) {
                    final isSelected = selectedType == type;
                    return ChoiceChip(
                      label: Text(_getWalletTypeLabel(type)),
                      selected: isSelected,
                      onSelected: (selected) {
                        setModalState(() => selectedType = type);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text(
                  'Màu sắc',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppColors.categoryColors.map((color) {
                    final isSelected = selectedColor.value == color.value;
                    return GestureDetector(
                      onTap: () => setModalState(() => selectedColor = color),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: Colors.white, width: 3)
                              : null,
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.5),
                                    blurRadius: 8,
                                  ),
                                ]
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Đặt làm ví mặc định'),
                  subtitle: const Text(
                    'Ví mặc định sẽ được chọn sẵn khi thêm giao dịch',
                  ),
                  value: isDefault,
                  onChanged: (value) => setModalState(() => isDefault = value),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (nameController.text.isEmpty) return;

                      final now = DateTime.now();
                      final newWallet = Wallet(
                        id: wallet?.id ?? const Uuid().v4(),
                        name: nameController.text,
                        type: selectedType,
                        balance: isEditing
                            ? wallet.balance
                            : (double.tryParse(balanceController.text) ?? 0),
                        icon: 'wallet',
                        color: selectedColor,
                        isDefault: isDefault,
                        includeInTotal: true,
                        order: wallet?.order ?? 0,
                        createdAt: wallet?.createdAt ?? now,
                        updatedAt: now,
                      );

                      if (isEditing) {
                        context.read<WalletBloc>().add(UpdateWallet(newWallet));
                      } else {
                        context.read<WalletBloc>().add(AddWallet(newWallet));
                      }
                      Navigator.pop(context);
                    },
                    child: Text(isEditing ? 'Lưu' : 'Thêm ví'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(Wallet wallet) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa ví?'),
        content: Text(
          'Bạn có chắc muốn xóa ví "${wallet.name}"?\n\n'
          'Lưu ý: Các giao dịch liên quan đến ví này sẽ không bị xóa.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              context.read<WalletBloc>().add(DeleteWallet(wallet.id));
              Navigator.pop(dialogContext);
            },
            child: const Text('Xóa', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  String _getWalletTypeLabel(WalletType type) {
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

  IconData _getWalletIcon(WalletType type) {
    switch (type) {
      case WalletType.cash:
        return Icons.account_balance_wallet_rounded;
      case WalletType.bank:
        return Icons.account_balance_rounded;
      case WalletType.creditCard:
        return Icons.credit_card_rounded;
      case WalletType.eWallet:
        return Icons.phone_android_rounded;
      case WalletType.savings:
        return Icons.savings_rounded;
      case WalletType.investment:
        return Icons.trending_up_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ví của tôi')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddWalletDialog(),
        child: const Icon(Icons.add_rounded),
      ),
      body: BlocBuilder<WalletBloc, WalletState>(
        builder: (context, state) {
          if (state.status == WalletStatus.loading) {
            return const LoadingIndicator();
          }

          if (state.wallets.isEmpty) {
            return EmptyState(
              icon: AppIcons.wallet,
              title: 'Chưa có ví',
              subtitle: 'Thêm ví để bắt đầu quản lý tài chính',
              action: ElevatedButton.icon(
                onPressed: () => _showAddWalletDialog(),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Thêm ví'),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<WalletBloc>().add(LoadWallets());
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildTotalBalance(state.totalBalance),
                const SizedBox(height: 24),
                Text(
                  'Danh sách ví',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                ...state.wallets.map((wallet) => _buildWalletItem(wallet)),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTotalBalance(double total) {
    return AppCard(
      gradient: AppColors.primaryGradient,
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          Text(
            'Tổng số dư',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            total.currencyFormat,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletItem(Wallet wallet) {
    return Dismissible(
      key: Key(wallet.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        _showDeleteConfirmation(wallet);
        return false;
      },
      child: AppCard(
        margin: const EdgeInsets.only(bottom: 12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => WalletDetailPage(wallet: wallet)),
          ).then((_) => context.read<WalletBloc>().add(LoadWallets()));
        },
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: wallet.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_getWalletIcon(wallet.type), color: wallet.color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          wallet.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (wallet.isDefault) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Mặc định',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    wallet.typeLabel,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  wallet.balance.currencyFormat,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: wallet.balance >= 0
                        ? AppColors.success
                        : AppColors.error,
                  ),
                ),
                const SizedBox(height: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textLight,
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
