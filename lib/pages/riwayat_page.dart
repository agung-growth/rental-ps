import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../providers/rental_provider.dart';
import '../models/transaction_model.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    // Update setiap detik
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transaksi = Provider.of<RentalProvider>(context).transactions;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("Riwayat Transaksi", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: transaksi.isEmpty
          ? const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text("Belum ada transaksi.", style: TextStyle(color: Colors.white54)),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: transaksi.length,
        itemBuilder: (_, i) {
          final trx = transaksi[i];
          final waktu = trx.returnDate == null
              ? _getCountdown(trx)
              : _getElapsedTime(trx);

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: trx.returnDate != null
                      ? Colors.green.withAlpha((0.4 * 255).toInt())
                      : Colors.redAccent.withAlpha((0.4 * 255).toInt()),
                  blurRadius: 6,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(trx.psName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("👤 ${trx.customerName}", style: const TextStyle(color: Colors.white70)),
                    Text(_formatDuration(trx.durationHours), style: const TextStyle(color: Colors.white38)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("💰 Rp ${trx.totalPrice}", style: const TextStyle(color: Colors.lightGreenAccent)),
                    Text(
                      trx.returnDate != null ? "✅ Selesai" : "⏳ Disewa",
                      style: TextStyle(
                        color: trx.returnDate != null ? Colors.greenAccent : Colors.amber,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text("⏳ Waktu Pinjam : ${_formatDate(trx.dateTime)}", style: const TextStyle(color: Colors.white60, fontSize: 13)),
                Text(
                  trx.returnDate != null
                      ? "⏱️ Waktu Kembali : ${_formatDate(trx.returnDate!)}"
                      : "⏱️ Estimasi Kembali : ${_formatDate(trx.dateTime.add(Duration(milliseconds: (trx.durationHours * 3600000).toInt())
                  ))}",
                  style: const TextStyle(color: Colors.white60, fontSize: 13),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, color: Colors.cyanAccent, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      trx.returnDate == null
                          ? "Sisa waktu: $waktu"
                          : "Total digunakan: $waktu",
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
                if (trx.rating != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: List.generate(5, (index) {
                      return Icon(
                        index < trx.rating!
                            ? Icons.star
                            : Icons.star_border,
                        size: 20,
                        color: Colors.amber,
                      );
                    }),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDuration(double hours) {
    final totalMinutes = (hours * 60).round();
    final days = totalMinutes ~/ (24 * 60);
    final hoursLeft = (totalMinutes % (24 * 60)) ~/ 60;
    final minutesLeft = totalMinutes % 60;

    List<String> parts = [];
    if (days > 0) parts.add("$days hari");
    if (hoursLeft > 0) parts.add("$hoursLeft jam");
    if (minutesLeft > 0) parts.add("$minutesLeft menit");

    return "🕒 ${parts.join(' ')}";
  }
  String _formatDate(DateTime dateTime) {
    return "${_twoDigits(dateTime.day)}/${_twoDigits(dateTime.month)}/${dateTime.year} "
        "${_twoDigits(dateTime.hour)}:${_twoDigits(dateTime.minute)}";
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  String _getCountdown(TransactionModel trx) {
    final now = DateTime.now();
    final endTime = trx.dateTime.add(Duration(milliseconds: (trx.durationHours * 3600000).toInt())
    );
    final diff = endTime.difference(now);

    if (diff.isNegative) {
      return "⛔ Waktu habis!";
    } else {
      final hours = diff.inHours;
      final minutes = diff.inMinutes % 60;
      final seconds = diff.inSeconds % 60;
      return "${hours.toString().padLeft(2, '0')} jam "
          "${minutes.toString().padLeft(2, '0')} menit "
          "${seconds.toString().padLeft(2, '0')} detik";
    }
  }

  String _getElapsedTime(TransactionModel trx) {
    final start = trx.dateTime;
    final end = trx.returnDate ?? DateTime.now();
    final diff = end.difference(start);

    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    final seconds = diff.inSeconds % 60;
    return "${hours.toString().padLeft(2, '0')} jam "
        "${minutes.toString().padLeft(2, '0')} menit "
        "${seconds.toString().padLeft(2, '0')} detik";
  }
}
