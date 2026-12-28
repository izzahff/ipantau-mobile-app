import 'package:flutter_test/flutter_test.dart';
import 'package:ipantau/utils/notifikasi.dart';

void main() {
  test('no badge when nothing is unread', () => expect(badgeNotifikasi(0), ''));
  test('exact count up to 9', () => expect(badgeNotifikasi(7), '7'));
  test('9+ above nine', () => expect(badgeNotifikasi(10), '9+'));
  test('a negative count shows nothing', () => expect(badgeNotifikasi(-1), ''));
  test('unread only counts items without a read time', () {
    final list = [
      {'id': 1, 'dibaca_pada': null},
      {'id': 2, 'dibaca_pada': '2026-12-27T08:00:00Z'},
      {'id': 3},
    ];
    expect(bilBelumBaca(list), 2);
  });
}
