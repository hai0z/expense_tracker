import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/extensions.dart';
import '../../../domain/entities/transaction.dart';
import '../../../domain/entities/wallet.dart';
import '../../blocs/budget/budget_bloc.dart';
import '../../blocs/category/category_bloc.dart';
import '../../blocs/transaction/transaction_bloc.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/transaction/transaction_item.dart';
import '../transaction/add_transaction_page.dart';

class WalletDetailPage extends StatefulWidget {
  final Wallet wallet;

  const WalletDetailPage({super.key, required this.wallet});

  @override
  State<WalletDetailPage> createState() => _WalletDetailPageState();
}

class _WalletDetailPageState extends State<WalletDetailPage> {
  late Wallet _wallet;

  @override
  void initState() {
    super.initState();
    _wallet = widget.wallet;
    _loadTransactions();
  }

  void _loadTransactions() {
    context.read<TransactionBloc>().add(LoadTransactionsByWallet(_wallet.id));
    context.read<CategoryBloc>().add(LoadCategories());
  }

  void _showEditDialog() {
    final nameController = TextEditingController(text: _wallet.name);
    WalletType selectedType = _wallet.type;
    Color selectedColor = _wallet.color;
    bool isDefault = _wallet.isDefault;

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
                Text('Sửa ví', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 24),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Tên ví'),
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
                    return ChoiceChip(
                      label: Text(_getWalletTypeLabel(type)),
                      selected: selectedType == type,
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

                      final updatedWallet = _wallet.copyWith(
                        name: nameController.text,
                        type: selectedType,
                        color: selectedColor,
                        isDefault: isDefault,
                        updatedAt: DateTime.now(),
                      );

                      context.read<WalletBloc>().add(
                        UpdateWallet(updatedWallet),
                      );
                      setState(() => _wallet = updatedWallet);
                      Navigator.pop(context);
                    },
                    child: const Text('Lưu'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAdjustBalanceDialog() {
    final amountController = TextEditingController();
    bool isAdd = true;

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Điều chỉnh số dư',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Số dư hiện tại: ${_wallet.balance.currencyFormat}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setModalState(() => isAdd = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isAdd ? AppColors.success : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isAdd
                                ? AppColors.success
                                : AppColors.textLight,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_rounded,
                              color: isAdd
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Thêm',
                              style: TextStyle(
                                color: isAdd
                                    ? Colors.white
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setModalState(() => isAdd = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: !isAdd ? AppColors.error : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: !isAdd
                                ? AppColors.error
                                : AppColors.textLight,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.remove_rounded,
                              color: !isAdd
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Trừ',
                              style: TextStyle(
                                color: !isAdd
                                    ? Colors.white
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Số tiền',
                  suffixText: '₫',
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final amount = double.tryParse(amountController.text) ?? 0;
                    if (amount <= 0) return;

                    // Tạo giao dịch điều chỉnh
                    final now = DateTime.now();
                    final transaction = Transaction(
                      id: const Uuid().v4(),
                      amount: amount,
                      type: isAdd
                          ? TransactionType.income
                          : TransactionType.expense,
                      categoryId: 'adjustment', // Danh mục đặc biệt
                      walletId: _wallet.id,
                      date: now,
                      note: 'Điều chỉnh số dư',
                      createdAt: now,
                      updatedAt: now,
                    );

                    context.read<TransactionBloc>().add(
                      AddTransaction(transaction),
                    );

                    Navigator.pop(context);
                    _loadTransactions();
                  },
                  child: const Text('Điều chỉnh'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(Transaction transaction) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc muốn xóa giao dịch này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              context.read<TransactionBloc>().add(
                DeleteTransaction(transaction.id),
              );
              context.read<WalletBloc>().add(LoadWallets());
              context.read<BudgetBloc>().add(LoadBudgets());
              Navigator.pop(dialogContext);
              _loadTransactions();
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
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
    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, state) {
        // Khi transaction được thêm/xóa thành công, reload wallets
        if (state.status == TransactionStatus.added) {
          context.read<WalletBloc>().add(LoadWallets());
          context.read<BudgetBloc>().add(LoadBudgets());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_wallet.name),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_rounded),
              onPressed: _showEditDialog,
            ),
          ],
        ),
        body: BlocBuilder<WalletBloc, WalletState>(
          builder: (context, walletState) {
            // Cập nhật wallet từ state
            final updatedWallet = walletState.wallets
                .cast<Wallet?>()
                .firstWhere((w) => w?.id == _wallet.id, orElse: () => _wallet);
            if (updatedWallet != null) {
              _wallet = updatedWallet;
            }

            return BlocBuilder<TransactionBloc, TransactionState>(
              builder: (context, transactionState) {
                return BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, categoryState) {
                    return RefreshIndicator(
                      onRefresh: () async {
                        context.read<WalletBloc>().add(LoadWallets());
                        _loadTransactions();
                      },
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          _buildWalletCard(),
                          const SizedBox(height: 16),
                          _buildActionButtons(),
                          const SizedBox(height: 24),
                          Text(
                            'Lịch sử giao dịch',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 12),
                          if (transactionState.status ==
                              TransactionStatus.loading)
                            const Padding(
                              padding: EdgeInsets.all(32),
                              child: LoadingIndicator(),
                            )
                          else if (transactionState.transactions.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(32),
                              child: Center(
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.receipt_long_rounded,
                                      size: 48,
                                      color: AppColors.textLight,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Chưa có giao dịch',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            AppCard(
                              margin: EdgeInsets.zero,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Column(
                                children: transactionState.transactions.map((
                                  transaction,
                                ) {
                                  final category = categoryState.categories
                                      .cast()
                                      .firstWhere(
                                        (c) => c.id == transaction.categoryId,
                                        orElse: () => null,
                                      );
                                  return TransactionItem(
                                    transaction: transaction,
                                    category: category,
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AddTransactionPage(
                                            transaction: transaction,
                                          ),
                                        ),
                                      ).then((_) {
                                        context.read<WalletBloc>().add(
                                          LoadWallets(),
                                        );
                                        _loadTransactions();
                                      });
                                    },
                                    onEdit: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AddTransactionPage(
                                            transaction: transaction,
                                          ),
                                        ),
                                      ).then((_) {
                                        context.read<WalletBloc>().add(
                                          LoadWallets(),
                                        );
                                        _loadTransactions();
                                      });
                                    },
                                    onDelete: () =>
                                        _showDeleteConfirmation(transaction),
                                  );
                                }).toList(),
                              ),
                            ),
                          const SizedBox(height: 80),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildWalletCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_wallet.color, _wallet.color.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _wallet.color.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getWalletIcon(_wallet.type),
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _wallet.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _wallet.typeLabel,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (_wallet.isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Mặc định',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Số dư',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _wallet.balance.currencyFormat,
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

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _showAdjustBalanceDialog,
            icon: const Icon(Icons.tune_rounded),
            label: const Text('Điều chỉnh'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddTransactionPage()),
              ).then((_) {
                context.read<WalletBloc>().add(LoadWallets());
                _loadTransactions();
              });
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Thêm GD'),
          ),
        ),
      ],
    );
  }
}
