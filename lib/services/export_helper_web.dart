import 'dart:convert';
import 'package:web/web.dart' as web;

Future<bool> downloadTextFile(String filename, String content, String mimeType) async {
  final bytes = utf8.encode(content);
  final b64 = base64Encode(bytes);
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement
    ..href = 'data:$mimeType;charset=utf-8;base64,$b64'
    ..download = filename;
  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
  return true;
}
