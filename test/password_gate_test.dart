import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ipantau/providers/auth_provider.dart';
import 'package:ipantau/screens/shared/tukar_kata_laluan_screen.dart';
import 'package:ipantau/theme/app_theme.dart';
import 'package:ipantau/utils/password_gate.dart';
import 'package:ipantau/widgets/kontraktor_nav.dart';
import 'package:ipantau/widgets/penyelia_nav.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const title = 'Tukar kata laluan sementara';

Future<AuthProvider> user({required bool temporary}) async {
  SharedPreferences.setMockInitialValues({});
  final auth = AuthProvider();
  await auth.applyPengguna({'nama': 'Ali', 'peranan': 'kontraktor', 'wajib_tukar_kata_laluan': temporary});
  return auth;
}

Widget app(AuthProvider auth, Widget home) => ChangeNotifierProvider.value(
      value: auth,
      child: MaterialApp(theme: AppTheme.light(), home: home),
    );

class Probe extends StatefulWidget {
  const Probe({super.key});
  @override
  State<Probe> createState() => _ProbeState();
}

class _ProbeState extends State<Probe> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => ensurePasswordChanged(context));
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: Text('rumah'));
}

void main() {
  testWidgets('a temporary password opens a prompt that cannot be dismissed', (t) async {
    await t.pumpWidget(app(await user(temporary: true), const Probe()));
    await t.pumpAndSettle();
    expect(find.text(title), findsOneWidget);
    await t.tapAt(const Offset(5, 5));
    await t.pumpAndSettle();
    expect(find.text(title), findsOneWidget);
    expect(find.text('Log keluar'), findsOneWidget);
  });

  testWidgets('a normal password shows no prompt', (t) async {
    await t.pumpWidget(app(await user(temporary: false), const Probe()));
    await t.pumpAndSettle();
    expect(find.text(title), findsNothing);
  });

  testWidgets('leaving the change screen without saving brings the prompt back', (t) async {
    await t.pumpWidget(app(await user(temporary: true), const Probe()));
    await t.pumpAndSettle();
    await t.tap(find.text('Tukar sekarang'));
    await t.pumpAndSettle();
    expect(find.byType(TukarKataLaluanScreen), findsOneWidget);
    t.state<NavigatorState>(find.byType(Navigator)).pop();
    await t.pumpAndSettle();
    expect(find.text(title), findsOneWidget);
  });

  testWidgets('both home shells ask for the change', (t) async {
    for (final shell in const <Widget>[KontraktorNav(), PenyeliaNav()]) {
      await t.pumpWidget(app(await user(temporary: true), KeyedSubtree(key: UniqueKey(), child: shell)));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(find.text(title), findsOneWidget, reason: '${shell.runtimeType}');
      await t.pumpWidget(const SizedBox());
    }
  });
}
