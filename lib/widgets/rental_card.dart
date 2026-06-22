import 'package:flutter/material.dart';
import '../models/rental_item.dart';
import '../pages/detail_page.dart';
import 'dart:io';

class RentalCard extends StatelessWidget {
  final RentalItem item;
  final VoidCallback? onTap;

  const RentalCard({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ListTile(
        leading: item.image.startsWith('assets/')
            ? Image.asset(item.image, width: 50)
            : Image.file(File(item.image), width: 50),
        title: Text(item.name),
        subtitle: Text(item.isRented ? 'SEDANG DISEWA' : 'Rp ${item.pricePerHour}/jam'),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPage(item: item)));
        },
      ),
    );
  }
}
