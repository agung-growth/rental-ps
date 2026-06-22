import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/rental_item.dart';
import '../providers/rental_provider.dart';

class ManagePsPage extends StatelessWidget {
  const ManagePsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final psList = Provider.of<RentalProvider>(context).items;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("Kelola Data PS", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        onPressed: () => _showFormDialog(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: psList.isEmpty
          ? const Center(
        child: Text(
          "Belum ada data PS.",
          style: TextStyle(color: Colors.white54),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: psList.length,
        itemBuilder: (_, i) {
          final ps = psList[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.indigo.withAlpha((0.4 * 255).toInt()),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(ps.image, width: 60, height: 60),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ps.name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      Text('Rp ${ps.pricePerHour} / jam',
                          style: const TextStyle(color: Colors.greenAccent)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.amber),
                  onPressed: () => _showFormDialog(context, existing: ps),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () {
                    Provider.of<RentalProvider>(context, listen: false).deleteItem(ps.id);
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text("Data PS dihapus")));
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showFormDialog(BuildContext context, {RentalItem? existing}) {
    final isEdit = existing != null;
    final nameController = TextEditingController(text: existing?.name ?? '');
    final priceController =
    TextEditingController(text: existing?.pricePerHour.toString() ?? '');
    final descController = TextEditingController(text: existing?.description ?? '');

    final List<String> imageOptions = [
      'assets/ps2.png',
      'assets/ps3.png',
      'assets/ps4.png',
      'assets/ps5.png',
    ];
    String selectedImage = existing?.image ?? imageOptions.first;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text(
          isEdit ? "Edit PS" : "Tambah PS",
          style: const TextStyle(color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: Column(
            children: [
              // Preview Gambar
              Image.asset(selectedImage, width: 80, height: 80),
              const SizedBox(height: 10),

              // Dropdown Gambar
              DropdownButtonFormField<String>(
                value: selectedImage,
                dropdownColor: const Color(0xFF2E2E2E),
                style: const TextStyle(color: Colors.white),
                items: imageOptions.map((path) {
                  return DropdownMenuItem(
                    value: path,
                    child: Row(
                      children: [
                        Image.asset(path, width: 30, height: 30),
                        const SizedBox(width: 8),
                        Text(path.split('/').last, style: const TextStyle(color: Colors.white)),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) => selectedImage = value!,
                decoration: const InputDecoration(
                  labelText: "Pilih Gambar",
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white38)),
                ),
              ),
              const SizedBox(height: 10),

              _buildField(nameController, "Nama PS"),
              _buildField(priceController, "Harga/jam", number: true),
              _buildField(descController, "Deskripsi"),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Batal", style: TextStyle(color: Colors.redAccent)),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
            child: const Text("Simpan"),
            onPressed: () {
              final name = nameController.text.trim();
              final desc = descController.text.trim();
              final price = int.tryParse(priceController.text) ?? 0;

              if (name.isEmpty || price <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Mohon lengkapi data dengan benar.")));
                return;
              }

              final newItem = RentalItem(
                id: isEdit ? existing.id : DateTime.now().millisecondsSinceEpoch,
                name: name,
                image: selectedImage,
                pricePerHour: price,
                description: desc,
                isRented: isEdit ? existing.isRented : false,
              );

              final provider = Provider.of<RentalProvider>(context, listen: false);
              isEdit ? provider.updateItem(newItem) : provider.addItem(newItem);

              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String label, {bool number = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white30)),
          focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.indigoAccent)),
        ),
      ),
    );
  }
}
