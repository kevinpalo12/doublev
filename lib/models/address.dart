class Address {
  final String id;
  final String country;
  final String department;
  final String city;
  final String street;

  Address({
    required this.id,
    required this.country,
    required this.department,
    required this.city,
    required this.street,
  });

  Address copyWith({
    String? id,
    String? country,
    String? department,
    String? city,
    String? street,
  }) {
    return Address(
      id: id ?? this.id,
      country: country ?? this.country,
      department: department ?? this.department,
      city: city ?? this.city,
      street: street ?? this.street,
    );
  }
}
