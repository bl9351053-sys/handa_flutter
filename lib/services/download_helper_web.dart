// Web-only implementation for downloading CSV files in the browser
import 'dart:convert';
import 'dart:html' as html;

String? webDownloadCsv(String fileName, String contents) {
  final bytes = utf8.encode(contents);
  final blob = html.Blob([bytes], 'text/csv;charset=utf-8;');
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..style.display = 'none';
  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  html.Url.revokeObjectUrl(url);
  return url;
}
