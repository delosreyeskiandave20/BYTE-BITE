import 'package:flutter_application_1/data/misamis_occidental_places.dart';
import 'package:flutter_application_1/data/shop_address.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every city and municipality of Misamis Occidental is listed', () {
    expect(misamisOccidentalBarangays, hasLength(17));
    expect(
      misamisOccidentalBarangays.values.fold<int>(0, (n, b) => n + b.length),
      490,
    );
    expect(misamisOccidentalBarangays['Oroquieta City'], contains('Apil'));
    expect(misamisOccidentalBarangays.keys, contains('Ozamiz City'));
  });

  test('an address is written as one line', () {
    expect(
      const ShopAddress(
        purok: 'Purok 3',
        barangay: 'Apil',
        city: 'Oroquieta City',
      ).format(),
      'Purok 3, Brgy. Apil, Oroquieta City, Misamis Occidental',
    );
    // Parts the map does not know are left out.
    expect(
      const ShopAddress(city: 'Ozamiz City').format(),
      'Ozamiz City, Misamis Occidental',
    );
  });
}
