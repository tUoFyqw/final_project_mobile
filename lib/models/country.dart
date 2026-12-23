/// One country from the /AvailableCountries endpoint of the holiday API.
///
/// This is a plain data class: it has no parent and no behaviour, it only
/// carries the two fields the dropdown on the Profile screen needs.
class Country {
  final String code;
  final String name;

  Country({required this.code, required this.name});

  /// Example element: { "countryCode": "IQ", "name": "Iraq" }
  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      code: (json['countryCode'] ?? '') as String,
      name: (json['name'] ?? '') as String,
    );
  }
}
