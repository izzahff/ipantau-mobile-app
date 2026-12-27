import 'package:flutter_test/flutter_test.dart';
import 'package:ipantau/widgets/v2/dash_widgets.dart';

void main() {
  test('counts only rejected reports that still need a correction', () {
    final laporan = <Map<String, dynamic>>[
      {'id': 1, 'status': 'tolak', 'perlu_dibetulkan': true},
      {'id': 2, 'status': 'tolak', 'perlu_dibetulkan': false}, // already corrected
      {'id': 3, 'status': 'pending', 'perlu_dibetulkan': false},
      {'id': 4, 'status': 'lulus'}, // flag missing (older server): not counted
    ];
    expect(laporanPerluDibetulkan(laporan), 1);
    expect(laporanPerluDibetulkan([]), 0);
  });
}
