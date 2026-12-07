import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/penyelia/penyelia_dashboard.dart';
import '../screens/penyelia/semak_laporan_screen.dart';
import '../screens/shared/tapak_screen.dart';
import '../screens/shared/tetapan_screen.dart';
import '../providers/auth_provider.dart';
import '../utils/password_gate.dart';
import 'v2/ui.dart';

/// Supervisor shell: Utama · Tapak · Semak · Tetapan.
class PenyeliaNav extends StatefulWidget {
  final int initialIndex;
  const PenyeliaNav({super.key, this.initialIndex = 0});

  @override
  State<PenyeliaNav> createState() => _PenyeliaNavState();
}

class _PenyeliaNavState extends State<PenyeliaNav> {
  late int _index;

  static const _items = [
    IpNavItem('home', 'Utama'),
    IpNavItem('building', 'Tapak'),
    IpNavItem('clipboardCheck', 'Semak'),
    IpNavItem('settings', 'Tetapan'),
  ];

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, _items.length - 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ensurePasswordChanged(context);
    });
  }

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final pages = [
      PenyeliaDashboard(key: const ValueKey('utama'), onOpenTab: _go),
      const TapakScreen(key: ValueKey('tapak')),
      const SemakLaporanScreen(key: ValueKey('semak')),
      const TetapanScreen(key: ValueKey('tetapan')),
    ];
    return Scaffold(
      backgroundColor: context.ip.bg,
      // with a temporary password the server refuses these pages, so wait until it is changed
      body: context.watch<AuthProvider>().pengguna?['wajib_tukar_kata_laluan'] == true
          ? const SizedBox.shrink()
          : pages[_index],
      bottomNavigationBar: IpBottomNav(items: _items, index: _index, onTap: _go),
    );
  }
}
