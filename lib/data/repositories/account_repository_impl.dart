import '../../domain/entities/account_entity.dart';
import '../../domain/repositories/account_repository.dart';
import '../datasources/local_datasource.dart';
import '../models/account_model.dart';

class AccountRepositoryImpl implements AccountRepository {
  final LocalDataSource localDataSource;

  AccountRepositoryImpl({required this.localDataSource});

  @override
  Future<List<AccountEntity>> getAllAccounts() async {
    final models = await localDataSource.getAllAccounts();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<AccountEntity?> getAccountById(String id) async {
    final model = await localDataSource.getAccountById(id);
    return model?.toEntity();
  }

  @override
  Future<AccountEntity?> getDefaultAccount() async {
    final allAccounts = await getAllAccounts();
    try {
      return allAccounts.firstWhere((a) => a.isDefault);
    } catch (_) {
      return allAccounts.isNotEmpty ? allAccounts.first : null;
    }
  }

  @override
  Future<void> addAccount(AccountEntity account) async {
    final model = AccountModel.fromEntity(account);
    await localDataSource.saveAccount(model);
  }

  @override
  Future<void> updateAccount(AccountEntity account) async {
    final model = AccountModel.fromEntity(account);
    await localDataSource.saveAccount(model);
  }

  @override
  Future<void> deleteAccount(String id) async {
    await localDataSource.deleteAccount(id);
  }

  @override
  Future<void> updateBalance(
    String accountId,
    double amount, {
    bool isDebit = false,
  }) async {
    final account = await getAccountById(accountId);
    if (account != null) {
      final finalAmount = isDebit ? -amount : amount;
      final updatedAccount = account.copyWith(
        balance: account.balance + finalAmount,
        updatedAt: DateTime.now(),
      );
      await updateAccount(updatedAccount);
    }
  }

  @override
  Future<void> initializeDefaultAccount() async {
    final existingAccounts = await getAllAccounts();
    if (existingAccounts.isEmpty) {
      await addAccount(AccountEntity.defaultAccount);
    }
  }
}
