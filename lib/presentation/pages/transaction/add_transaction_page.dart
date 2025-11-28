import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/extensions.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/transaction.dart';
import '../../../domain/entities/wallet.dart';
import '../../blocs/budget/budget_bloc.dart';
import '../../blocs/category/category_bloc.dart';
import '../../blocs/transaction/transaction_bloc.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../../widgets/common/amount_input.dart';
import '../../widgets/common/category_icon.dart';

class AddTransactionPage extends StatefulWidget {
  final Transaction? transaction;
  final TransactionType? initialType;

  const AddTransactionPage({super.key, this.transaction, this.initialType});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late TransactionType _selectedType;
  Category? _selectedCategory;
  Wallet? _selectedWallet;
  Wallet? _selectedToWallet;
  DateTime _selectedDate = DateTime.now();

  bool get isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    _selectedType =
        widget.transaction?.type ??
        widget.initialType ??
        TransactionType.expense;

    if (widget.transaction != null) {
      // Format số tiền với dấu phân cách
      final amount = widget.transaction!.amount.toInt();
      _amountController.text = amount.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
      );
      _noteController.text = widget.transaction!.note ?? '';
      _selectedDate = widget.transaction!.date;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  void _saveTransaction() {
    if (!_formKey.currentState!.validate()) return;

    // Chuyển khoản không cần danh mục, nhưng cần ví đích
    if (_selectedType == TransactionType.transfer) {
      if (_selectedWallet == null) {
        context.showSnackBar('Vui lòng chọn ví nguồn', isError: true);
        return;
      }
      if (_selectedToWallet == null) {
        context.showSnackBar('Vui lòng chọn ví đích', isError: true);
        return;
      }
      if (_selectedWallet!.id == _selectedToWallet!.id) {
        context.showSnackBar(
          'Ví nguồn và ví đích không được trùng nhau',
          isError: true,
        );
        return;
      }
    } else {
      if (_selectedCategory == null) {
        context.showSnackBar('Vui lòng chọn danh mục', isError: true);
        return;
      }
      if (_selectedWallet == null) {
        context.showSnackBar('Vui lòng chọn ví', isError: true);
        return;
      }
    }

    // Parse số tiền (bỏ dấu phân cách)
    final amountText = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final amount = double.tryParse(amountText) ?? 0;

    if (amount <= 0) {
      context.showSnackBar('Vui lòng nhập số tiền', isError: true);
      return;
    }

    final now = DateTime.now();
    final transaction = Transaction(
      id: widget.transaction?.id ?? const Uuid().v4(),
      amount: amount,
      type: _selectedType,
      categoryId: _selectedType == TransactionType.transfer
          ? 'transfer'
          : _selectedCategory!.id,
      walletId: _selectedWallet!.id,
      toWalletId: _selectedToWallet?.id,
      date: _selectedDate,
      note: _noteController.text.isEmpty ? null : _noteController.text,
      createdAt: widget.transaction?.createdAt ?? now,
      updatedAt: now,
    );

    if (isEditing) {
      context.read<TransactionBloc>().add(UpdateTransaction(transaction));
    } else {
      context.read<TransactionBloc>().add(AddTransaction(transaction));
    }

    // Reload wallets và budgets sau khi thêm/sửa giao dịch
    context.read<WalletBloc>().add(LoadWallets());
    context.read<BudgetBloc>().add(LoadBudgets());

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Sửa giao dịch' : 'Thêm giao dịch'),
        actions: [
          TextButton(onPressed: _saveTransaction, child: const Text('Lưu')),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildTypeSelector(),
            const SizedBox(height: 20),
            // Sử dụng AmountInput mới
            AmountInput(
              controller: _amountController,
              validator: (value) {
                final text = value?.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
                if (text.isEmpty) return 'Nhập số tiền';
                final amount = double.tryParse(text);
                if (amount == null || amount <= 0)
                  return 'Số tiền không hợp lệ';
                return null;
              },
            ),
            const SizedBox(height: 20),
            // Chuyển khoản không cần chọn danh mục
            if (_selectedType != TransactionType.transfer) ...[
              _buildCategorySelector(),
              const SizedBox(height: 16),
            ],
            _buildWalletSelector(),
            if (_selectedType == TransactionType.transfer) ...[
              const SizedBox(height: 16),
              _buildToWalletSelector(),
            ],
            const SizedBox(height: 16),
            _buildDateSelector(),
            const SizedBox(height: 16),
            _buildNoteField(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: TransactionType.values.map((type) {
          final isSelected = _selectedType == type;
          Color color;
          String label;
          IconData icon;

          switch (type) {
            case TransactionType.expense:
              color = AppColors.error;
              label = 'Chi tiêu';
              icon = Icons.arrow_upward_rounded;
              break;
            case TransactionType.income:
              color = AppColors.success;
              label = 'Thu nhập';
              icon = Icons.arrow_downward_rounded;
              break;
            case TransactionType.transfer:
              color = AppColors.info;
              label = 'Chuyển';
              icon = Icons.swap_horiz_rounded;
              break;
          }

          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() {
                _selectedType = type;
                _selectedCategory = null;
              }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? color : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 18,
                      color: isSelected ? Colors.white : color,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: TextStyle(
                        color: isSelected ? Colors.white : color,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, state) {
        final categories = _selectedType == TransactionType.income
            ? state.incomeCategories
            : state.expenseCategories;

        if (widget.transaction != null && _selectedCategory == null) {
          try {
            _selectedCategory = state.categories.firstWhere(
              (c) => c.id == widget.transaction!.categoryId,
            );
          } catch (_) {}
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Danh mục',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories.map((category) {
                final isSelected = _selectedCategory?.id == category.id;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = category),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? category.color.withValues(alpha: 0.15)
                          : Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? category.color : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CategoryIcon(category: category, size: 28),
                        const SizedBox(width: 8),
                        Text(
                          category.name,
                          style: TextStyle(
                            color: isSelected ? category.color : null,
                            fontWeight: isSelected ? FontWeight.w600 : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWalletSelector() {
    return BlocBuilder<WalletBloc, WalletState>(
      builder: (context, state) {
        if (widget.transaction != null && _selectedWallet == null) {
          try {
            _selectedWallet = state.wallets.firstWhere(
              (w) => w.id == widget.transaction!.walletId,
            );
          } catch (_) {}
        }

        if (_selectedWallet == null && state.wallets.isNotEmpty) {
          _selectedWallet = state.selectedWallet ?? state.wallets.first;
        }

        return _buildDropdownField(
          label: _selectedType == TransactionType.transfer ? 'Ví nguồn' : 'Ví',
          value: _selectedWallet?.name ?? 'Chọn ví',
          icon: Icons.account_balance_wallet_rounded,
          onTap: () => _showWalletPicker(state.wallets, false),
        );
      },
    );
  }

  Widget _buildToWalletSelector() {
    return BlocBuilder<WalletBloc, WalletState>(
      builder: (context, state) {
        return _buildDropdownField(
          label: 'Ví đích',
          value: _selectedToWallet?.name ?? 'Chọn ví đích',
          icon: Icons.account_balance_wallet_rounded,
          onTap: () => _showWalletPicker(state.wallets, true),
        );
      },
    );
  }

  Widget _buildDateSelector() {
    return _buildDropdownField(
      label: 'Ngày',
      value: _selectedDate.isToday
          ? 'Hôm nay'
          : _selectedDate.isYesterday
          ? 'Hôm qua'
          : _selectedDate.formatted,
      icon: Icons.calendar_today_rounded,
      onTap: _selectDate,
    );
  }

  Widget _buildNoteField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ghi chú',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _noteController,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Thêm ghi chú...'),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.textLight.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(child: Text(value)),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textLight,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showWalletPicker(List<Wallet> wallets, bool isToWallet) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isToWallet ? 'Chọn ví đích' : 'Chọn ví',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ...wallets.map(
              (wallet) => ListTile(
                leading: Icon(
                  Icons.account_balance_wallet_rounded,
                  color: wallet.color,
                ),
                title: Text(wallet.name),
                subtitle: Text(wallet.balance.currencyFormat),
                trailing:
                    (isToWallet ? _selectedToWallet : _selectedWallet)?.id ==
                        wallet.id
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () {
                  setState(() {
                    if (isToWallet) {
                      _selectedToWallet = wallet;
                    } else {
                      _selectedWallet = wallet;
                    }
                  });
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
