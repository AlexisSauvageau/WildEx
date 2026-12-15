import 'package:flutter_test/flutter_test.dart';
import 'package:wildex/core/models/species.dart';

void main() {
  test('chaque rareté a un libellé', () {
    expect(Rarity.values.map((r) => r.label), ['Common', 'Uncommon', 'Rare']);
  });
}
