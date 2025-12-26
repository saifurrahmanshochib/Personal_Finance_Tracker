import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/account_repository.dart';
import '../../../domain/entities/account_entity.dart';
import 'account_event.dart';
import 'account_state.dart';

class AccountBloc extends Bloc<AccountEvent, AccountState> {
  final AccountRepository repository;

  AccountBloc({required this.repository}) : super(const AccountState()) {
    on<LoadAccounts>(_onLoadAccounts);
    on<InitializeDefaultAccount>(_onInitializeDefaultAccount);
    on<AddAccount>(_onAddAccount);
    on<UpdateAccount>(_onUpdateAccount);
    on<DeleteAccount>(_onDeleteAccount);
    on<UpdateAccountBalance>(_onUpdateAccountBalance);
  }

  Future<void> _onLoadAccounts(
    LoadAccounts event,
    Emitter<AccountState> emit,
  ) async {
    emit(state.copyWith(status: AccountStatus.loading));
    try {
      final accounts = await repository.getAllAccounts();
      emit(state.copyWith(status: AccountStatus.success, accounts: accounts));
    } catch (e) {
      emit(
        state.copyWith(
          status: AccountStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onInitializeDefaultAccount(
    InitializeDefaultAccount event,
    Emitter<AccountState> emit,
  ) async {
    try {
      final accounts = await repository.getAllAccounts();
      if (accounts.isEmpty) {
        // Create default accounts
        final now = DateTime.now();
        final defaultAccounts = [
          AccountEntity.defaultAccount,
          AccountEntity(
            id: 'bank_account',
            name: 'Bank Account',
            type: AccountType.bank,
            balance: 0,
            color: const Color(0xFF2196F3),
            icon: Icons.account_balance,
            currency: 'USD',
            isDefault: false,
            createdAt: now,
            updatedAt: now,
          ),
          AccountEntity(
            id: 'savings_account',
            name: 'Savings',
            type: AccountType.savings,
            balance: 0,
            color: const Color(0xFF9C27B0),
            icon: Icons.savings,
            currency: 'USD',
            isDefault: false,
            createdAt: now,
            updatedAt: now,
          ),
        ];

        for (final account in defaultAccounts) {
          await repository.addAccount(account);
        }
      }
    } catch (e) {
      // Silent fail - will load whatever exists
    }
  }

  Future<void> _onAddAccount(
    AddAccount event,
    Emitter<AccountState> emit,
  ) async {
    try {
      await repository.addAccount(event.account);
      add(LoadAccounts());
    } catch (e) {
      emit(
        state.copyWith(
          status: AccountStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateAccount(
    UpdateAccount event,
    Emitter<AccountState> emit,
  ) async {
    try {
      await repository.updateAccount(event.account);
      add(LoadAccounts());
    } catch (e) {
      emit(
        state.copyWith(
          status: AccountStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteAccount(
    DeleteAccount event,
    Emitter<AccountState> emit,
  ) async {
    try {
      await repository.deleteAccount(event.id);
      add(LoadAccounts());
    } catch (e) {
      emit(
        state.copyWith(
          status: AccountStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateAccountBalance(
    UpdateAccountBalance event,
    Emitter<AccountState> emit,
  ) async {
    try {
      await repository.updateBalance(
        event.accountId,
        event.amount,
        isDebit: event.isDebit,
      );
      add(LoadAccounts());
    } catch (e) {
      emit(
        state.copyWith(
          status: AccountStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
