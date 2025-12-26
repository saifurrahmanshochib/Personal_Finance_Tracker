import 'package:equatable/equatable.dart';
import '../../../domain/entities/transaction_entity.dart';

enum TransactionStatus { initial, loading, success, failure }

class TransactionState extends Equatable {
  final TransactionStatus status;
  final List<TransactionEntity> transactions;
  final List<TransactionEntity> filteredTransactions;
  final double totalIncome;
  final double totalExpense;
  final String? selectedCategoryId;
  final String? errorMessage;
  final DateTime? startDate;
  final DateTime? endDate;

  const TransactionState({
    this.status = TransactionStatus.initial,
    this.transactions = const [],
    this.filteredTransactions = const [],
    this.totalIncome = 0.0,
    this.totalExpense = 0.0,
    this.selectedCategoryId,
    this.errorMessage,
    this.startDate,
    this.endDate,
  });

  double get balance => totalIncome - totalExpense;

  TransactionState copyWith({
    TransactionStatus? status,
    List<TransactionEntity>? transactions,
    List<TransactionEntity>? filteredTransactions,
    double? totalIncome,
    double? totalExpense,
    String? selectedCategoryId,
    String? errorMessage,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return TransactionState(
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      filteredTransactions: filteredTransactions ?? this.filteredTransactions,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpense: totalExpense ?? this.totalExpense,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      errorMessage: errorMessage ?? this.errorMessage,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }

  @override
  List<Object?> get props => [
        status,
        transactions,
        filteredTransactions,
        totalIncome,
        totalExpense,
        selectedCategoryId,
        errorMessage,
        startDate,
        endDate,
      ];
}
