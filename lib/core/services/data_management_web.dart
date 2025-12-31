// Web-specific implementation using dart:html
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:convert';

/// Exports file on web by triggering a browser download
Future<void> exportFile(String content, String fileName) async {
  final bytes = utf8.encode(content);
  final blob = html.Blob([bytes], 'text/csv');
  final url = html.Url.createObjectUrlFromBlob(blob);
  
  final anchor = html.AnchorElement()
    ..href = url
    ..style.display = 'none'
    ..download = fileName;
  
  html.document.body?.children.add(anchor);
  anchor.click();
  
  // Cleanup
  html.document.body?.children.remove(anchor);
  html.Url.revokeObjectUrl(url);
}

/// Picks and reads a file on web
Future<String?> pickAndReadFile() async {
  // Web file picker is handled differently through file_picker package
  return null;
}

/// Reads file content - not used on web (uses bytes instead)
Future<String> readFileContent(String path) async {
  throw UnsupportedError('Use bytes on web platform');
}
