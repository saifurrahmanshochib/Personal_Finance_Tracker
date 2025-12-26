import '../entities/account_entity.dart';

abstract class AccountRepository {
  Future<List<AccountEntity>> getAllAccounts();
  Future<AccountEntity?> getAccountById(String id);
  Future<AccountEntity?> getDefaultAccount();
  Future<void> addAccount(AccountEntity account);
  Future<void> updateAccount(AccountEntity account);
  Future<void> deleteAccount(String id);
  Future<void> updateBalance(
    String accountId,
    double amount, {
    bool isDebit = false,
  });
  Future<void> initializeDefaultAccount();
}
