import 'package:flutter_application_1/data/sort_az.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('names sort A to Z, ignoring upper/lower case', () {
    expect(
      sortedNames(['spark plug', 'Air filter', 'brake pads', 'Brake disc']),
      ['Air filter', 'Brake disc', 'brake pads', 'spark plug'],
    );
  });

  test('items sort A to Z by their name', () {
    final items = [(name: 'Tire'), (name: 'battery'), (name: 'Chain')];
    expect(sortedAz(items, (item) => item.name).map((item) => item.name), [
      'battery',
      'Chain',
      'Tire',
    ]);
  });
}
