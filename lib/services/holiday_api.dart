import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/country.dart';
import '../models/holiday.dart';

class HolidayApi {
  static const String _baseUrl = 'https://date.nager.at/api/v3';

  static const Duration _timeout = Duration(seconds: 15);

  Future<List<Holiday>> fetchHolidays(int year, String countryCode) async {
    final Uri url = Uri.parse('$_baseUrl/PublicHolidays/$year/$countryCode');

    final http.Response response = await http.get(url).timeout(_timeout);

    if (response.statusCode == 404) {
      throw Exception('No holiday data for $countryCode in $year.');
    }
    if (response.statusCode != 200) {
      throw Exception('The holiday service replied ${response.statusCode}.');
    }

    final List<dynamic> decoded = jsonDecode(response.body) as List<dynamic>;

    final List<Holiday> holidays = decoded.map((item) {
      return Holiday.fromJson(item as Map<String, dynamic>);
    }).toList();

    holidays.sort((a, b) => a.date.compareTo(b.date));
    return holidays;
  }

  Future<List<Country>> fetchCountries() async {
    final Uri url = Uri.parse('$_baseUrl/AvailableCountries');

    final http.Response response = await http.get(url).timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception('Could not load the country list.');
    }

    final List<dynamic> decoded = jsonDecode(response.body) as List<dynamic>;

    final List<Country> countries = decoded.map((item) {
      return Country.fromJson(item as Map<String, dynamic>);
    }).toList();

    countries.sort((a, b) => a.name.compareTo(b.name));
    return countries;
  }
}
