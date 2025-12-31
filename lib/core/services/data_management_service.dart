import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';

// Conditional imports for platform-specific code
import 'data_management_stub.dart'
    if (dart.library.html) 'data_management_web.dart'
    if (dart.library.io) 'data_management_mobile.dart' as platform;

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

  /// Exports all transactions to a CSV file.
  /// On web: triggers a browser download
  /// On mobile: opens share sheet
  Future<String> exportTransactions() async {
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
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'transactions_$timestamp.csv';

      // Use platform-specific export
      await platform.exportFile(csvData, fileName);

      debugPrint('Export: File exported as $fileName');
      return fileName;
    } catch (e) {
      debugPrint('Export Error: $e');
      rethrow;
    }
  }

  /// Imports transactions from a CSV file selected by the user.
  Future<int> importTransactions() async {
    try {
      // Pick file - use withData for web support
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true, // Important for web - gets file bytes
      );

      if (result == null || result.files.isEmpty) {
        return 0; // Canceled
      }

      final file = result.files.single;
      String input;
      
      // On web, path is null but bytes are available
      if (file.bytes != null) {
        input = utf8.decode(file.bytes!);
      } else if (file.path != null) {
        // On mobile/desktop, use the file path
        input = await platform.readFileContent(file.path!);
      } else {
        throw Exception('Could not read file');
      }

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
