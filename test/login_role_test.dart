import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ipantau/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The account in these tests is a kontraktor.
const kontraktorOk = {
  'success': true,
  'token': 't1',
  'pengguna': {'nama': 'Ali', 'peranan': 'kontraktor', 'wajib_tukar_kata_laluan': false},
};

http.Response reply(http.Request r, Object body) => http.Response(jsonEncode(body), 200, request: r);

Future<(AuthProvider, bool)> loginAs(String? chosenRole) async {
  final auth = AuthProvider();
  final ok = await http.runWithClient(
    () => auth.login('ali@x.my', 'Rahsia123!', expectedRole: chosenRole),
    () => MockClient((r) async => reply(r, kontraktorOk)),
  );
  return (auth, ok);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('choosing Penyelia with a kontraktor account is refused and no session is kept', () async {
    final (auth, ok) = await loginAs('penyelia');
    expect(ok, isFalse);
    expect(auth.isLoggedIn, isFalse);
    expect(auth.error, contains('Kontraktor'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('token'), isNull);
    expect(prefs.getString('pengguna'), isNull);
  });

  test('choosing the matching role logs in', () async {
    final (auth, ok) = await loginAs('kontraktor');
    expect(ok, isTrue);
    expect(auth.isLoggedIn, isTrue);
    expect(auth.peranan, 'kontraktor');
  });

  test('no chosen role (other callers) still logs in', () async {
    final (auth, ok) = await loginAs(null);
    expect(ok, isTrue);
    expect(auth.isLoggedIn, isTrue);
  });
}
