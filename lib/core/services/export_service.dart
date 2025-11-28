import 'package:intl/intl.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/wallet.dart';

class ExportService {
  /// Xuất danh sách giao dịch ra CSV
  static String exportTransactionsToCSV({
    required List<Transaction> transactions,
    required List<Category> categories,
    required List<Wallet> wallets,
  }) {
    final buffer = StringBuffer();

    // Header
    buffer.writeln('Ngày,Loại,Danh mục,Ví,Số tiền,Ghi chú');

    // Data rows
    for (final t in transactions) {
      final category = categories.cast<Category?>().firstWhere(
        (c) => c?.id == t.categoryId,
        orElse: () => null,
      );
      final wallet = wallets.cast<Wallet?>().firstWhere(
        (w) => w?.id == t.walletId,
        orElse: () => null,
      );

      final date = DateFormat('dd/MM/yyyy').format(t.date);
      final type = _getTypeLabel(t.type);
      final categoryName = category?.name ?? 'Không xác định';
      final walletName = wallet?.name ?? 'Không xác định';
      final amount = t.type == TransactionType.expense ? -t.amount : t.amount;
      final note = (t.note ?? '').replaceAll(',', ';'); // Escape commas

      buffer.writeln('$date,$type,$categoryName,$walletName,$amount,$note');
    }

    return buffer.toString();
  }

  /// Xuất báo cáo tổng hợp
  static String exportSummaryReport({
    required List<Transaction> transactions,
    required List<Category> categories,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    final buffer = StringBuffer();
    final dateFormat = DateFormat('dd/MM/yyyy');

    // Header
    buffer.writeln('BÁO CÁO CHI TIÊU');
    buffer.writeln(
      'Từ ${dateFormat.format(startDate)} đến ${dateFormat.format(endDate)}',
    );
    buffer.writeln('');

    // Tổng quan
    final income = transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
    final expense = transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    buffer.writeln('TỔNG QUAN');
    buffer.writeln('Tổng thu nhập,${_formatCurrency(income)}');
    buffer.writeln('Tổng chi tiêu,${_formatCurrency(expense)}');
    buffer.writeln('Số dư,${_formatCurrency(income - expense)}');
    buffer.writeln('');

    // Chi tiêu theo danh mục
    buffer.writeln('CHI TIÊU THEO DANH MỤC');
    final expenseByCategory = <String, double>{};
    for (final t in transactions.where(
      (t) => t.type == TransactionType.expense,
    )) {
      expenseByCategory[t.categoryId] =
          (expenseByCategory[t.categoryId] ?? 0) + t.amount;
    }

    final sortedCategories = expenseByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (final entry in sortedCategories) {
      final category = categories.cast<Category?>().firstWhere(
        (c) => c?.id == entry.key,
        orElse: () => null,
      );
      final percentage = expense > 0
          ? (entry.value / expense * 100).toStringAsFixed(1)
          : '0';
      buffer.writeln(
        '${category?.name ?? "Khác"},${_formatCurrency(entry.value)},$percentage%',
      );
    }

    return buffer.toString();
  }

  static String _getTypeLabel(TransactionType type) {
    switch (type) {
      case TransactionType.income:
        return 'Thu nhập';
      case TransactionType.expense:
        return 'Chi tiêu';
      case TransactionType.transfer:
        return 'Chuyển khoản';
    }
  }

  static String _formatCurrency(double amount) {
    final formatter = NumberFormat('#,###', 'vi_VN');
    return '${formatter.format(amount)} ₫';
  }
}
