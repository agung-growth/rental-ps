import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/rental_item.dart';
import '../models/transaction_model.dart';
import '../providers/rental_provider.dart';
import 'receipt_page.dart';

class DetailPage extends StatefulWidget {
  final RentalItem item;

  const DetailPage({super.key, required this.item});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController durationController = TextEditingController();

  String selectedMode = 'Jam';
  DateTime? startDate;
  DateTime? endDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(widget.item.name, style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.asset(
              widget.item.image,
              width: double.infinity,
              height: 220,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.item.name,
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  const SizedBox(height: 8),
                  Text('Rp ${widget.item.pricePerHour}/jam',
                      style: const TextStyle(
                          fontSize: 18, color: Colors.indigoAccent)),
                  const SizedBox(height: 16),
                  const Text('Deskripsi',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  const SizedBox(height: 6),
                  Text(widget.item.description,
                      style: const TextStyle(color: Colors.white70, height: 1.5)),
                  const SizedBox(height: 30),
                  Center(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        widget.item.isRented ? Colors.grey : Colors.indigo,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.shopping_cart_checkout),
                      label: Text(
                          widget.item.isRented ? 'Sedang Disewa' : 'Sewa Sekarang'),
                      onPressed: widget.item.isRented
                          ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("PS ini sedang disewa."),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                          : () => _showForm(context),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  void _showForm(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: Text("Sewa ${widget.item.name}",
              style: const TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              children: [
                _styledInput(nameController, "Nama Penyewa"),
                _styledInput(contactController, "Kontak (Opsional)"),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  dropdownColor: Colors.black,
                  value: selectedMode,
                  items: ['Jam', 'Menit', 'Hari']
                      .map((mode) => DropdownMenuItem(
                    value: mode,
                    child:
                    Text(mode, style: const TextStyle(color: Colors.white)),
                  ))
                      .toList(),
                  onChanged: (value) => setState(() => selectedMode = value ?? 'Jam'),
                  decoration: const InputDecoration(
                    labelText: 'Satuan Waktu',
                    labelStyle: TextStyle(color: Colors.white70),
                    enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white24)),
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.indigoAccent)),
                  ),
                ),
                const SizedBox(height: 12),
                if (selectedMode == 'Hari')
                  Column(
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          final picked = await showDateRangePicker(
                            context: context,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            setState(() {
                              startDate = picked.start;
                              endDate = picked.end;
                            });
                          }
                        },
                        child: const Text("Pilih Tanggal"),
                      ),
                      if (startDate != null && endDate != null)
                        Text(
                            "${DateFormat('dd MMM yyyy').format(startDate!)} - ${DateFormat('dd MMM yyyy').format(endDate!)}",
                            style: const TextStyle(color: Colors.white70))
                    ],
                  )
                else
                  _styledInput(durationController, "Durasi (${selectedMode.toLowerCase()})",
                      isNumber: true),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal", style: TextStyle(color: Colors.redAccent)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
              onPressed: () {
                final name = nameController.text.trim();
                final contact = contactController.text.trim();
                double totalHours = 0;

                if (selectedMode == 'Jam') {
                  totalHours = double.tryParse(durationController.text.trim()) ?? 0;
                } else if (selectedMode == 'Menit') {
                  final minutes = double.tryParse(durationController.text.trim()) ?? 0;
                  totalHours = minutes / 60;
                } else if (selectedMode == 'Hari') {
                  if (startDate != null && endDate != null) {
                    totalHours = endDate!.difference(startDate!).inHours.toDouble();
                  }
                }

                if (name.isEmpty || totalHours <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Lengkapi data penyewaan")),
                  );
                  return;
                }

                final trx = TransactionModel(
                  customerName: name,
                  contact: contact,
                  psName: widget.item.name,
                  durationHours: totalHours,
                  totalPrice: (totalHours * widget.item.pricePerHour).ceil(),
                  dateTime: DateTime.now(),
                );

                Provider.of<RentalProvider>(context, listen: false)
                    .rentItem(widget.item, trx);
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ReceiptPage(trx: trx)),
                );
              },
              child: const Text(
                "Sewa",
                style: TextStyle(color: Colors.white), // Ubah warna teks jadi putih
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _styledInput(TextEditingController controller, String label,
      {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white24)),
          focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.indigoAccent)),
        ),
      ),
    );
  }
}
