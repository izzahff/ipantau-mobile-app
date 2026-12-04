import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ipantau/main.dart';
import 'package:ipantau/providers/auth_provider.dart';
import 'package:ipantau/providers/theme_provider.dart';
import 'package:ipantau/screens/auth/login_screen.dart';
import 'package:ipantau/screens/kontraktor/kontraktor_dashboard.dart';
import 'package:ipantau/theme/app_theme.dart';
import 'package:ipantau/widgets/kontraktor_nav.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const loginOk = {
  'success': true,
  'token': 't1',
  'pengguna': {'nama': 'Ali', 'peranan': 'kontraktor', 'wajib_tukar_kata_laluan': false},
};

// a real server reply remembers the request it answers; the fake one must too
http.Response reply(http.Request r, Object body, [int status = 200]) => http.Response(jsonEncode(body), status, request: r);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('login tells the server it is the mobile app', () async {
    Map<String, dynamic>? sent;
    await http.runWithClient(
      () => AuthProvider().login('ali@x.my', 'Rahsia123!'),
      () => MockClient((r) async {
        sent = jsonDecode(r.body) as Map<String, dynamic>;
        return reply(r, loginOk);
      }),
    );
    expect(sent?['platform'], 'mobile');
  });

  testWidgets('an ended session logs out and returns to the login screen', (t) async {
    final auth = AuthProvider();
    await http.runWithClient(() async {
      await t.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ],
        child: const MyApp(),
      ));
      await auth.login('ali@x.my', 'Rahsia123!');
      t.state<NavigatorState>(find.byType(Navigator)).pushReplacementNamed('/kontraktor/dashboard');
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 300));
      }
      expect(auth.isLoggedIn, isFalse);
      expect(find.byType(LoginScreen), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    }, () => MockClient((r) async => r.url.path.endsWith('/auth/login')
        ? reply(r, loginOk)
        : reply(r, {'success': false, 'message': 'Sesi telah tamat.'}, 401)));
  });

  testWidgets('home pages load only after the temporary password is changed', (t) async {
    final auth = AuthProvider();
    await auth.applyPengguna({'nama': 'Ali', 'peranan': 'kontraktor', 'wajib_tukar_kata_laluan': true});
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: auth,
      child: MaterialApp(theme: AppTheme.light(), home: const KontraktorNav()),
    ));
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(KontraktorDashboard), findsNothing);
    await auth.applyPengguna({'nama': 'Ali', 'peranan': 'kontraktor', 'wajib_tukar_kata_laluan': false});
    await t.pump();
    expect(find.byType(KontraktorDashboard), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}
