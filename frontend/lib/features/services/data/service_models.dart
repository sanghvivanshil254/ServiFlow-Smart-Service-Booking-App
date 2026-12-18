class ServiceModel {
  final String id;
  final String title;
  final String category;
  final String description;
  final double price;
  final int durationMins;
  final String imageUrl;
  final bool isActive;

  const ServiceModel({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.price,
    required this.durationMins,
    required this.imageUrl,
    required this.isActive,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'].toString(),
      title: json['title'].toString(),
      category: json['category'].toString(),
      description: json['description'].toString(),
      price: (json['price'] as num).toDouble(),
      durationMins: (json['duration_mins'] as num).toInt(),
      imageUrl: json['image_url'].toString(),
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'description': description,
        'price': price,
        'duration_mins': durationMins,
        'image_url': imageUrl,
        'is_active': isActive,
      };
}

class ServiceSuggestion {
  final String id;
  final String title;
  final String category;
  final double price;

  const ServiceSuggestion({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
  });

  factory ServiceSuggestion.fromJson(Map<String, dynamic> json) {
    return ServiceSuggestion(
      id: json['id'].toString(),
      title: json['title'].toString(),
      category: json['category'].toString(),
      price: (json['price'] as num).toDouble(),
    );
  }
}
