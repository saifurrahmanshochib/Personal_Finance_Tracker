import '../entities/transaction_entity.dart';

abstract class TransactionRepository {
  Future<List<TransactionEntity>> getAllTransactions();
  Future<List<TransactionEntity>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  );
  Future<List<TransactionEntity>> getTransactionsByCategory(String categoryId);
  Future<List<TransactionEntity>> getTransactionsByAccount(String accountId);
  Future<TransactionEntity?> getTransactionById(String id);
  Future<void> addTransaction(TransactionEntity transaction);
  Future<void> updateTransaction(TransactionEntity transaction);
  Future<void> deleteTransaction(String id);
  Future<double> getTotalIncome(DateTime startDate, DateTime endDate);
  Future<double> getTotalExpense(DateTime startDate, DateTime endDate);
  Future<Map<String, double>> getExpensesByCategory(
    DateTime startDate,
    DateTime endDate,
  );
}
