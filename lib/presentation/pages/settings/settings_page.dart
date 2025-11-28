import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/datasources/realm_database.dart';
import '../../../di/injection.dart';
import '../../blocs/budget/budget_bloc.dart';
import '../../blocs/category/category_bloc.dart';
import '../../blocs/theme/theme_bloc.dart';
import '../../blocs/transaction/transaction_bloc.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../../blocs/recurring/recurring_bloc.dart';
import '../../blocs/savings/savings_bloc.dart';
import '../../widgets/common/app_card.dart';
import '../wallet/wallet_page.dart';
import '../recurring/recurring_page.dart';
import '../savings/savings_page.dart';
import 'category_management_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(
            context,
            title: 'Giao diện',
            children: [
              BlocBuilder<ThemeBloc, ThemeState>(
                builder: (context, state) {
                  return _buildSettingItem(
                    context,
                    icon: state.isDarkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    title: 'Chế độ tối',
                    trailing: Switch(
                      value: state.isDarkMode,
                      onChanged: (_) =>
                          context.read<ThemeBloc>().add(ToggleTheme()),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: 'Quản lý',
            children: [
              _buildSettingItem(
                context,
                icon: Icons.account_balance_wallet_rounded,
                title: 'Quản lý ví',
                subtitle: 'Thêm, sửa, xóa ví',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WalletPage()),
                  );
                },
              ),
              _buildSettingItem(
                context,
                icon: Icons.category_rounded,
                title: 'Quản lý danh mục',
                subtitle: 'Thêm, sửa, xóa danh mục',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CategoryManagementPage(),
                    ),
                  );
                },
              ),
              _buildSettingItem(
                context,
                icon: Icons.repeat_rounded,
                title: 'Giao dịch định kỳ',
                subtitle: 'Quản lý giao dịch tự động lặp lại',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RecurringPage()),
                  );
                },
              ),
              _buildSettingItem(
                context,
                icon: Icons.savings_rounded,
                title: 'Mục tiêu tiết kiệm',
                subtitle: 'Đặt và theo dõi mục tiêu tiết kiệm',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SavingsPage()),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: 'Dữ liệu',
            children: [
              _buildSettingItem(
                context,
                icon: Icons.delete_outline_rounded,
                title: 'Xóa tất cả dữ liệu',
                subtitle: 'Xóa toàn bộ giao dịch, ví, ngân sách',
                titleColor: AppColors.error,
                onTap: () => _showDeleteAllConfirmation(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: 'Thông tin',
            children: [
              _buildSettingItem(
                context,
                icon: Icons.info_rounded,
                title: 'Về ứng dụng',
                subtitle: 'Phiên bản 1.0.0',
                onTap: () => _showAboutDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        AppCard(
          margin: EdgeInsets.zero,
          padding: EdgeInsets.zero,
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Color? titleColor,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: (titleColor ?? AppColors.primary).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: titleColor ?? AppColors.primary, size: 22),
      ),
      title: Text(title, style: TextStyle(color: titleColor)),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing:
          trailing ??
          (onTap != null ? const Icon(Icons.chevron_right_rounded) : null),
      onTap: onTap,
    );
  }

  void _showDeleteAllConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa tất cả dữ liệu?'),
        content: const Text(
          'Hành động này không thể hoàn tác!\n\n'
          'Tất cả giao dịch, danh mục tùy chỉnh, ví và ngân sách sẽ bị xóa vĩnh viễn.\n\n'
          'Các danh mục mặc định sẽ được khôi phục.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _deleteAllData(context);
            },
            child: const Text(
              'Xóa tất cả',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _deleteAllData(BuildContext context) async {
    try {
      final database = getIt<RealmDatabase>();

      // Xóa tất cả dữ liệu
      database.realm.write(() {
        database.realm.deleteAll();
      });

      // Reload tất cả blocs
      if (context.mounted) {
        context.read<TransactionBloc>().add(LoadTransactions());
        context.read<WalletBloc>().add(LoadWallets());
        context.read<CategoryBloc>().add(LoadCategories());
        context.read<BudgetBloc>().add(LoadBudgets());
        context.read<RecurringBloc>().add(LoadRecurringTransactions());
        context.read<SavingsBloc>().add(LoadSavingsGoals());

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Đã xóa tất cả dữ liệu'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: AppStrings.appName,
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.account_balance_wallet_rounded,
          color: Colors.white,
          size: 32,
        ),
      ),
      children: const [
        Text(
          'Ứng dụng quản lý chi tiêu cá nhân giúp bạn theo dõi và kiểm soát tài chính một cách hiệu quả.\n\n'
          'Tính năng:\n'
          '• Quản lý thu chi, chuyển khoản\n'
          '• Nhiều ví (tiền mặt, ngân hàng, ví điện tử...)\n'
          '• Thống kê theo danh mục\n'
          '• Ngân sách theo tháng/tuần\n'
          '• Giao diện sáng/tối',
        ),
      ],
    );
  }
}
