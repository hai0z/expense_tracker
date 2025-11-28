import 'package:uuid/uuid.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/wallet.dart';
import '../../core/constants/app_colors.dart';

class DefaultData {
  static const _uuid = Uuid();

  static List<Category> get defaultCategories {
    final now = DateTime.now();
    return [
      // Expense categories
      Category(
        id: _uuid.v4(),
        name: 'Ăn uống',
        icon: 'food_drink',
        color: AppColors.categoryColors[0],
        type: TransactionType.expense,
        isDefault: true,
        order: 0,
        createdAt: now,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Mua sắm',
        icon: 'shopping',
        color: AppColors.categoryColors[1],
        type: TransactionType.expense,
        isDefault: true,
        order: 1,
        createdAt: now,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Di chuyển',
        icon: 'transport',
        color: AppColors.categoryColors[2],
        type: TransactionType.expense,
        isDefault: true,
        order: 2,
        createdAt: now,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Giải trí',
        icon: 'entertainment',
        color: AppColors.categoryColors[3],
        type: TransactionType.expense,
        isDefault: true,
        order: 3,
        createdAt: now,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Hóa đơn',
        icon: 'bills',
        color: AppColors.categoryColors[4],
        type: TransactionType.expense,
        isDefault: true,
        order: 4,
        createdAt: now,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Sức khỏe',
        icon: 'health',
        color: AppColors.categoryColors[5],
        type: TransactionType.expense,
        isDefault: true,
        order: 5,
        createdAt: now,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Giáo dục',
        icon: 'education',
        color: AppColors.categoryColors[6],
        type: TransactionType.expense,
        isDefault: true,
        order: 6,
        createdAt: now,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Du lịch',
        icon: 'travel',
        color: AppColors.categoryColors[7],
        type: TransactionType.expense,
        isDefault: true,
        order: 7,
        createdAt: now,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Khác',
        icon: 'other',
        color: AppColors.categoryColors[15],
        type: TransactionType.expense,
        isDefault: true,
        order: 8,
        createdAt: now,
      ),
      // Income categories
      Category(
        id: _uuid.v4(),
        name: 'Lương',
        icon: 'salary',
        color: AppColors.categoryColors[9],
        type: TransactionType.income,
        isDefault: true,
        order: 0,
        createdAt: now,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Thưởng',
        icon: 'bonus',
        color: AppColors.categoryColors[10],
        type: TransactionType.income,
        isDefault: true,
        order: 1,
        createdAt: now,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Đầu tư',
        icon: 'investment',
        color: AppColors.categoryColors[11],
        type: TransactionType.income,
        isDefault: true,
        order: 2,
        createdAt: now,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Freelance',
        icon: 'freelance',
        color: AppColors.categoryColors[12],
        type: TransactionType.income,
        isDefault: true,
        order: 3,
        createdAt: now,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Cho thuê',
        icon: 'rental',
        color: AppColors.categoryColors[13],
        type: TransactionType.income,
        isDefault: true,
        order: 4,
        createdAt: now,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Hoàn tiền',
        icon: 'refund',
        color: AppColors.categoryColors[14],
        type: TransactionType.income,
        isDefault: true,
        order: 5,
        createdAt: now,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Khác',
        icon: 'other',
        color: AppColors.categoryColors[8],
        type: TransactionType.income,
        isDefault: true,
        order: 6,
        createdAt: now,
      ),
    ];
  }

  static Wallet get defaultWallet {
    final now = DateTime.now();
    return Wallet(
      id: _uuid.v4(),
      name: 'Tiền mặt',
      type: WalletType.cash,
      balance: 0,
      icon: 'wallet',
      color: AppColors.primary,
      isDefault: true,
      includeInTotal: true,
      order: 0,
      createdAt: now,
      updatedAt: now,
    );
  }
}
