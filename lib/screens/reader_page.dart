import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class ReaderPage extends StatelessWidget {
  final String pdfUrl;

  const ReaderPage({super.key, required this.pdfUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("📖 Đọc sách")),
      body: Center(
        child: Text("PDF path: $pdfUrl"),
      ),
    );
  }
}
