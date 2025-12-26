import 'package:equatable/equatable.dart';
import '../../../domain/entities/account_entity.dart';

enum AccountStatus { initial, loading, success, failure }

class AccountState extends Equatable {
  final AccountStatus status;
  final List<AccountEntity> accounts;
  final String? errorMessage;

  const AccountState({
    this.status = AccountStatus.initial,
    this.accounts = const [],
    this.errorMessage,
  });

  double get totalBalance =>
      accounts.fold(0.0, (sum, acc) => sum + acc.balance);

  AccountEntity? get defaultAccount {
    try {
      return accounts.firstWhere((acc) => acc.isDefault);
    } catch (_) {
      return accounts.isNotEmpty ? accounts.first : null;
    }
  }

  AccountEntity? getAccountById(String id) {
    try {
      return accounts.firstWhere((acc) => acc.id == id);
    } catch (_) {
      return null;
    }
  }

  AccountState copyWith({
    AccountStatus? status,
    List<AccountEntity>? accounts,
    String? errorMessage,
  }) {
    return AccountState(
      status: status ?? this.status,
      accounts: accounts ?? this.accounts,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, accounts, errorMessage];
}
