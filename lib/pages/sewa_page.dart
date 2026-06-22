import 'package:flutter/material.dart';
import '../models/rental_item.dart';
import '../models/transaction_model.dart';
import '../providers/rental_provider.dart';
import 'receipt_page.dart';
import 'package:provider/provider.dart';
import '../widgets/rental_card.dart';

class SewaPage extends StatefulWidget {
  const SewaPage({super.key});

  @override
  State<SewaPage> createState() => _SewaPageState();
}

class _SewaPageState extends State<SewaPage> {
  String selectedFilter = 'Tersedia';
  TransactionModel? lastTransaction;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RentalProvider>(context);

    List<RentalItem> filteredItems = switch (selectedFilter) {
      'Tersedia' => provider.availableItems,
      'Disewa' => provider.rentedItems,
      _ => provider.items,
    };

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Sewa PlayStation', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: DropdownButton<String>(
              value: selectedFilter,
              icon: const Icon(Icons.filter_alt, color: Colors.white),
              underline: const SizedBox(),
              dropdownColor: const Color(0xFF292929),
              style: const TextStyle(color: Colors.white),
              items: ['Tersedia', 'Disewa', 'Semua']
                  .map((filter) => DropdownMenuItem(value: filter, child: Text(filter)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => selectedFilter = val);
              },
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          if (filteredItems.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Text("Tidak ada PS yang sesuai.", style: TextStyle(color: Colors.white70)),
              ),
            )
          else
            ...filteredItems.map((item) => RentalCard(
              item: item,
              onTap: () => _showDetailDialog(context, item),
            )),
          const SizedBox(height: 20),
          if (lastTransaction != null)
            ElevatedButton.icon(
              icon: const Icon(Icons.receipt),
              label: const Text("Lihat Struk Terakhir"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => ReceiptPage(trx: lastTransaction!),
                ));
              },
            ),
        ],
      ),
    );
  }

  void _showDetailDialog(BuildContext context, RentalItem item) {
    showModalBottomSheet(
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(item.image, width: 100),
            const SizedBox(height: 12),
            Text(item.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 6),
            Text('Rp ${item.pricePerHour} / jam', style: const TextStyle(fontSize: 16, color: Colors.indigoAccent)),
            const SizedBox(height: 10),
            Text(item.description, style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.shopping_cart),
              label: const Text("Sewa Sekarang"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context);
                _showFormSewa(context, item);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showFormSewa(BuildContext context, RentalItem item) {
    final nameController = TextEditingController();
    final contactController = TextEditingController();
    final durationController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text("Sewa ${item.name}", style: const TextStyle(color: Colors.redAccent)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _styledField(nameController, "Nama Penyewa"),
            _styledField(contactController, "Kontak (Opsional)"),
            _styledField(durationController, "Durasi (jam)", isNumber: true),
          ],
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
              final duration = int.tryParse(durationController.text.trim()) ?? 0;

              if (name.isEmpty || duration <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Lengkapi data penyewaan")),
                );
                return;
              }

              final trx = TransactionModel(
                customerName: name,
                contact: contact,
                psName: item.name,
                durationHours: duration.toDouble(),
                totalPrice: duration * item.pricePerHour,
                dateTime: DateTime.now(),
              );

              Provider.of<RentalProvider>(context, listen: false).rentItem(item, trx);
              Navigator.of(context).pop();

              setState(() => lastTransaction = trx);

              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  backgroundColor: const Color(0xFF1E1E1E),
                  title: const Text("Penyewaan Berhasil", style: TextStyle(color: Colors.white)),
                  content: const Text("Struk tersedia. Ingin melihat sekarang?", style: TextStyle(color: Colors.white70)),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Tutup", style: TextStyle(color: Colors.redAccent)),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.receipt),
                      label: const Text("Lihat Struk"),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(context, MaterialPageRoute(builder: (_) => ReceiptPage(trx: trx)));
                      },
                    ),
                  ],
                ),
              );
            },
            child: const Text("Sewa"),
          ),
        ],
      ),
    );
  }

  Widget _styledField(TextEditingController controller, String label, {bool isNumber = false}) {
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
            borderSide: BorderSide(color: Colors.white24),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.indigoAccent),
          ),
        ),
      ),
    );
  }
}
