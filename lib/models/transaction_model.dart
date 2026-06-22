class TransactionModel {
  final String customerName;
  final String? contact;
  final String psName;
  final double durationHours;            // Ubah dari int ke double
  final int totalPrice;
  final DateTime dateTime;               // Tanggal/Waktu mulai sewa
  DateTime? returnDate;                  // Tanggal/Waktu pengembalian
  int? rating;                           // Rating (opsional)

  // Hitung waktu selesai berdasarkan durasi (bisa setengah jam, menit, dll)
  DateTime get endTime =>
      dateTime.add(Duration(milliseconds: (durationHours * 3600000).toInt()));

  TransactionModel({
    required this.customerName,
    required this.contact,
    required this.psName,
    required this.durationHours,
    required this.totalPrice,
    required this.dateTime,
    this.returnDate,
    this.rating,
  });
}
