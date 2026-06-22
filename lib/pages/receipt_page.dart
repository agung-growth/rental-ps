import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/transaction_model.dart';
import '../utils/formatter.dart';

class ReceiptPage extends StatelessWidget {
  final TransactionModel trx;

  const ReceiptPage({super.key, required this.trx});

  @override
  Widget build(BuildContext context) {
    final startTime = trx.dateTime;
    final endTime = startTime.add(Duration(milliseconds: (trx.durationHours * 3600000).toInt()));
    final String formattedDuration = formatDuration(trx.durationHours);

    return Scaffold(
      backgroundColor: const Color(0xFF0E0E0E),
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        title: const Text("Struk Penyewaan"),
        centerTitle: true,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 10)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("🎮 Rental PS Pro",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.indigoAccent)),
                const SizedBox(height: 20),
                _infoRow("Nama Penyewa", trx.customerName),
                if (trx.contact != null && trx.contact!.isNotEmpty)
                  _infoRow("Kontak", trx.contact!),
                _infoRow("Nama PS", trx.psName),
                _infoRow("Durasi", formattedDuration),
                _infoRow("Total Bayar", "Rp ${trx.totalPrice}"),
                _infoRow("Waktu Mulai", formatDateTime(startTime)),
                _infoRow("Waktu Selesai", formatDateTime(endTime)),
                const SizedBox(height: 24),
                const Divider(color: Colors.white24),
                const SizedBox(height: 12),
                const Text(
                  "✅ Terima kasih telah menyewa",
                  style: TextStyle(fontStyle: FontStyle.italic, color: Colors.white70),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.print, color: Colors.white),
                      label: const Text(
                        "Cetak Struk",
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[800]),
                      onPressed: () => _printPDF(context, formattedDuration, startTime, endTime),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      label: const Text(
                        "Tutup",
                      style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                      onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54)),
          Flexible(
            child: Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  void _printPDF(BuildContext context, String durationText, DateTime start, DateTime end) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Padding(
          padding: const pw.EdgeInsets.all(20),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text("🎮 Rental PS Pro", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              _buildPDFRow("Nama Penyewa", trx.customerName),
              if (trx.contact != null && trx.contact!.isNotEmpty)
                _buildPDFRow("Kontak", trx.contact!),
              _buildPDFRow("Nama PS", trx.psName),
              _buildPDFRow("Durasi", durationText),
              _buildPDFRow("Total Bayar", "Rp ${trx.totalPrice}"),
              _buildPDFRow("Waktu Mulai", formatDateTime(start)),
              _buildPDFRow("Waktu Selesai", formatDateTime(end)),
              pw.SizedBox(height: 20),
              pw.Center(child: pw.Text("✅ Terima kasih telah menyewa", style: const pw.TextStyle(fontSize: 14))),
            ],
          ),
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  pw.Widget _buildPDFRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 14)),
          pw.Text(value, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }
}
