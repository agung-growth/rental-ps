import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../utils/formatter.dart';

class TransactionCard extends StatelessWidget {
  final TransactionModel transaction;

  const TransactionCard({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ListTile(
        title: Text(transaction.psName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Penyewa: ${transaction.customerName}'),
            if (transaction.contact != null && transaction.contact!.isNotEmpty)
              Text('Kontak: ${transaction.contact}'),
            Text('Durasi: ${transaction.durationHours} jam'),
            Text('Total: Rp ${transaction.totalPrice}'),
            Text('Tanggal Sewa: ${formatDateTime(transaction.dateTime)}'),
            Text('Tanggal Kembali: ${transaction.returnDate != null ? formatDateTime(transaction.returnDate!) : "Belum dikembalikan"}'),
            if (transaction.rating != null)
              Text('Rating: ${transaction.rating} ⭐'),
          ],
        ),
      ),
    );
  }
}
