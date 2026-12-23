import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/services/pdf_reader.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

/// Makes a real PDF with one text per page.
Uint8List _pdf(List<String> pages, {String? password}) {
  final document = PdfDocument();
  if (password != null) {
    document.security.userPassword = password;
  }
  for (final text in pages) {
    document.pages.add().graphics.drawString(
      text,
      PdfStandardFont(PdfFontFamily.helvetica, 12),
      bounds: const Rect.fromLTWH(0, 0, 400, 400),
    );
  }
  final bytes = Uint8List.fromList(document.saveSync());
  document.dispose();
  return bytes;
}

Matcher _throwsPdf(String message) => throwsA(
  isA<PdfException>().having((e) => e.message, 'message', contains(message)),
);

void main() {
  test('reads each page, with accents', () async {
    final pages = await readPdfPages(_pdf(['Les réseaux', '', 'Été à la mer']));
    expect(pages, ['Les réseaux', '', 'Été à la mer']);
  });

  test('explains why a file cannot be read', () {
    expect(
      () => extractPdfPages(Uint8List.fromList('pas un pdf'.codeUnits)),
      _throwsPdf('n’est pas un PDF'),
    );
    expect(
      () => extractPdfPages(_pdf(['Secret'], password: 'test')),
      _throwsPdf('mot de passe'),
    );
    expect(
      () => extractPdfPages(_pdf(List.filled(maxPdfPages + 1, 'x'))),
      _throwsPdf('trop long'),
    );
  });
}
