class Product {
  final String id;
  final String name;
  final String category;
  final String price;
  final double rating;
  final String seller;
  final String description;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.seller,
    required this.description,
  });
}

class MarketPrice {
  final String crop;
  final String price;
  final String previous;
  final String trend;
  final String location;
  final String market;

  const MarketPrice({
    required this.crop,
    required this.price,
    required this.previous,
    required this.trend,
    required this.location,
    required this.market,
  });
}

class FarmerListing {
  final String id;
  final String crop;
  final String quantity;
  final String price;
  final String location;
  final String seller;
  final String status;

  const FarmerListing({
    required this.id,
    required this.crop,
    required this.quantity,
    required this.price,
    required this.location,
    required this.seller,
    required this.status,
  });
}

class Scheme {
  final String id;
  final String name;
  final String department;
  final String eligibility;
  final String benefits;
  final String status;
  final String type;

  const Scheme({
    required this.id,
    required this.name,
    required this.department,
    required this.eligibility,
    required this.benefits,
    required this.status,
    required this.type,
  });
}

class ChatMessage {
  final String id;
  final String role; // user | ai
  final String text;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
  });
}
