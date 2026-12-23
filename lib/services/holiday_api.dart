import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/country.dart';
import '../models/holiday.dart';

/// Talks to the Nager.Date public holiday API.
///
///   https://date.nager.at/api/v3/PublicHolidays/2026/IQ
///   https://date.nager.at/api/v3/AvailableCountries
///
/// It is a real, public, read-only API and it needs no key, so nothing
/// secret is ever committed to GitHub.
///
/// Every method here is `async` and returns a `Future`, because the phone
/// must not freeze while it waits for the network.
class HolidayApi {
  static const String _baseUrl = 'https://date.nager.at/api/v3';

  /// How long to wait before giving up on a slow network.
  static const Duration _timeout = Duration(seconds: 15);

  /// Downloads every public holiday of [year] in [countryCode].
  ///
  /// Steps:
  ///   1. build the URL
  ///   2. await the GET request          -> http.Response
  ///   3. check the HTTP status code     -> 200 means OK
  ///   4. jsonDecode the body            -> List of Map
  ///   5. turn each Map into a Holiday   -> a list of Holiday objects
  Future<List<Holiday>> fetchHolidays(int year, String countryCode) async {
    final Uri url = Uri.parse('$_baseUrl/PublicHolidays/$year/$countryCode');

    final http.Response response = await http.get(url).timeout(_timeout);

    if (response.statusCode == 404) {
      throw Exception('No holiday data for $countryCode in $year.');
    }
    if (response.statusCode != 200) {
      throw Exception('The holiday service replied ${response.statusCode}.');
    }

    // The response body is a JSON array, so jsonDecode gives back a List.
    final List<dynamic> decoded = jsonDecode(response.body) as List<dynamic>;

    final List<Holiday> holidays = decoded.map((item) {
      return Holiday.fromJson(item as Map<String, dynamic>);
    }).toList();

    // The API already sorts by date, but sorting here makes it certain.
    holidays.sort((a, b) => a.date.compareTo(b.date));
    return holidays;
  }

  /// Downloads the list of countries the API supports.
  /// Used to fill the dropdown on the Profile screen.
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
