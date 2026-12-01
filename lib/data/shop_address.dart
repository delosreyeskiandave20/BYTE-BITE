import 'misamis_occidental_places.dart';

/// A shop's address in Misamis Occidental: purok, barangay and city or
/// municipality, as found at its map pin. Saved as one line, e.g.
/// "Purok 3, Brgy. Poblacion, Oroquieta City, Misamis Occidental".
class ShopAddress {
  const ShopAddress({this.purok = '', this.barangay, this.city});

  final String purok;
  final String? barangay;
  final String? city;

  /// The one-line address, from the purok to the province.
  String format() => [
    if (purok.trim().isNotEmpty) purok.trim(),
    if (barangay case final barangay?) 'Brgy. $barangay',
    ?city,
    shopProvince,
  ].join(', ');
}
