class Vehicle {
  final int id;
  final String name;
  final String type;
  final String priceDay;
  final String priceNight;

  Vehicle({
    required this.id,
    required this.name,
    required this.type,
    required this.priceDay,
    required this.priceNight,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      priceDay: json['price_day'],
      priceNight: json['price_night'],
    );
  }
}
