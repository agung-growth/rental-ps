import 'package:flutter/material.dart';
import '../models/rental_item.dart';
import '../models/transaction_model.dart';

class RentalProvider with ChangeNotifier {
  final List<RentalItem> _items = [
    RentalItem(
      id: 1,
      name: 'PlayStation 4',
      image: 'assets/ps4.png',
      pricePerHour: 10000,
      description:
          'PlayStation 4 adalah konsol game generasi keempat dari Sony. Mendukung grafis HD, gameplay yang stabil, dan koleksi game eksklusif seperti God of War dan Spider-Man.',
    ),
    RentalItem(
      id: 2,
      name: 'PlayStation 5',
      image: 'assets/ps5.png',
      pricePerHour: 15000,
      description:
          'PlayStation 5 adalah konsol generasi terbaru dengan grafis ultra HD, SSD super cepat, dan kontroler haptic feedback. Ideal untuk game AAA masa kini.',
    ),
    RentalItem(
      id: 3,
      name: 'PlayStation 3',
      image: 'assets/ps3.png',
      pricePerHour: 8000,
      description:
          'PlayStation 3 masih populer untuk game klasik seperti GTA V, PES, dan The Last of Us. Cocok untuk hiburan ringan dengan harga hemat.',
    ),
  ];

  final List<TransactionModel> _transactions = [];

  List<RentalItem> get items => _items;
  List<RentalItem> get availableItems => _items.where((item) => !item.isRented).toList();
  List<RentalItem> get rentedItems => _items.where((item) => item.isRented).toList();
  List<TransactionModel> get transactions => _transactions;

  void rentItem(RentalItem item, TransactionModel trx) {
    final index = _items.indexWhere((i) => i.id == item.id);
    _items[index].isRented = true;
    _transactions.add(trx);
    notifyListeners();
  }

  void returnItem(RentalItem item) {
    final trx = _transactions.lastWhere(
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
    item.isRented = false;
    notifyListeners();
  }

  // CRUD Tambahan untuk PS
  // Create
void addItem(RentalItem item) {
  _items.add(item);
  notifyListeners();
}

// Update
void updateItem(RentalItem updatedItem) {
  final index = _items.indexWhere((i) => i.id == updatedItem.id);
  if (index != -1) {
    _items[index] = updatedItem;
    notifyListeners();
  }
}

// Delete
void deleteItem(int id) {
  _items.removeWhere((i) => i.id == id);
  notifyListeners();
}

}
