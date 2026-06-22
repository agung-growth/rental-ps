import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/rental_provider.dart';
import '../models/rental_item.dart';
import '../models/transaction_model.dart';

class KembalikanPage extends StatelessWidget {
  const KembalikanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final rentedItems = Provider.of<RentalProvider>(context).rentedItems;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("Pengembalian PS", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: rentedItems.isEmpty
          ? const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            "Tidak ada PS yang sedang disewa.",
            style: TextStyle(fontSize: 16, color: Colors.white54),
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: rentedItems.length,
        itemBuilder: (_, index) {
          final item = rentedItems[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withAlpha((0.4 * 255).toInt()),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(item.image, width: 60, height: 60, fit: BoxFit.cover),
              ),
              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Sedang disewa", style: TextStyle(color: Colors.amberAccent)),
                    const SizedBox(height: 4),
                    Text("👤 ${_getCustomerName(context, item)}", style: const TextStyle(color: Colors.white70)),
                    Text("📞 ${_getCustomerContact(context, item)}", style: const TextStyle(color: Colors.white38)),
                  ],
                ),
              ),
              trailing: ElevatedButton(
                onPressed: () => _showRatingDialog(context, item),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Kembalikan"),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showRatingDialog(BuildContext context, RentalItem item) {
    int selectedRating = 5;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Beri Rating ${item.name}", style: const TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Seberapa puas kamu?", style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            StatefulBuilder(
              builder: (context, setState) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final isSelected = index < selectedRating;
                    return IconButton(
                      icon: Icon(
                        isSelected ? Icons.star : Icons.star_border,
                        color: isSelected ? Colors.amber : Colors.grey,
                        size: 30,
                      ),
                      onPressed: () => setState(() => selectedRating = index + 1),
                    );
                  }),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.redAccent)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () {
              final provider = Provider.of<RentalProvider>(context, listen: false);
              final trx = provider.transactions.lastWhere(
                    (t) => t.psName == item.name && t.returnDate == null,
                orElse: () => TransactionModel(
                  customerName: '',
                  contact: '',
                  psName: '',
                  durationHours: 0,
                  totalPrice: 0,
                  dateTime: DateTime.now(),
                ),
              );

              trx.returnDate = DateTime.now();
              trx.rating = selectedRating;

              provider.returnItem(item);
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.green[700],
                  content: Text(
                    "✅ ${item.name} dikembalikan!\nRating: $selectedRating ⭐",
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              );
            },
            child: const Text("Kembalikan"),
          ),
        ],
      ),
    );
  }

  String _getCustomerName(BuildContext context, RentalItem item) {
    final trx = Provider.of<RentalProvider>(context, listen: false)
        .transactions
        .lastWhere(
          (t) => t.psName == item.name && t.returnDate == null,
      orElse: () => TransactionModel(
        customerName: 'Tidak Diketahui',
        contact: '',
        psName: '',
        durationHours: 0,
        totalPrice: 0,
        dateTime: DateTime.now(),
      ),
    );
    return trx.customerName;
  }

  String _getCustomerContact(BuildContext context, RentalItem item) {
    final trx = Provider.of<RentalProvider>(context, listen: false)
        .transactions
        .lastWhere(
          (t) => t.psName == item.name && t.returnDate == null,
      orElse: () => TransactionModel(
        customerName: '',
        contact: '',
        psName: '',
        durationHours: 0,
        totalPrice: 0,
        dateTime: DateTime.now(),
      ),
    );
    return trx.contact?.isNotEmpty == true ? trx.contact! : "-";
  }
}
