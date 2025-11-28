import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/extensions.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/recurring_transaction.dart';
import '../../../domain/entities/transaction.dart';
import '../../blocs/category/category_bloc.dart';
import '../../blocs/recurring/recurring_bloc.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../../widgets/common/category_icon.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';

class RecurringPage extends StatefulWidget {
  const RecurringPage({super.key});

  @override
  State<RecurringPage> createState() => _RecurringPageState();
}

class _RecurringPageState extends State<RecurringPage> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    context.read<RecurringBloc>().add(LoadRecurringTransactions());
    context.read<CategoryBloc>().add(LoadCategories());
    context.read<WalletBloc>().add(LoadWallets());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Giao dịch định kỳ'),
        actions: [
          IconButton(
            onPressed: _showAddDialog,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: BlocBuilder<RecurringBloc, RecurringState>(
        builder: (context, state) {
          if (state.status == RecurringStatus.loading) {
            return const LoadingIndicator();
          }

          if (state.recurringTransactions.isEmpty) {
            return EmptyState(
              icon: Icons.repeat_rounded,
              title: 'Chưa có giao dịch định kỳ',
              subtitle:
                  'Tạo giao dịch tự động lặp lại như tiền thuê nhà, lương...',
              action: ElevatedButton.icon(
                onPressed: _showAddDialog,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Tạo mới'),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _loadData(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (state.dueTransactions.isNotEmpty) ...[
                  _buildDueSection(state.dueTransactions),
                  const SizedBox(height: 24),
                ],
                Text(
                  'Tất cả giao dịch định kỳ',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                ...state.recurringTransactions.map(_buildRecurringCard),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDueSection(List<RecurringTransaction> dueList) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.notifications_active_rounded,
                color: AppColors.warning,
              ),
              const SizedBox(width: 8),
              Text(
                'Cần thực hiện (${dueList.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...dueList.map((r) => _buildDueItem(r)),
        ],
      ),
    );
  }

  Widget _buildDueItem(RecurringTransaction recurring) {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, categoryState) {
        final category = categoryState.categories.cast<Category?>().firstWhere(
          (c) => c?.id == recurring.categoryId,
          orElse: () => null,
        );

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              if (category != null)
                CategoryIcon(category: category, size: 40)
              else
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.textLight.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.receipt_rounded, size: 20),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recurring.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      recurring.isOverdue ? 'Quá hạn' : 'Hôm nay',
                      style: TextStyle(
                        fontSize: 12,
                        color: recurring.isOverdue
                            ? AppColors.error
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                recurring.amount.currencyFormat,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: recurring.type == TransactionType.income
                      ? AppColors.success
                      : AppColors.error,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => _executeRecurring(recurring),
                icon: const Icon(Icons.check_circle_rounded),
                color: AppColors.success,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecurringCard(RecurringTransaction recurring) {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, categoryState) {
        final category = categoryState.categories.cast<Category?>().firstWhere(
          (c) => c?.id == recurring.categoryId,
          orElse: () => null,
        );

        return Dismissible(
          key: Key(recurring.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.delete_rounded, color: Colors.white),
          ),
          confirmDismiss: (_) => _confirmDelete(recurring),
          child: Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: InkWell(
              onTap: () => _showDetailDialog(recurring, category),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    if (category != null)
                      CategoryIcon(category: category, size: 48)
                    else
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.textLight.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.receipt_rounded),
                      ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            recurring.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.repeat_rounded,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                recurring.frequencyLabel,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Icon(
                                Icons.schedule_rounded,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                recurring.nextExecuteDate.formatted,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          recurring.amount.currencyFormat,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: recurring.type == TransactionType.income
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ),
                        if (!recurring.isActive)
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.textLight.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Tạm dừng',
                              style: TextStyle(fontSize: 10),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAddDialog() {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    TransactionType selectedType = TransactionType.expense;
    RecurringFrequency selectedFrequency = RecurringFrequency.monthly;
    Category? selectedCategory;
    DateTime startDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final categoryState = context.watch<CategoryBloc>().state;
          final categories = selectedType == TransactionType.income
              ? categoryState.incomeCategories
              : categoryState.expenseCategories;

          return Padding(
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
                    'Tạo giao dịch định kỳ',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Tên giao dịch',
                      hintText: 'VD: Tiền thuê nhà',
                    ),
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
                  const SizedBox(height: 16),
                  Text(
                    'Loại giao dịch',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Chi tiêu'),
                        selected: selectedType == TransactionType.expense,
                        onSelected: (_) => setModalState(() {
                          selectedType = TransactionType.expense;
                          selectedCategory = null;
                        }),
                      ),
                      ChoiceChip(
                        label: const Text('Thu nhập'),
                        selected: selectedType == TransactionType.income,
                        onSelected: (_) => setModalState(() {
                          selectedType = TransactionType.income;
                          selectedCategory = null;
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tần suất',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: RecurringFrequency.values.map((freq) {
                      return ChoiceChip(
                        label: Text(_getFrequencyLabel(freq)),
                        selected: selectedFrequency == freq,
                        onSelected: (_) =>
                            setModalState(() => selectedFrequency = freq),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Danh mục',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories.map((cat) {
                      return ChoiceChip(
                        avatar: CategoryIcon(
                          category: cat,
                          size: 24,
                          showBackground: false,
                        ),
                        label: Text(cat.name),
                        selected: selectedCategory?.id == cat.id,
                        onSelected: (_) =>
                            setModalState(() => selectedCategory = cat),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (nameController.text.isEmpty ||
                            amountController.text.isEmpty ||
                            selectedCategory == null)
                          return;

                        final walletState = context.read<WalletBloc>().state;
                        final defaultWallet = walletState.wallets.firstWhere(
                          (w) => w.isDefault,
                          orElse: () => walletState.wallets.first,
                        );

                        final recurring = RecurringTransaction(
                          id: const Uuid().v4(),
                          name: nameController.text,
                          amount: double.parse(
                            amountController.text.replaceAll(',', ''),
                          ),
                          type: selectedType,
                          categoryId: selectedCategory!.id,
                          walletId: defaultWallet.id,
                          frequency: selectedFrequency,
                          startDate: startDate,
                          nextExecuteDate: startDate,
                          createdAt: DateTime.now(),
                          updatedAt: DateTime.now(),
                        );

                        context.read<RecurringBloc>().add(
                          AddRecurringTransaction(recurring),
                        );
                        Navigator.pop(context);
                      },
                      child: const Text('Tạo'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _getFrequencyLabel(RecurringFrequency freq) {
    switch (freq) {
      case RecurringFrequency.daily:
        return 'Hàng ngày';
      case RecurringFrequency.weekly:
        return 'Hàng tuần';
      case RecurringFrequency.biweekly:
        return '2 tuần';
      case RecurringFrequency.monthly:
        return 'Hàng tháng';
      case RecurringFrequency.yearly:
        return 'Hàng năm';
    }
  }

  void _executeRecurring(RecurringTransaction recurring) {
    context.read<RecurringBloc>().add(
      ExecuteRecurringTransaction(recurring.id),
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Đã thực hiện: ${recurring.name}')));
  }

  Future<bool> _confirmDelete(RecurringTransaction recurring) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Xóa giao dịch định kỳ?'),
            content: Text('Bạn có chắc muốn xóa "${recurring.name}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () {
                  context.read<RecurringBloc>().add(
                    DeleteRecurringTransaction(recurring.id),
                  );
                  Navigator.pop(context, true);
                },
                child: const Text(
                  'Xóa',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showDetailDialog(RecurringTransaction recurring, Category? category) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (category != null)
                  CategoryIcon(category: category, size: 48)
                else
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.repeat_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recurring.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        recurring.type == TransactionType.income
                            ? 'Thu nhập'
                            : 'Chi tiêu',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildDetailRow('Số tiền', recurring.amount.currencyFormat),
            _buildDetailRow('Tần suất', recurring.frequencyLabel),
            _buildDetailRow(
              'Ngày tiếp theo',
              recurring.nextExecuteDate.formatted,
            ),
            if (recurring.lastExecutedDate != null)
              _buildDetailRow(
                'Lần cuối',
                recurring.lastExecutedDate!.formatted,
              ),
            _buildDetailRow(
              'Trạng thái',
              recurring.isActive ? 'Đang hoạt động' : 'Tạm dừng',
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _confirmDelete(recurring);
                    },
                    icon: const Icon(
                      Icons.delete_rounded,
                      color: AppColors.error,
                    ),
                    label: const Text(
                      'Xóa',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final updated = recurring.copyWith(
                        isActive: !recurring.isActive,
                        updatedAt: DateTime.now(),
                      );
                      context.read<RecurringBloc>().add(
                        UpdateRecurringTransaction(updated),
                      );
                      Navigator.pop(context);
                    },
                    icon: Icon(
                      recurring.isActive
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    label: Text(recurring.isActive ? 'Tạm dừng' : 'Kích hoạt'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
