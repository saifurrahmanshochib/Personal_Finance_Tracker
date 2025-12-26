import 'dart:io';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../data/datasources/local_datasource.dart';

class DataManagementService {
  final TransactionRepository transactionRepository;
  final LocalDataSource localDataSource;

  DataManagementService({
    required this.transactionRepository,
    required this.localDataSource,
  });

  /// Exports all transactions to a CSV file and shares it.
  Future<void> exportTransactions() async {
    try {
      final transactions = await transactionRepository.getAllTransactions();
      if (transactions.isEmpty) {
        throw Exception('No transactions to export');
      }

      // Convert to List of Lists
      List<List<dynamic>> rows = [];

      // Header
      rows.add([
        'ID',
        'Title',
        'Amount',
        'Type (0=Expense, 1=Income)',
        'CategoryId',
        'Date (ISO8601)',
        'Note',
      ]);

      // Data
      for (var t in transactions) {
        rows.add([
          t.id,
          t.title,
          t.amount,
          t.isIncome ? 1 : 0,
          t.categoryId,
          t.date.toIso8601String(),
          t.note ?? '',
        ]);
      }

      // Generate CSV String
      String csvData = const ListToCsvConverter().convert(rows);

      // Save to temp file
      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/transactions_export.csv';
      final file = File(path);
      await file.writeAsString(csvData);

      // Share file
      await Share.shareXFiles([
        XFile(path, mimeType: 'text/csv'),
      ], text: 'My Finance Transactions');
    } catch (e) {
      debugPrint('Export Error: $e');
      rethrow;
    }
  }

  /// Imports transactions from a CSV file selected by the user.
  Future<int> importTransactions() async {
    try {
      // Pick file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result == null || result.files.single.path == null) {
        return 0; // Canceled
      }

      File file = File(result.files.single.path!);
      final input = await file.readAsString();

      // Parse CSV
      List<List<dynamic>> rows = const CsvToListConverter().convert(input);

      if (rows.isEmpty || rows.length < 2) {
        throw Exception('Invalid or empty CSV file');
      }

      int count = 0;
      // Skip header (index 0), start from 1
      for (int i = 1; i < rows.length; i++) {
        final row = rows[i];
        if (row.length < 7) continue;

        try {
          final id = row[0].toString().isEmpty
              ? const Uuid().v4()
              : row[0].toString();
          final title = row[1].toString();
          final amount = double.tryParse(row[2].toString()) ?? 0.0;
          final typeInt =
              int.tryParse(row[3].toString()) ?? 0; // 0=Expense, 1=Income
          final categoryId = row[4].toString();
          final dateStr = row[5].toString();
          final note = row[6].toString();

          final transaction = TransactionEntity(
            id: id,
            title: title,
            amount: amount,
            type: typeInt == 1
                ? TransactionType.income
                : TransactionType.expense,
            categoryId: categoryId.isEmpty
                ? 'default_category'
                : categoryId, // Safety fallback
            date: DateTime.tryParse(dateStr) ?? DateTime.now(),
            note: note.isEmpty ? null : note,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          await transactionRepository.addTransaction(transaction);
          count++;
        } catch (e) {
          debugPrint('Error parsing row $i: $e');
          // Continue to next row
        }
      }
      return count;
    } catch (e) {
      debugPrint('Import Error: $e');
      rethrow;
    }
  }

  /// Clears all app data.
  Future<void> clearAllData() async {
    await localDataSource.clearAll();
  }
}
