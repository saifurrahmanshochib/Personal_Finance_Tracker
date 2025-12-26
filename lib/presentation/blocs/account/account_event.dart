import 'package:equatable/equatable.dart';
import '../../../domain/entities/account_entity.dart';

abstract class AccountEvent extends Equatable {
  const AccountEvent();

  @override
  List<Object?> get props => [];
}

class LoadAccounts extends AccountEvent {}

class InitializeDefaultAccount extends AccountEvent {}

class AddAccount extends AccountEvent {
  final AccountEntity account;

  const AddAccount(this.account);

  @override
  List<Object?> get props => [account];
}

class UpdateAccount extends AccountEvent {
  final AccountEntity account;

  const UpdateAccount(this.account);

  @override
  List<Object?> get props => [account];
}

class DeleteAccount extends AccountEvent {
  final String id;

  const DeleteAccount(this.id);

  @override
  List<Object?> get props => [id];
}

class UpdateAccountBalance extends AccountEvent {
  final String accountId;
  final double amount;
  final bool isDebit;

  const UpdateAccountBalance({
    required this.accountId,
    required this.amount,
    required this.isDebit,
  });

  @override
  List<Object?> get props => [accountId, amount, isDebit];
}
