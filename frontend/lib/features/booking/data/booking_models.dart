class SlotStatus {
  final String timeSlot;
  final bool taken;
  final bool isPast;

  const SlotStatus({
    required this.timeSlot,
    required this.taken,
    required this.isPast,
  });

  bool get isDisabled => taken || isPast;

  factory SlotStatus.fromJson(Map<String, dynamic> json) {
    return SlotStatus(
      timeSlot: json['time_slot'].toString(),
      taken: json['taken'] as bool? ?? false,
      isPast: json['is_past'] as bool? ?? false,
    );
  }
}

class BookingServiceSummary {
  final String id;
  final String title;
  final String category;
  final double price;
  final int durationMins;
  final String imageUrl;

  const BookingServiceSummary({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
    required this.durationMins,
    required this.imageUrl,
  });

  factory BookingServiceSummary.fromJson(Map<String, dynamic> json) {
    return BookingServiceSummary(
      id: json['id'].toString(),
      title: json['title'].toString(),
      category: json['category'].toString(),
      price: (json['price'] as num).toDouble(),
      durationMins: (json['duration_mins'] as num).toInt(),
      imageUrl: json['image_url'].toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'price': price,
        'duration_mins': durationMins,
        'image_url': imageUrl,
      };
}

class BookingCustomerSummary {
  final String id;
  final String name;
  final String email;
  final String phone;

  const BookingCustomerSummary({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
  });

  factory BookingCustomerSummary.fromJson(Map<String, dynamic> json) {
    return BookingCustomerSummary(
      id: json['id'].toString(),
      name: json['name'].toString(),
      email: json['email'].toString(),
      phone: json['phone'].toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
      };
  }

class BookingModel {
  final String id;
  final String userId;
  final String serviceId;
  final String bookingDate;
  final String timeSlot;
  final String address;
  final String notes;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final BookingServiceSummary? service;
  final BookingCustomerSummary? customer;

  const BookingModel({
    required this.id,
    required this.userId,
    required this.serviceId,
    required this.bookingDate,
    required this.timeSlot,
    required this.address,
    required this.notes,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.service,
    this.customer,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      serviceId: json['service_id'].toString(),
      bookingDate: json['booking_date'].toString(),
      timeSlot: json['time_slot'].toString(),
      address: json['address'].toString(),
      notes: json['notes']?.toString() ?? '',
      status: json['status'].toString(),
      createdAt: DateTime.parse(json['created_at'].toString()),
      updatedAt: DateTime.parse(json['updated_at'].toString()),
      service: json['service'] is Map<String, dynamic>
          ? BookingServiceSummary.fromJson(json['service'] as Map<String, dynamic>)
          : null,
      customer: json['customer'] is Map<String, dynamic>
          ? BookingCustomerSummary.fromJson(json['customer'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'service_id': serviceId,
        'booking_date': bookingDate,
        'time_slot': timeSlot,
        'address': address,
        'notes': notes,
        'status': status,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        if (service != null) 'service': service!.toJson(),
        if (customer != null) 'customer': customer!.toJson(),
      };
}
