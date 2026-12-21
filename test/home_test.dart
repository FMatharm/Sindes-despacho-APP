import 'package:flutter_test/flutter_test.dart';
import 'package:sindes_despacho/utils/database/prefix_serie.dart';

void main() {
  const yugoPrefix = 'YUGO/BOBINA SN: ';

  test('prefixSeries prefixes every serial number', () {
    expect(prefixSeries(['828502', '4935'], yugoPrefix), [
      'YUGO/BOBINA SN: 828502',
      'YUGO/BOBINA SN: 4935',
    ]);
    expect(prefixSeries(<String>[], yugoPrefix), isEmpty);
  });

  test('prefixSeries leaves the stored list untouched across rebuilds', () {
    // Hive's box.get returns the same cached list instance on every call, so
    // building the options twice must not stack the prefix a second time.
    final stored = ['828502', '4935'];

    final first = prefixSeries(stored, yugoPrefix);
    final second = prefixSeries(stored, yugoPrefix);

    expect(stored, ['828502', '4935']);
    expect(first, isNot(same(stored)));
    expect(second, first);
    expect(second, ['YUGO/BOBINA SN: 828502', 'YUGO/BOBINA SN: 4935']);
  });
}
