class Item {
  final String id;
  final String name;
  final double price;
  final String imageUrl;
  final String description;
  final String unit;
  final String marketName;
  final DateTime? reportDate;

  Item({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.description,
    required this.unit,
    required this.marketName,
    this.reportDate,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['product_id'] ?? '', // Mapped from the SQL View's product_id
      name: json['name'] ?? 'Unknown Item',
      price: (json['latest_price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['image_url'] ?? 'https://via.placeholder.com/150',
      description: 'Category: ${json['category'] ?? 'General'}',
      unit: json['unit'] ?? 'unit',
      marketName: json['market_name'] ?? 'Unknown Market',
      reportDate: json['report_date'] != null 
          ? DateTime.tryParse(json['report_date'].toString()) 
          : null,
    );
  }
}