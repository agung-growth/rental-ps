class RentalUnit {
  final String id;          // contoh: PS4-A
  final String type;        // contoh: PS4
  final String image;
  bool isRented;

  RentalUnit({
    required this.id,
    required this.type,
    required this.image,
    this.isRented = false,
  });
}
