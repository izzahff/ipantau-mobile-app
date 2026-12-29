import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ipantau/theme/app_theme.dart';

// Inter must ship inside the app. google_fonts only prints an error when a file is missing (it does not throw),
// so the check reads the files from the app bundle directly: one per weight the screens use (400, 500, 600, 700, 800).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final name in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    test('Inter-$name is bundled in the app', () async {
      final data = await rootBundle.load('assets/google_fonts/Inter-$name.ttf');
      expect(data.lengthInBytes, greaterThan(100 * 1024));
    });
  }

  test('the licence file travels with the font', () async {
    expect((await rootBundle.loadString('assets/google_fonts/OFL.txt')), contains('SIL OPEN FONT LICENSE'));
  });

  testWidgets('the app theme builds with Inter and no download', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: const Scaffold(body: Text('iPantau'))));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
