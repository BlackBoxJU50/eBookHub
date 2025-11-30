import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfReaderPage extends StatelessWidget {
  final String bookId;
  final String? tutorialId;

  const PdfReaderPage({super.key, required this.bookId, this.tutorialId});

  @override
  Widget build(BuildContext context) {
    // For demo, load a static PDF regardless of bookId/tutorialId
    return Scaffold(
      appBar: AppBar(title: const Text("PDF Reader")),
      body: SfPdfViewer.asset('lib/src/assets/pdfs/sample_book.pdf'),
    );
  }
}
