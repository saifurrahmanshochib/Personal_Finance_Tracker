// Mobile-specific implementation using dart:io
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Exports file on mobile by saving to documents and opening share sheet
Future<void> exportFile(String content, String fileName) async {
  final directory = await getApplicationDocumentsDirectory();
  final path = '${directory.path}/$fileName';
  final file = File(path);
  await file.writeAsString(content);
  
  await Share.shareXFiles(
    [XFile(path, mimeType: 'text/csv')],
    subject: 'Finance Tracker Export',
  );
}

/// Picks and reads a file on mobile
Future<String?> pickAndReadFile() async {
  return null;
}

/// Reads file content from path
Future<String> readFileContent(String path) async {
  final file = File(path);
  return await file.readAsString();
}
