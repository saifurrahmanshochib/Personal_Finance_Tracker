import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/account_model.dart';
import '../models/budget_model.dart';

class LocalDataSource {
  static const String transactionBoxName = 'transactions';
  static const String categoryBoxName = 'categories';
  static const String accountBoxName = 'accounts';
  static const String budgetBoxName = 'budgets';

  Box<TransactionModel>? _transactionBox;
  Box<CategoryModel>? _categoryBox;
  Box<AccountModel>? _accountBox;
  Box<BudgetModel>? _budgetBox;

  Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TransactionModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(CategoryModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(AccountModelAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(BudgetModelAdapter());
    }

    // Open boxes
    _transactionBox = await Hive.openBox<TransactionModel>(transactionBoxName);
    _categoryBox = await Hive.openBox<CategoryModel>(categoryBoxName);
    _accountBox = await Hive.openBox<AccountModel>(accountBoxName);
    _budgetBox = await Hive.openBox<BudgetModel>(budgetBoxName);
  }

  // Transaction operations
  Box<TransactionModel> get transactionBox {
    if (_transactionBox == null) {
      throw Exception('LocalDataSource not initialized. Call init() first.');
    }
    return _transactionBox!;
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    return transactionBox.values.toList();
  }

  Future<TransactionModel?> getTransactionById(String id) async {
    return transactionBox.get(id);
  }

  Future<void> saveTransaction(TransactionModel transaction) async {
    await transactionBox.put(transaction.id, transaction);
  }

  Future<void> deleteTransaction(String id) async {
    await transactionBox.delete(id);
  }

  // Category operations
  Box<CategoryModel> get categoryBox {
    if (_categoryBox == null) {
      throw Exception('LocalDataSource not initialized. Call init() first.');
    }
    return _categoryBox!;
  }

  Future<List<CategoryModel>> getAllCategories() async {
    return categoryBox.values.toList();
  }

  Future<CategoryModel?> getCategoryById(String id) async {
    return categoryBox.get(id);
  }

  Future<void> saveCategory(CategoryModel category) async {
    await categoryBox.put(category.id, category);
  }

  Future<void> deleteCategory(String id) async {
    await categoryBox.delete(id);
  }

  // Account operations
  Box<AccountModel> get accountBox {
    if (_accountBox == null) {
      throw Exception('LocalDataSource not initialized. Call init() first.');
    }
    return _accountBox!;
  }

  Future<List<AccountModel>> getAllAccounts() async {
    return accountBox.values.toList();
  }

  Future<AccountModel?> getAccountById(String id) async {
    return accountBox.get(id);
  }

  Future<void> saveAccount(AccountModel account) async {
    await accountBox.put(account.id, account);
  }

  Future<void> deleteAccount(String id) async {
    await accountBox.delete(id);
  }

  // Budget operations
  Box<BudgetModel> get budgetBox {
    if (_budgetBox == null) {
      throw Exception('LocalDataSource not initialized. Call init() first.');
    }
    return _budgetBox!;
  }

  Future<List<BudgetModel>> getAllBudgets() async {
    return budgetBox.values.toList();
  }

  Future<BudgetModel?> getBudgetById(String id) async {
    return budgetBox.get(id);
  }

  Future<void> saveBudget(BudgetModel budget) async {
    await budgetBox.put(budget.id, budget);
  }

  Future<void> deleteBudget(String id) async {
    await budgetBox.delete(id);
  }

  // Clean up
  Future<void> close() async {
    await _transactionBox?.close();
    await _categoryBox?.close();
    await _accountBox?.close();
    await _budgetBox?.close();
  }

  Future<void> clearAll() async {
    await _transactionBox?.clear();
    await _categoryBox?.clear();
    await _accountBox?.clear();
    await _budgetBox?.clear();
  }
}
