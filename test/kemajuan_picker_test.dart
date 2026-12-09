import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ipantau/theme/app_theme.dart';
import 'package:ipantau/widgets/v2/kemajuan_picker.dart';

// Hosts the picker the way the report screen does: the screen owns the value.
class Host extends StatefulWidget {
  const Host({super.key, this.start = 0});
  final int start;
  @override
  State<Host> createState() => HostState();
}

class HostState extends State<Host> {
  late int value = widget.start;
  @override
  Widget build(BuildContext context) => MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: KemajuanPicker(value: value, onChanged: (v) => setState(() => value = v))),
      );
}

int valueOf(WidgetTester t) => t.state<HostState>(find.byType(Host)).value;

void main() {
  testWidgets('tapping a preset sets exactly that percentage', (t) async {
    await t.pumpWidget(const Host());
    await t.tap(find.byKey(const Key('kemajuan-preset-50')));
    await t.pump();
    expect(valueOf(t), 50);
    expect(find.text('50%'), findsWidgets);
  });

  testWidgets('plus and minus move by 5 from any value', (t) async {
    await t.pumpWidget(const Host(start: 15));
    await t.tap(find.byKey(const Key('kemajuan-plus')));
    await t.pump();
    expect(valueOf(t), 20);
    await t.tap(find.byKey(const Key('kemajuan-minus')));
    await t.pump();
    await t.tap(find.byKey(const Key('kemajuan-minus')));
    await t.pump();
    expect(valueOf(t), 10);
  });

  testWidgets('the value never goes below 0 or above 100', (t) async {
    await t.pumpWidget(const Host(start: 2));
    await t.tap(find.byKey(const Key('kemajuan-minus')));
    await t.pump();
    expect(valueOf(t), 0);
    await t.pumpWidget(Host(key: UniqueKey(), start: 98)); // a new Host, not the old one with its old value
    await t.tap(find.byKey(const Key('kemajuan-plus')));
    await t.pump();
    expect(valueOf(t), 100);
  });

  testWidgets('an unusual starting value (e.g. 15) is shown as it is', (t) async {
    await t.pumpWidget(const Host(start: 15));
    expect(find.text('15%'), findsOneWidget);
  });
}
