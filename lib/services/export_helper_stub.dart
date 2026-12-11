import 'package:flutter/services.dart';

Future<bool> downloadTextFile(String filename, String content, String mimeType) async {
  await Clipboard.setData(ClipboardData(text: content));
  return false;
}
