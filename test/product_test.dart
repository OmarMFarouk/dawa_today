import 'package:dawa_today/data/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the API shape and derives display fields', () {
    final p = Product.fromApi({
      'id': '7',
      'name': 'PANADOL EXTRA||x',
      'arabic': 'بنادول',
      'price': '45.5',
      'oldprice': '40',
      'shortage': '0',
      'img': 'img/p.png',
      'company': 'GSK EGYPT',
      'active': 'a+b',
    });
    expect(p.id, 7);
    expect(p.displayName, 'PANADOL EXTRA');
    expect(p.company, 'Gsk Egypt');
    expect(p.shortage, false);
    expect(p.hasPriceChange, true);
    expect(p.priceChangePct, closeTo(13.75, .01));
    expect(p.activeText, 'a • b');
  });

  test('round-trips through the local map format', () {
    final p = Product.fromApi({'id': 1, 'name': 'X', 'price': 10, 'shortage': '1', 'img': '', 'company': 'c'});
    final back = Product.fromMap(p.toMap());
    expect(back, p);
    expect(back.shortage, true);
    expect(back.imageUrl, isNull); // empty image path is treated as "no photo"
  });

  test('migrates a v1 favourites row', () {
    final p = Product.fromLegacyRow({'id': 3, 'name': 'Old', 'price': 12.0, 'image': 'img/o.png', 'shortage': 1});
    expect(p.imageUrl, 'https://dwaprices.com/img/o.png');
    expect(p.shortage, true);
  });
}
