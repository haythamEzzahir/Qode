import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

/// A PDF that cannot be used. [message] is shown to the user, in French.
class PdfException implements Exception {
  const PdfException(this.message);

  final String message;

  @override
  String toString() => message;
}

const int maxPdfPages = 400;
const int _maxPdfBytes = 20 * 1024 * 1024;

/// Opens the file picker of the phone. Returns null when the user cancels.
Future<Uint8List?> pickPdf() async {
  const pdf = XTypeGroup(
    label: 'PDF',
    extensions: ['pdf'],
    mimeTypes: ['application/pdf'],
    uniformTypeIdentifiers: ['com.adobe.pdf'],
  );
  final file = await openFile(acceptedTypeGroups: [pdf]);
  if (file == null) {
    return null;
  }
  if (await file.length() > _maxPdfBytes) {
    throw const PdfException('Ce PDF est trop lourd (20 Mo max).');
  }
  return file.readAsBytes();
}

/// Reads the text of each page. A long course takes a few seconds, so the work
/// is done outside the UI thread.
Future<List<String>> readPdfPages(Uint8List bytes) =>
    compute(extractPdfPages, bytes);

List<String> extractPdfPages(Uint8List bytes) {
  final PdfDocument document;
  try {
    document = PdfDocument(inputBytes: bytes);
  } catch (error) {
    throw PdfException(
      '$error'.contains('password')
          ? 'Ce PDF est protégé par un mot de passe.'
          : 'Ce fichier n’est pas un PDF lisible.',
    );
  }
  try {
    final count = document.pages.count;
    if (count > maxPdfPages) {
      throw const PdfException(
        'Ce PDF est trop long ($maxPdfPages pages max).',
      );
    }
    final extractor = PdfTextExtractor(document);
    return [
      for (var page = 0; page < count; page++)
        _clean(extractor.extractText(startPageIndex: page, endPageIndex: page)),
    ];
  } on PdfException {
    rethrow;
  } catch (_) {
    throw const PdfException('Le texte de ce PDF ne peut pas être lu.');
  } finally {
    document.dispose();
  }
}

String _clean(String text) =>
    text
        .replaceAll(RegExp(r'[^\S\n]+'), ' ')
        .replaceAll(RegExp(r' ?\n[ \n]*'), '\n')
        .trim();
