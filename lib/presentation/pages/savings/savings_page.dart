import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/extensions.dart';
import '../../../domain/entities/savings_goal.dart';
import '../../blocs/savings/savings_bloc.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';

class SavingsPage extends StatefulWidget {
  const SavingsPage({super.key});

  @override
  State<SavingsPage> createState() => _SavingsPageState();
}

class _SavingsPageState extends State<SavingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<SavingsBloc>().add(LoadSavingsGoals());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mục tiêu tiết kiệm'),
        actions: [
          IconButton(
            onPressed: _showAddGoalDialog,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Đang thực hiện'),
            Tab(text: 'Hoàn thành'),
          ],
        ),
      ),
      body: BlocBuilder<SavingsBloc, SavingsState>(
        builder: (context, state) {
          if (state.status == SavingsStatus.loading) {
            return const LoadingIndicator();
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildGoalsList(
                state.activeGoals,
                isEmpty: state.activeGoals.isEmpty,
              ),
              _buildGoalsList(
                state.completedGoals,
                isEmpty: state.completedGoals.isEmpty,
                isCompleted: true,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGoalsList(
    List<SavingsGoal> goals, {
    bool isEmpty = false,
    bool isCompleted = false,
  }) {
    if (isEmpty) {
      return EmptyState(
        icon: isCompleted ? Icons.emoji_events_rounded : Icons.savings_rounded,
        title: isCompleted ? 'Chưa có mục tiêu hoàn thành' : 'Chưa có mục tiêu',
        subtitle: isCompleted
            ? 'Hoàn thành mục tiêu để thấy ở đây'
            : 'Tạo mục tiêu tiết kiệm để bắt đầu',
        action: isCompleted
            ? null
            : ElevatedButton.icon(
                onPressed: _showAddGoalDialog,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Tạo mục tiêu'),
              ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async =>
          context.read<SavingsBloc>().add(LoadSavingsGoals()),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: goals.length + 1,
        itemBuilder: (context, index) {
          if (index == goals.length) return const SizedBox(height: 80);
          return _buildGoalCard(goals[index]);
        },
      ),
    );
  }

  Widget _buildGoalCard(SavingsGoal goal) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () => _showGoalDetail(goal),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: goal.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      _getGoalIcon(goal.icon),
                      color: goal.color,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        if (goal.targetDate != null) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                goal.daysRemaining != null &&
                                        goal.daysRemaining! > 0
                                    ? 'Còn ${goal.daysRemaining} ngày'
                                    : goal.targetDate!.formatted,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (goal.isAchieved)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: AppColors.success,
                        size: 20,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    goal.currentAmount.currencyFormat,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: goal.color,
                    ),
                  ),
                  Text(
                    goal.targetAmount.currencyFormat,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: goal.progress.clamp(0.0, 1.0),
                  backgroundColor: AppColors.textLight.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(goal.color),
                  minHeight: 10,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${goal.percentComplete.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    'Còn thiếu: ${goal.remaining.currencyFormat}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              if (!goal.isCompleted) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showWithdrawDialog(goal),
                        icon: const Icon(Icons.remove_rounded, size: 18),
                        label: const Text('Rút'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showAddMoneyDialog(goal),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Nạp'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: goal.color,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showAddGoalDialog() {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    DateTime? targetDate;
    Color selectedColor = AppColors.primary;
    String selectedIcon = 'savings';

    final colors = [
      AppColors.primary,
      AppColors.success,
      AppColors.info,
      AppColors.warning,
      AppColors.error,
      Colors.purple,
      Colors.teal,
      Colors.orange,
    ];

    final icons = [
      'savings',
      'home',
      'directions_car',
      'flight',
      'phone_iphone',
      'laptop',
      'school',
      'favorite',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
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
                    'Tạo mục tiêu mới',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Tên mục tiêu',
                      hintText: 'VD: Mua xe máy',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Số tiền mục tiêu',
                      suffixText: '₫',
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Ngày hoàn thành (tùy chọn)'),
                    subtitle: Text(
                      targetDate?.formatted ?? 'Chưa chọn',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    trailing: const Icon(Icons.calendar_today_rounded),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().add(
                          const Duration(days: 30),
                        ),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(
                          const Duration(days: 3650),
                        ),
                      );
                      if (date != null) setModalState(() => targetDate = date);
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Biểu tượng',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: icons.map((icon) {
                      final isSelected = selectedIcon == icon;
                      return GestureDetector(
                        onTap: () => setModalState(() => selectedIcon = icon),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? selectedColor.withValues(alpha: 0.2)
                                : AppColors.textLight.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: isSelected
                                ? Border.all(color: selectedColor, width: 2)
                                : null,
                          ),
                          child: Icon(
                            _getGoalIcon(icon),
                            color: isSelected
                                ? selectedColor
                                : AppColors.textSecondary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Màu sắc',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: colors.map((color) {
                      final isSelected = selectedColor == color;
                      return GestureDetector(
                        onTap: () => setModalState(() => selectedColor = color),
                        child: Container(
                          width: 40,
                          height: 40,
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
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 20,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (nameController.text.isEmpty ||
                            amountController.text.isEmpty)
                          return;

                        final goal = SavingsGoal(
                          id: const Uuid().v4(),
                          name: nameController.text,
                          targetAmount: double.parse(
                            amountController.text.replaceAll(',', ''),
                          ),
                          targetDate: targetDate,
                          icon: selectedIcon,
                          color: selectedColor,
                          createdAt: DateTime.now(),
                          updatedAt: DateTime.now(),
                        );

                        context.read<SavingsBloc>().add(AddSavingsGoal(goal));
                        Navigator.pop(context);
                      },
                      child: const Text('Tạo mục tiêu'),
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

  void _showAddMoneyDialog(SavingsGoal goal) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nạp tiền'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Số tiền',
            suffixText: '₫',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isEmpty) return;
              final amount = double.parse(controller.text.replaceAll(',', ''));
              context.read<SavingsBloc>().add(
                AddToSavingsGoal(goal.id, amount),
              );
              Navigator.pop(context);
            },
            child: const Text('Nạp'),
          ),
        ],
      ),
    );
  }

  void _showWithdrawDialog(SavingsGoal goal) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rút tiền'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Số dư hiện tại: ${goal.currentAmount.currencyFormat}'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Số tiền rút',
                suffixText: '₫',
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isEmpty) return;
              final amount = double.parse(controller.text.replaceAll(',', ''));
              if (amount > goal.currentAmount) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Số tiền rút vượt quá số dư')),
                );
                return;
              }
              context.read<SavingsBloc>().add(
                WithdrawFromSavingsGoal(goal.id, amount),
              );
              Navigator.pop(context);
            },
            child: const Text('Rút'),
          ),
        ],
      ),
    );
  }

  void _showGoalDetail(SavingsGoal goal) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: goal.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(_getGoalIcon(goal.icon), color: goal.color, size: 36),
            ),
            const SizedBox(height: 16),
            Text(goal.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            _buildDetailRow('Mục tiêu', goal.targetAmount.currencyFormat),
            _buildDetailRow('Đã tiết kiệm', goal.currentAmount.currencyFormat),
            _buildDetailRow('Còn thiếu', goal.remaining.currencyFormat),
            _buildDetailRow(
              'Tiến độ',
              '${goal.percentComplete.toStringAsFixed(1)}%',
            ),
            if (goal.targetDate != null)
              _buildDetailRow('Hạn hoàn thành', goal.targetDate!.formatted),
            if (goal.dailySavingsNeeded != null && goal.dailySavingsNeeded! > 0)
              _buildDetailRow(
                'Cần tiết kiệm/ngày',
                goal.dailySavingsNeeded!.currencyFormat,
              ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _confirmDeleteGoal(goal);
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

  void _confirmDeleteGoal(SavingsGoal goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa mục tiêu?'),
        content: Text('Bạn có chắc muốn xóa "${goal.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              context.read<SavingsBloc>().add(DeleteSavingsGoal(goal.id));
              Navigator.pop(context);
            },
            child: const Text('Xóa', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  IconData _getGoalIcon(String icon) {
    switch (icon) {
      case 'home':
        return Icons.home_rounded;
      case 'directions_car':
        return Icons.directions_car_rounded;
      case 'flight':
        return Icons.flight_rounded;
      case 'phone_iphone':
        return Icons.phone_iphone_rounded;
      case 'laptop':
        return Icons.laptop_rounded;
      case 'school':
        return Icons.school_rounded;
      case 'favorite':
        return Icons.favorite_rounded;
      default:
        return Icons.savings_rounded;
    }
  }
}
