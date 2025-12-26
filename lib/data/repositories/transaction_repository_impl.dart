import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/local_datasource.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final LocalDataSource localDataSource;

  TransactionRepositoryImpl({required this.localDataSource});

  @override
  Future<List<TransactionEntity>> getAllTransactions() async {
    final models = await localDataSource.getAllTransactions();
    final entities = models.map((m) => m.toEntity()).toList();
    // Sort by date descending (newest first)
    entities.sort((a, b) => b.date.compareTo(a.date));
    return entities;
  }

  @override
  Future<List<TransactionEntity>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final allTransactions = await getAllTransactions();
    return allTransactions.where((t) {
      return t.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
          t.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  @override
  Future<List<TransactionEntity>> getTransactionsByCategory(
    String categoryId,
  ) async {
    final allTransactions = await getAllTransactions();
    return allTransactions.where((t) => t.categoryId == categoryId).toList();
  }

  @override
  Future<List<TransactionEntity>> getTransactionsByAccount(
    String accountId,
  ) async {
    final allTransactions = await getAllTransactions();
    return allTransactions.where((t) => t.accountId == accountId).toList();
  }

  @override
  Future<TransactionEntity?> getTransactionById(String id) async {
    final model = await localDataSource.getTransactionById(id);
    return model?.toEntity();
  }

  @override
  Future<void> addTransaction(TransactionEntity transaction) async {
    final model = TransactionModel.fromEntity(transaction);
    await localDataSource.saveTransaction(model);
  }

  @override
  Future<void> updateTransaction(TransactionEntity transaction) async {
    final model = TransactionModel.fromEntity(transaction);
    await localDataSource.saveTransaction(model);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await localDataSource.deleteTransaction(id);
  }

  @override
  Future<double> getTotalIncome(DateTime startDate, DateTime endDate) async {
    final transactions = await getTransactionsByDateRange(startDate, endDate);
    double total = 0.0;
    for (final t in transactions) {
      if (t.type == TransactionType.income) {
        total += t.amount;
      }
    }
    return total;
  }

  @override
  Future<double> getTotalExpense(DateTime startDate, DateTime endDate) async {
    final transactions = await getTransactionsByDateRange(startDate, endDate);
    double total = 0.0;
    for (final t in transactions) {
      if (t.type == TransactionType.expense) {
        total += t.amount;
      }
    }
    return total;
  }

  @override
  Future<Map<String, double>> getExpensesByCategory(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final transactions = await getTransactionsByDateRange(startDate, endDate);
    final expenseTransactions = transactions.where(
      (t) => t.type == TransactionType.expense,
    );

    final Map<String, double> categoryExpenses = {};
    for (final transaction in expenseTransactions) {
      categoryExpenses[transaction.categoryId] =
          (categoryExpenses[transaction.categoryId] ?? 0) + transaction.amount;
    }
    return categoryExpenses;
  }
}
