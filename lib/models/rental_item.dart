class RentalItem {
  final int id;
  String name;
  String image;
  int pricePerHour;
  String description;
  bool isRented;

  RentalItem({
    required this.id,
    required this.name,
    required this.image,
    required this.pricePerHour,
    required this.description,
    this.isRented = false,
  });
}
